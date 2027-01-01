-- ============================================================================
-- Migration: 202612010011_harden_violation_appeals.sql
-- Dependencies: migrations 007, 008, and 009.
-- Apply migration 008 before this migration.
-- ============================================================================

-- 1. Enforce one pending appeal per report.
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM public.violation_appeals
    WHERE status = 'pending'
    GROUP BY violation_report_id
    HAVING COUNT(*) > 1
  ) THEN
    RAISE EXCEPTION
      'Duplicate pending appeals exist. Resolve them before applying migration 011.';
  END IF;
END
$$;

DROP INDEX IF EXISTS public.one_pending_appeal_per_report_per_appellant;

CREATE UNIQUE INDEX IF NOT EXISTS one_pending_appeal_per_report
ON public.violation_appeals (violation_report_id)
WHERE status = 'pending';

-- 2. Prevent direct appeal insertion.
DROP POLICY IF EXISTS appeals_insert_policy
ON public.violation_appeals;

REVOKE INSERT, UPDATE, DELETE
ON public.violation_appeals
FROM anon, authenticated;

GRANT SELECT
ON public.violation_appeals
TO authenticated;

-- 3. Submit appeal RPC.
CREATE OR REPLACE FUNCTION public.submit_violation_appeal(
  p_report_id UUID,
  p_reason TEXT,
  p_evidence_photos TEXT[] DEFAULT '{}'::TEXT[]
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id UUID;
  v_report RECORD;
  v_evidence TEXT[];
  v_window_hours INTEGER := 72;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF p_report_id IS NULL THEN
    RAISE EXCEPTION 'ID laporan tidak valid';
  END IF;

  IF p_reason IS NULL OR btrim(p_reason) = '' THEN
    RAISE EXCEPTION 'Alasan sanggahan wajib diisi';
  END IF;

  IF char_length(btrim(p_reason)) > 2000 THEN
    RAISE EXCEPTION 'Alasan sanggahan maksimal 2000 karakter';
  END IF;

  v_evidence := COALESCE(p_evidence_photos, '{}'::TEXT[]);

  IF cardinality(v_evidence) > 10 THEN
    RAISE EXCEPTION 'Bukti sanggahan maksimal 10 foto';
  END IF;

  IF EXISTS (
    SELECT 1
    FROM unnest(v_evidence) AS item(photo)
    WHERE photo IS NULL
      OR btrim(photo) = ''
      OR btrim(photo) !~* '^https?://[^[:space:]]+$'
  ) THEN
    RAISE EXCEPTION 'URL bukti harus berupa URL HTTP atau HTTPS yang valid';
  END IF;

  SELECT COALESCE(
    (
      SELECT (s.value #>> '{}')::INTEGER
      FROM public.app_settings AS s
      WHERE s.key = 'appeal_window_days'
    ),
    72
  )
  INTO v_window_hours;

  IF v_window_hours <= 0 THEN
    RAISE EXCEPTION 'Konfigurasi batas waktu sanggahan tidak valid';
  END IF;

  SELECT r.id, r.offender_id, r.status, r.handled_at
  INTO v_report
  FROM public.violation_reports AS r
  WHERE r.id = p_report_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Laporan pelanggaran tidak ditemukan';
  END IF;

  IF v_report.offender_id IS DISTINCT FROM v_user_id THEN
    RAISE EXCEPTION 'Hanya mahasiswa yang dikenai pelanggaran yang dapat mengajukan sanggahan';
  END IF;

  IF v_report.status::TEXT <> 'valid' THEN
    RAISE EXCEPTION 'Sanggahan hanya dapat diajukan untuk laporan yang telah dinyatakan valid';
  END IF;

  IF v_report.handled_at IS NULL THEN
    RAISE EXCEPTION 'Laporan belum memiliki waktu keputusan';
  END IF;

  IF now() > v_report.handled_at + make_interval(hours => v_window_hours) THEN
    RAISE EXCEPTION 'Batas waktu pengajuan sanggahan telah berakhir';
  END IF;

  BEGIN
    INSERT INTO public.violation_appeals (
      violation_report_id,
      appellant_id,
      reason,
      evidence_photos,
      status
    )
    VALUES (
      p_report_id,
      v_user_id,
      btrim(p_reason),
      v_evidence,
      'pending'
    );
  EXCEPTION
    WHEN unique_violation THEN
      RAISE EXCEPTION 'Sudah ada sanggahan pending untuk laporan ini';
  END;
END;
$$;

-- 4. Review appeal RPC, point correction, and audit.
CREATE OR REPLACE FUNCTION public.review_violation_appeal(
  p_appeal_id UUID,
  p_status public.appeal_status,
  p_review_note TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_user_id UUID;
  v_appeal RECORD;
  v_report RECORD;
  v_report_id UUID;
  v_previous_points INTEGER := 0;
  v_action TEXT;
  v_actor_name TEXT;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Hanya staff yang dapat meninjau sanggahan';
  END IF;

  IF p_appeal_id IS NULL THEN
    RAISE EXCEPTION 'ID sanggahan tidak valid';
  END IF;

  IF p_status IS NULL OR p_status::TEXT NOT IN ('accepted', 'rejected') THEN
    RAISE EXCEPTION 'Status review harus accepted atau rejected';
  END IF;

  IF p_review_note IS NOT NULL AND char_length(p_review_note) > 2000 THEN
    RAISE EXCEPTION 'Catatan review maksimal 2000 karakter';
  END IF;

  SELECT a.violation_report_id
  INTO v_report_id
  FROM public.violation_appeals AS a
  WHERE a.id = p_appeal_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Sanggahan tidak ditemukan';
  END IF;

  SELECT r.*
  INTO v_report
  FROM public.violation_reports AS r
  WHERE r.id = v_report_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Laporan pelanggaran tidak ditemukan';
  END IF;

  SELECT a.*
  INTO v_appeal
  FROM public.violation_appeals AS a
  WHERE a.id = p_appeal_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Sanggahan tidak ditemukan';
  END IF;

  IF v_appeal.status::TEXT <> 'pending' THEN
    RAISE EXCEPTION 'Sanggahan sudah pernah ditinjau';
  END IF;

  IF v_appeal.violation_report_id <> v_report.id THEN
    RAISE EXCEPTION 'Referensi laporan sanggahan berubah';
  END IF;

  IF p_status::TEXT = 'accepted' THEN
    v_previous_points := v_report.points_applied;

    UPDATE public.violation_reports
    SET points_applied = 0
    WHERE id = v_report.id;

    IF v_previous_points > 0 AND v_report.offender_id IS NOT NULL THEN
      INSERT INTO public.point_mutations (
        student_id,
        semester,
        amount,
        kind,
        reference_id,
        note,
        created_by
      )
      VALUES (
        v_report.offender_id,
        v_report.semester,
        -v_previous_points,
        'appeal',
        v_appeal.id,
        'Sanggahan diterima - koreksi poin',
        v_user_id
      );
    END IF;

    v_action := 'appeal_accepted';
  ELSE
    v_action := 'appeal_rejected';
  END IF;

  UPDATE public.violation_appeals
  SET
    status = p_status,
    reviewed_by = v_user_id,
    reviewed_at = now(),
    review_note = NULLIF(btrim(COALESCE(p_review_note, '')), ''),
    updated_at = now()
  WHERE id = v_appeal.id;

  SELECT COALESCE(p.full_name, 'Unknown')
  INTO v_actor_name
  FROM public.profiles AS p
  WHERE p.id = v_user_id;

  INSERT INTO public.activity_logs (
    actor_id,
    actor_name,
    action,
    entity,
    entity_id,
    metadata
  )
  VALUES (
    v_user_id,
    COALESCE(v_actor_name, 'Unknown'),
    v_action,
    'violation_appeal',
    v_appeal.id,
    jsonb_build_object(
      'report_id', v_appeal.violation_report_id,
      'appellant_id', v_appeal.appellant_id,
      'previous_points', v_previous_points,
      'current_points',
        CASE
          WHEN p_status::TEXT = 'accepted' THEN 0
          ELSE v_report.points_applied
        END,
      'review_note', NULLIF(btrim(COALESCE(p_review_note, '')), '')
    )
  );
END;
$$;

-- 5. Restrict RPC execution.
REVOKE ALL
ON FUNCTION public.submit_violation_appeal(UUID, TEXT, TEXT[])
FROM PUBLIC, anon;

GRANT EXECUTE
ON FUNCTION public.submit_violation_appeal(UUID, TEXT, TEXT[])
TO authenticated;

REVOKE ALL
ON FUNCTION public.review_violation_appeal(UUID, public.appeal_status, TEXT)
FROM PUBLIC, anon;

GRANT EXECUTE
ON FUNCTION public.review_violation_appeal(UUID, public.appeal_status, TEXT)
TO authenticated;
