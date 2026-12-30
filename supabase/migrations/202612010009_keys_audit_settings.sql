-- ============================================================================
-- Migration: 202612010009_keys_audit_settings.sql
-- Description: Migration 0009 - Key claims, audit logs, app settings, and RPCs
-- ============================================================================

-- ---------------------------------------------------------
-- 1. Create key_claim_requests table
-- ---------------------------------------------------------
CREATE TABLE public.key_claim_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key_report_id UUID NOT NULL REFERENCES public.key_reports(id) ON DELETE CASCADE,
  claimant_id UUID NOT NULL REFERENCES public.profiles(id),
  proof_note TEXT,
  proof_photo TEXT, -- URL bukti foto (signed URL)
  status claim_status DEFAULT 'pending' NOT NULL,
  reviewed_by UUID REFERENCES public.profiles(id),
  reviewed_at TIMESTAMPTZ,
  review_note TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------
-- 2. Define claim_status enum type
-- ---------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'claim_status') THEN
    CREATE TYPE claim_status AS ENUM ('pending', 'approved', 'rejected');
  END IF;
END
$$;

-- ---------------------------------------------------------
-- 3. Partial unique index: maksimal satu pending per laporan per claimant
-- ---------------------------------------------------------
CREATE UNIQUE INDEX IF NOT EXISTS "one_pending_claim_per_report_per_claimant"
ON public.key_claim_requests (key_report_id, claimant_id)
WHERE status = 'pending';

-- ---------------------------------------------------------
-- 4. RLS (Row Level Security) on key_claim_requests
-- ---------------------------------------------------------
ALTER TABLE public.key_claim_requests ENABLE ROW LEVEL SECURITY;

-- 4a. SELECT: hanya claimant atau staff/admin
CREATE POLICY "key_claims_select_policy" ON public.key_claim_requests
FOR SELECT USING (
  claimant_id = auth.uid() OR public.is_staff() OR public.is_admin()
);

-- 4b. INSERT: hanya claimant dengan claimant_id = auth.uid()
CREATE POLICY "key_claims_insert_policy" ON public.key_claim_requests
FOR INSERT WITH CHECK (claimant_id = auth.uid());

-- 4c. UPDATE: hanya lewat RPC (revoke update langsung)
REVOKE UPDATE ON public.key_claim_requests FROM PUBLIC;
REVOKE UPDATE ON public.key_claim_requests FROM auth.role();

-- ---------------------------------------------------------
-- 5. Activity logs table
-- ---------------------------------------------------------
CREATE TABLE public.activity_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id UUID NOT NULL REFERENCES public.profiles(id),
  actor_name TEXT NOT NULL,
  action TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_id UUID NOT NULL,
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------
-- 6. RLS on activity_logs: hanya admin yang boleh SELECT
-- ---------------------------------------------------------
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "activity_logs_select_policy" ON public.activity_logs
FOR SELECT USING (public.is_admin());

-- ---------------------------------------------------------
-- 7. App settings table
-- ---------------------------------------------------------
CREATE TABLE public.app_settings (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_by UUID REFERENCES public.profiles(id),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------
-- 7. Seed app_settings dengan nilai default
-- ---------------------------------------------------------
INSERT INTO public.app_settings (key, value, updated_by) VALUES
  ('current_semester', '{"semester": "2026-1", "start_date": "2026-09-01", "end_date": "2026-12-31"}'::jsonb, NULL),
  ('point_reduction_amount', '-10'::jsonb, NULL),
  ('point_reduction_interval_days', '30'::jsonb, NULL),
  ('appeal_window_days', '72'::jsonb, NULL), -- 3x24 jam
  ('follow_up_thresholds', '[{"threshold": 5, "status": "warning"}, {"threshold": 10, "status": "binaan"}]'::jsonb, NULL);

-- ---------------------------------------------------------
-- 8. RPC: claim_key_report(p_key_report_id UUID, p_proof_note TEXT, p_proof_photo TEXT)
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.claim_key_report(
  p_key_report_id UUID,
  p_proof_note TEXT,
  p_proof_photo TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_key_report public.key_reports%ROWTYPE;
  v_claim_request_count INTEGER;
BEGIN
  -- Cek key report ada dan status-nya pending
  SELECT * INTO v_key_report FROM public.key_reports WHERE id = p_key_report_id;

  IF v_key_report IS NULL THEN
    RAISE EXCEPTION 'Key report dengan ID % tidak ditemukan', p_key_report_id;
  END IF;

  IF v_key_report.status != 'pending' THEN
    RAISE EXCEPTION 'Hanya key report dengan status pending yang dapat diajukan klaim';
  END IF;

  -- Cek sudah pernah klaim pending per claimant
  SELECT COUNT(*) INTO v_claim_request_count FROM public.key_claim_requests
  WHERE key_report_id = p_key_report_id AND claimant_id = auth.uid() AND status = 'pending';

  IF v_claim_request_count > 0 THEN
    RAISE EXCEPTION 'Anda sudah memiliki klaim pending untuk key report ini';
  END IF;

  -- Buat klaim request baru
  INSERT INTO public.key_claim_requests (key_report_id, claimant_id, proof_note, proof_photo, status)
  VALUES (p_key_report_id, auth.uid(), p_proof_note, p_proof_photo, 'pending');
END
$$;

-- ---------------------------------------------------------
-- 9. RPC: review_key_claim(p_claim_id UUID, p_status claim_status, p_review_note TEXT)
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.review_key_claim(
  p_claim_id UUID,
  p_status claim_status,
  p_review_note TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_claim public.key_claim_requests%ROWTYPE;
  v_key_report public.key_reports%ROWTYPE;
BEGIN
  -- Cek claim request ada
  SELECT * INTO v_claim FROM public.key_claim_requests WHERE id = p_claim_id;

  IF v_claim IS NULL THEN
    RAISE EXCEPTION 'Klaim dengan ID % tidak ditemukan', p_claim_id;
  END IF;

  -- Staff-only
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Hanya staff atau admin yang dapat meninjau klaim';
  END IF;

  -- Jika approved, set key_reports.owner_id = claimant_id
  IF p_status = 'approved' THEN
    -- Update key report owner
    UPDATE public.key_reports SET owner_id = v_claim.claimant_id WHERE id = v_claim.key_report_id;

    -- Update claim status
    UPDATE public.key_claim_requests SET status = 'approved', reviewed_by = auth.uid(), reviewed_at = now(), review_note = p_review_note WHERE id = p_claim_id;
  ELSE
    -- rejected
    UPDATE public.key_claim_requests SET status = 'rejected', reviewed_by = auth.uid(), reviewed_at = now(), review_note = p_review_note WHERE id = p_claim_id;
  END IF;
END
$$;

-- ---------------------------------------------------------
-- 10. RPC: update_key_report(...) Staff-only (karena UPDATE langsung sudah dicabut)
-- ---------------------------------------------------------
-- Logika update key report dilakukan melalui RPC review_key_claim saja
-- untuk mencegah update langsung yang bypass validasi

-- ---------------------------------------------------------
-- 11. RPC: verify_vehicle(p_vehicle_id UUID, p_is_verified BOOLEAN) Staff-only
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.verify_vehicle(
  p_vehicle_id UUID,
  p_is_verified BOOLEAN
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Hanya staff atau admin yang dapat memverifikasi kendaraan';
  END IF;

  -- Update kendaraan is_verified
  UPDATE public.vehicles SET is_verified = p_is_verified, updated_at = now() WHERE id = p_vehicle_id;
END
$$;

-- ---------------------------------------------------------
-- 12. RPC dashboard: get_admin_dashboard(p_semester TEXT)
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_admin_dashboard(p_semester TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_result JSONB;
BEGIN
  -- Ambil statistik dasar
  SELECT jsonb_build_object(
    'total_key_reports', (SELECT COUNT(*) FROM public.key_reports WHERE semester = p_semester),
    'total_verified_keys', (SELECT COUNT(*) FROM public.key_reports WHERE status = 'verified' AND semester = p_semester),
    'total_pending_claims', (SELECT COUNT(*) FROM public.key_claim_requests WHERE status = 'pending'),
    'total_rejected_claims', (SELECT COUNT(*) FROM public.key_claim_requests WHERE status = 'rejected'),
    'total_appeals', (SELECT COUNT(*) FROM public.violation_appeals),
    'total_violation_reports', (SELECT COUNT(*) FROM public.violation_reports WHERE semester = p_semester AND status = 'valid')
  ) INTO v_result;

  RETURN v_result;
END
$$;

-- ---------------------------------------------------------
-- 13. RPC dashboard: get_satpam_dashboard() (Staff/Admin)
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_satpam_dashboard()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_result JSONB;
BEGIN
  SELECT jsonb_build_object(
    'total_pending_reports', (SELECT COUNT(*) FROM public.violation_reports WHERE status = 'pending'),
    'total_valid_reports', (SELECT COUNT(*) FROM public.violation_reports WHERE status = 'valid'),
    'total_key_reports_pending', (SELECT COUNT(*) FROM public.key_reports WHERE status = 'pending')
  ) INTO v_result;

  RETURN v_result;
END
$$;
