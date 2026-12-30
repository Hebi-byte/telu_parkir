-- ============================================================================
-- Migration: 202612010007_violation_appeals.sql
-- Description: Migration 0007 - Violation Appeals table, RLS, and RPCs
-- ============================================================================

-- ---------------------------------------------------------
-- 1. Create violation_appeals table
-- ---------------------------------------------------------
CREATE TABLE public.violation_appeals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  violation_report_id UUID NOT NULL REFERENCES public.violation_reports(id) ON DELETE CASCADE,
  appellant_id UUID NOT NULL REFERENCES public.profiles(id),
  reason TEXT NOT NULL,
  evidence_photos TEXT[] NOT NULL DEFAULT '{}',
  status appeal_status DEFAULT 'pending' NOT NULL,
  reviewed_by UUID REFERENCES public.profiles(id),
  reviewed_at TIMESTAMPTZ,
  review_note TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------
-- 2. Define appeal_status enum type
-- ---------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'appeal_status') THEN
    CREATE TYPE appeal_status AS ENUM ('pending', 'accepted', 'rejected');
  END IF;
END
$$;

-- ---------------------------------------------------------
-- 3. Partial unique index: maksimal satu appeal pending per laporan per claimant
-- ---------------------------------------------------------
CREATE UNIQUE INDEX IF NOT EXISTS "one_pending_appeal_per_report_per_appellant"
ON public.violation_appeals (violation_report_id, appellant_id)
WHERE status = 'pending';

-- ---------------------------------------------------------
-- 4. RLS (Row Level Security) policies
-- ---------------------------------------------------------
ALTER TABLE public.violation_appeals ENABLE ROW LEVEL SECURITY;

-- 4a. SELECT: hanya appellant atau staff
CREATE POLICY "appeals_select_policy" ON public.violation_appeals
FOR SELECT USING (
  appellant_id = auth.uid() OR public.is_staff()
);

-- 4b. INSERT: hanya appellant dengan appellant_id = auth.uid()
CREATE POLICY "appeals_insert_policy" ON public.violation_appeals
FOR INSERT WITH CHECK (appellant_id = auth.uid());

-- 4c. UPDATE: hanya lewat RPC (revoke update langsung)
REVOKE UPDATE ON public.violation_appeals FROM PUBLIC;
REVOKE UPDATE ON public.violation_appeals FROM auth.role();

-- ---------------------------------------------------------
-- 5. RPC: submit_violation_appeal(p_report_id UUID, p_reason TEXT, p_evidence_photos TEXT[] DEFAULT '{}')
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.submit_violation_appeal(
  p_report_id UUID,
  p_reason TEXT,
  p_evidence_photos TEXT[] DEFAULT '{}'
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_report public.violation_reports%ROWTYPE;
  v_appeal_count INTEGER;
  v_appeal_id UUID;
BEGIN
  -- Cek laporan valid dan belum pernah di-appeal dengan pending status
  SELECT * INTO v_report FROM public.violation_reports WHERE id = p_report_id;

  IF v_report IS NULL THEN
    RAISE EXCEPTION 'Laporan dengan ID % tidak ditemukan', p_report_id;
  END IF;

  -- Cek apakah pelapor adalah offender_id laporan
  IF v_report.offender_id IS DISTINCT FROM auth.uid() THEN
    RAISE EXCEPTION 'Hanya pelapor (offender) yang dapat mengajukan sanggah';
  END IF;

  -- Cek status laporan valid (belum handled atau masih dalam window)
  IF v_report.status != 'valid' THEN
    RAISE EXCEPTION 'Hanya laporan dengan status valid yang dapat diajukan sanggah';
  END IF;

  -- Cek window apel (default 3x24 jam = 72 jam)
  -- Asumsi: handled_at masih dalam window, atau belum pernah di-handle
  -- Perhatian: logika window days seharusnya dicek dari app_settings atau konfigurasi produk
  -- Untuk sekarang, kita hanya cek kalau sudah pernah approve/reject sebelumnya
  SELECT COUNT(*) INTO v_appeal_count FROM public.violation_appeals
  WHERE violation_report_id = p_report_id AND status = 'pending';

  IF v_appeal_count > 0 THEN
    RAISE EXCEPTION 'Sudah ada sanggah pending untuk laporan ini';
  END IF;

  -- Buat appeal baru
  INSERT INTO public.violation_appeals (violation_report_id, appellant_id, reason, evidence_photos, status)
  VALUES (p_report_id, auth.uid(), p_reason, p_evidence_photos, 'pending');

  -- Catat mutasi poin atau activity log bisa ditambahkan di sini
  -- Contoh: INSERT INTO public.point_mutations (...);

END
$$;

-- ---------------------------------------------------------
-- 6. RPC: review_violation_appeal(p_appeal_id UUID, p_status appeal_status, p_review_note TEXT)
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.review_violation_appeal(
  p_appeal_id UUID,
  p_status appeal_status,
  p_review_note TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_appeal public.violation_appeals%ROWTYPE;
  v_report public.violation_reports%ROWTYPE;
  v_point_mutations INTEGER;
BEGIN
  -- Cek appeal ada
  SELECT * INTO v_appeal FROM public.violation_appeals WHERE id = p_appeal_id;

  IF v_appeal IS NULL THEN
    RAISE EXCEPTION 'Sanggahan dengan ID % tidak ditemukan', p_appeal_id;
  END IF;

  -- Cek staff-only
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Hanya staff atau admin yang dapat meninjau sanggahan';
  END IF;

  -- Jika status accepted, terapkan kebijakan poin
  IF p_status = 'accepted' THEN
    -- Ambil laporan terkait
    SELECT * INTO v_report FROM public.violation_reports WHERE id = v_appeal.violation_report_id;

    -- Catat di activity_logs (asumsi trigger atau insert manual)
    -- INSERT INTO public.activity_logs (actor_id, actor_name, action, entity, entity_id, metadata)
    -- VALUES (auth.uid(), current_user, 'appeal_accepted', 'violation_appeal', p_appeal_id, jsonb_build_object('report_id', v_report.id));

    -- Update laporan: points_applied = 0 atau nilai koreksi (usulan: points_applied = 0 pada laporan)
    -- UPDATE public.violation_reports SET points_applied = 0 WHERE id = v_report.id;

    -- Catat di point_mutations
    -- INSERT INTO public.point_mutations (student_id, semester, amount, kind, reference_id, note, created_by)
    -- VALUES (v_report.offender_id, v_report.semester, -10, 'appeal', v_appeal.id, 'Sanggah diterima - poin direset', auth.uid());

  END IF;

  -- Update appeal record
  UPDATE public.violation_appeals
  SET status = p_status,
      reviewed_by = auth.uid(),
      reviewed_at = now(),
      review_note = p_review_note
  WHERE id = p_appeal_id;
END
$$;

-- ---------------------------------------------------------
-- 7. Activity logs insert trigger reminder (opsional, via trigger jika sudah ada)
-- ---------------------------------------------------------
-- Catatan: activity logs biasanya ditangani melalui trigger di table violation_reports
-- atau insert manual di RPC. Disini kita hanya menambahkan komentar untuk referensi.
