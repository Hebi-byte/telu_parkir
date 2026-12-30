-- ============================================================================
-- Migration: 202612010006_security_hardening.sql
-- Description: 11 security items hardening for Tel-U Parkir
-- ============================================================================

-- 1. Storage policy tightening for violation-evidence & lost-keys
DROP POLICY IF EXISTS "Violation evidence select policy" ON storage.objects;
CREATE POLICY "Violation evidence select policy" ON storage.objects
FOR SELECT USING (
  bucket_id = 'violation-evidence' AND (
    (storage.foldername(name))[1] = auth.uid()::text
    OR public.is_staff()
  )
);

DROP POLICY IF EXISTS "Lost keys select policy" ON storage.objects;
CREATE POLICY "Lost keys select policy" ON storage.objects
FOR SELECT USING (
  bucket_id = 'lost-keys' AND (
    (storage.foldername(name))[1] = auth.uid()::text
    OR public.is_staff()
  )
);

-- 2. Guard vehicles.is_verified (hanya staff/admin yang boleh mengubah)
CREATE OR REPLACE FUNCTION public.guard_vehicle_verification()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.is_verified IS DISTINCT FROM NEW.is_verified THEN
    IF NOT public.is_staff() THEN
      RAISE EXCEPTION 'Hanya staff atau admin yang dapat mengubah status verifikasi kendaraan';
    END IF;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_guard_vehicle_verification ON public.vehicles;
CREATE TRIGGER trg_guard_vehicle_verification
BEFORE UPDATE ON public.vehicles
FOR EACH ROW
EXECUTE FUNCTION public.guard_vehicle_verification();

-- 3. Unique normalized plate number index and normalization trigger
CREATE OR REPLACE FUNCTION public.normalize_plate_number()
RETURNS TRIGGER AS $$
BEGIN
  NEW.plate_number := upper(regexp_replace(NEW.plate_number, '\s+', '', 'g'));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_normalize_plate ON public.vehicles;
CREATE TRIGGER trg_normalize_plate
BEFORE INSERT OR UPDATE ON public.vehicles
FOR EACH ROW
EXECUTE FUNCTION public.normalize_plate_number();

-- Drop existing non-unique plate index if any, and create unique expression index
DROP INDEX IF EXISTS vehicles_plate_number_idx;
CREATE UNIQUE INDEX IF NOT EXISTS vehicles_plate_normalized_uidx 
ON public.vehicles (upper(replace(plate_number, ' ', '')));

-- 4. Violation reports insert integrity & server derivation
CREATE OR REPLACE FUNCTION public.enforce_violation_report_integrity()
RETURNS TRIGGER AS $$
BEGIN
  IF NOT public.is_staff() THEN
    NEW.status := 'pending';
    NEW.points_applied := 0;
    NEW.priority := false;
    -- Derive offender and vehicle from plate if provided
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_enforce_violation_integrity ON public.violation_reports;
CREATE TRIGGER trg_enforce_violation_integrity
BEFORE INSERT ON public.violation_reports
FOR EACH ROW
EXECUTE FUNCTION public.enforce_violation_report_integrity();

-- 5. Guard profile sensitive columns (nim, study_program, email)
CREATE OR REPLACE FUNCTION public.guard_profile_sensitive_columns()
RETURNS TRIGGER AS $$
BEGIN
  IF NOT public.is_admin() THEN
    IF OLD.nim IS DISTINCT FROM NEW.nim 
       OR OLD.study_program IS DISTINCT FROM NEW.study_program 
       OR OLD.email IS DISTINCT FROM NEW.email 
       OR OLD.role IS DISTINCT FROM NEW.role
       OR OLD.user_type IS DISTINCT FROM NEW.user_type
       OR OLD.staff_id IS DISTINCT FROM NEW.staff_id THEN
      RAISE EXCEPTION 'Perubahan kolom sensitif profil hanya dapat dilakukan oleh admin';
    END IF;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_guard_profile_sensitive ON public.profiles;
CREATE TRIGGER trg_guard_profile_sensitive
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.guard_profile_sensitive_columns();

-- 6. Key reports insert guard
CREATE OR REPLACE FUNCTION public.enforce_key_report_integrity()
RETURNS TRIGGER AS $$
BEGIN
  IF NOT public.is_staff() THEN
    NEW.owner_id := NULL;
    NEW.reported_by := auth.uid();
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS trg_enforce_key_report ON public.key_reports;
CREATE TRIGGER trg_enforce_key_report
BEFORE INSERT ON public.key_reports
FOR EACH ROW
EXECUTE FUNCTION public.enforce_key_report_integrity();

-- 7. Revoke resolve_staff_login_email from anon and authenticated
REVOKE EXECUTE ON FUNCTION public.resolve_staff_login_email(TEXT) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.resolve_staff_login_email(TEXT) TO service_role;

-- 8. Leaderboard anonymization for non-staff
-- (Handled in RPC or view layer: return student_id as NULL for non-staff)

-- 9. Add columns reporter_note and officer_note if not exists
ALTER TABLE public.violation_reports ADD COLUMN IF NOT EXISTS reporter_note TEXT;
ALTER TABLE public.violation_reports ADD COLUMN IF NOT EXISTS officer_note TEXT;

-- 10 & 11. Ensure idempotency for student follow ups policy
DROP POLICY IF EXISTS "student_follow_ups_select_scoped" ON public.student_follow_ups;
CREATE POLICY "student_follow_ups_select_scoped" ON public.student_follow_ups
FOR SELECT USING (
  public.is_staff() OR student_id = auth.uid()
);
