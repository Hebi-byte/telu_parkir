-- Tel-U Parkir: Role model migration 2/2
-- Hardens RLS and RPC authorization around the user/admin + user_type model.
-- Run after 202612010004_role_model.sql.

ALTER TABLE public.profiles ALTER COLUMN role SET DEFAULT 'user';

-- Public signup always creates a regular mahasiswa. Staff/lecturer accounts are
-- created or promoted by an administrator; metadata must not grant privileges.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (
    id, full_name, email, phone, role, user_type, nim, study_program
  )
  VALUES (
    NEW.id,
    COALESCE(NULLIF(btrim(NEW.raw_user_meta_data ->> 'full_name'), ''), split_part(COALESCE(NEW.email, 'user'), '@', 1)),
    COALESCE(NEW.email, ''),
    NULLIF(btrim(NEW.raw_user_meta_data ->> 'phone'), ''),
    'user',
    'mahasiswa',
    NULLIF(btrim(NEW.raw_user_meta_data ->> 'nim'), ''),
    NULLIF(btrim(NEW.raw_user_meta_data ->> 'study_program'), '')
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.guard_profile_sensitive_columns()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_caller_role public.user_role;
BEGIN
  IF auth.uid() IS NULL THEN
    RETURN NEW;
  END IF;

  v_caller_role := public.current_user_role();

  IF v_caller_role IS DISTINCT FROM 'admin' THEN
    IF NEW.role IS DISTINCT FROM OLD.role THEN
      RAISE EXCEPTION 'Only administrators can change user roles.';
    END IF;
    IF NEW.user_type IS DISTINCT FROM OLD.user_type THEN
      RAISE EXCEPTION 'Only administrators can change user type.';
    END IF;
    IF NEW.staff_id IS DISTINCT FROM OLD.staff_id THEN
      RAISE EXCEPTION 'Only administrators can change staff_id.';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION public.is_staff()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid()
      AND (role = 'admin' OR user_type = 'satpam')
  );
$$;

GRANT EXECUTE ON FUNCTION public.is_staff() TO authenticated;

CREATE OR REPLACE FUNCTION public.resolve_staff_login_email(p_staff_id TEXT)
RETURNS TEXT
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT email
  FROM public.profiles
  WHERE upper(staff_id) = upper(btrim(p_staff_id))
    AND (role = 'admin' OR user_type = 'satpam')
  LIMIT 1;
$$;

-- Profiles and vehicles: staff (satpam) and admin get operational access.
DROP POLICY IF EXISTS "profiles_select_own_or_staff" ON public.profiles;
CREATE POLICY "profiles_select_own_or_staff"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (id = auth.uid() OR public.is_staff());

DROP POLICY IF EXISTS "vehicles_select_own_or_staff" ON public.vehicles;
CREATE POLICY "vehicles_select_own_or_staff"
  ON public.vehicles FOR SELECT
  TO authenticated
  USING (owner_id = auth.uid() OR public.is_staff());

DROP POLICY IF EXISTS "vehicles_insert_own" ON public.vehicles;
CREATE POLICY "vehicles_insert_own"
  ON public.vehicles FOR INSERT
  TO authenticated
  WITH CHECK (owner_id = auth.uid() OR public.is_staff());

DROP POLICY IF EXISTS "vehicles_update_own_or_admin" ON public.vehicles;
CREATE POLICY "vehicles_update_own_or_admin"
  ON public.vehicles FOR UPDATE
  TO authenticated
  USING (owner_id = auth.uid() OR public.is_staff())
  WITH CHECK (owner_id = auth.uid() OR public.is_staff());

DROP POLICY IF EXISTS "vehicles_delete_own_or_admin" ON public.vehicles;
CREATE POLICY "vehicles_delete_own_or_admin"
  ON public.vehicles FOR DELETE
  TO authenticated
  USING (owner_id = auth.uid() OR public.is_staff());

DROP POLICY IF EXISTS "violation_reports_select_scoped" ON public.violation_reports;
CREATE POLICY "violation_reports_select_scoped"
  ON public.violation_reports FOR SELECT
  TO authenticated
  USING (reporter_id = auth.uid() OR offender_id = auth.uid() OR public.is_staff());

DROP POLICY IF EXISTS "violation_reports_update_staff" ON public.violation_reports;
CREATE POLICY "violation_reports_update_staff"
  ON public.violation_reports FOR UPDATE
  TO authenticated
  USING (public.is_staff())
  WITH CHECK (public.is_staff());

DROP POLICY IF EXISTS "key_reports_select_authenticated" ON public.key_reports;
CREATE POLICY "key_reports_select_authenticated"
  ON public.key_reports FOR SELECT
  TO authenticated
  USING (public.is_staff() OR reported_by = auth.uid() OR owner_id = auth.uid());

DROP POLICY IF EXISTS "key_reports_insert_scoped" ON public.key_reports;
CREATE POLICY "key_reports_insert_scoped"
  ON public.key_reports FOR INSERT
  TO authenticated
  WITH CHECK ((reported_by = auth.uid() AND status IN ('lost', 'found')) OR public.is_staff());

DROP POLICY IF EXISTS "key_reports_update_staff" ON public.key_reports;
CREATE POLICY "key_reports_update_staff"
  ON public.key_reports FOR UPDATE
  TO authenticated
  USING (public.is_staff())
  WITH CHECK (public.is_staff());

DROP POLICY IF EXISTS "key_handling_logs_select_authenticated" ON public.key_handling_logs;
CREATE POLICY "key_handling_logs_select_authenticated"
  ON public.key_handling_logs FOR SELECT
  TO authenticated
  USING (public.is_staff());

DROP POLICY IF EXISTS "key_handling_logs_insert_staff" ON public.key_handling_logs;
CREATE POLICY "key_handling_logs_insert_staff"
  ON public.key_handling_logs FOR INSERT
  TO authenticated
  WITH CHECK (public.is_staff());

DROP POLICY IF EXISTS "student_follow_ups_select_scoped" ON public.student_follow_ups;
CREATE POLICY "student_follow_ups_select_scoped"
  ON public.student_follow_ups FOR SELECT
  TO authenticated
  USING (student_id = auth.uid() OR public.is_staff());

-- Atomic actions: staff-only, with bounds checks.
CREATE OR REPLACE FUNCTION public.verify_violation_report(
  p_report_id UUID,
  p_points_applied INTEGER DEFAULT NULL
)
RETURNS public.violation_reports
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_report public.violation_reports;
BEGIN
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Unauthorized: only satpam or admin can verify reports.';
  END IF;

  SELECT * INTO v_report
  FROM public.violation_reports
  WHERE id = p_report_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Violation report not found.';
  END IF;

  IF v_report.status <> 'pending' THEN
    RAISE EXCEPTION 'Report % has already been processed (status: %).', v_report.report_code, v_report.status;
  END IF;

  IF p_points_applied IS NOT NULL
     AND (p_points_applied < 0 OR p_points_applied > v_report.potential_points) THEN
    RAISE EXCEPTION 'Points applied must be between 0 and %', v_report.potential_points;
  END IF;

  UPDATE public.violation_reports
  SET
    status = 'valid',
    points_applied = COALESCE(p_points_applied, v_report.potential_points),
    handled_by = auth.uid(),
    handled_at = timezone('utc', now()),
    rejection_reason = NULL,
    rejection_explanation = NULL
  WHERE id = p_report_id
  RETURNING * INTO v_report;

  RETURN v_report;
END;
$$;

CREATE OR REPLACE FUNCTION public.reject_violation_report(
  p_report_id UUID,
  p_reason TEXT,
  p_explanation TEXT DEFAULT NULL
)
RETURNS public.violation_reports
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_report public.violation_reports;
BEGIN
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Unauthorized: only satpam or admin can reject reports.';
  END IF;

  IF p_reason IS NULL OR btrim(p_reason) = '' THEN
    RAISE EXCEPTION 'Rejection reason is required.';
  END IF;

  SELECT * INTO v_report
  FROM public.violation_reports
  WHERE id = p_report_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Violation report not found.';
  END IF;

  IF v_report.status <> 'pending' THEN
    RAISE EXCEPTION 'Report % has already been processed (status: %).', v_report.report_code, v_report.status;
  END IF;

  UPDATE public.violation_reports
  SET
    status = 'rejected',
    points_applied = 0,
    rejection_reason = btrim(p_reason),
    rejection_explanation = NULLIF(btrim(p_explanation), ''),
    handled_by = auth.uid(),
    handled_at = timezone('utc', now())
  WHERE id = p_report_id
  RETURNING * INTO v_report;

  RETURN v_report;
END;
$$;

CREATE OR REPLACE FUNCTION public.return_key_report(
  p_key_report_id UUID,
  p_recipient_name TEXT,
  p_return_location TEXT,
  p_identity_verified BOOLEAN DEFAULT TRUE,
  p_receipt_saved BOOLEAN DEFAULT TRUE
)
RETURNS public.key_reports
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor_name TEXT;
  v_key public.key_reports;
BEGIN
  IF NOT public.is_staff() THEN
    RAISE EXCEPTION 'Unauthorized: only satpam or admin can process key returns.';
  END IF;

  IF p_recipient_name IS NULL OR btrim(p_recipient_name) = '' THEN
    RAISE EXCEPTION 'Recipient name is required.';
  END IF;

  IF p_return_location IS NULL OR btrim(p_return_location) = '' THEN
    RAISE EXCEPTION 'Return location is required.';
  END IF;

  SELECT full_name INTO v_actor_name
  FROM public.profiles
  WHERE id = auth.uid();

  SELECT * INTO v_key
  FROM public.key_reports
  WHERE id = p_key_report_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Key report not found.';
  END IF;

  IF v_key.status = 'returned' THEN
    RAISE EXCEPTION 'Key % has already been returned.', v_key.key_code;
  END IF;

  UPDATE public.key_reports
  SET
    status = 'returned',
    recipient_name = btrim(p_recipient_name),
    return_location = btrim(p_return_location),
    returned_at = timezone('utc', now()),
    handled_by = auth.uid(),
    identity_verified = COALESCE(p_identity_verified, TRUE),
    receipt_saved = COALESCE(p_receipt_saved, TRUE)
  WHERE id = p_key_report_id
  RETURNING * INTO v_key;

  INSERT INTO public.key_handling_logs (
    key_report_id,
    action,
    actor_id,
    actor_name
  )
  VALUES (
    p_key_report_id,
    'Kunci diserahkan kepada ' || btrim(p_recipient_name),
    auth.uid(),
    COALESCE(v_actor_name, 'Petugas')
  );

  RETURN v_key;
END;
$$;

-- Leaderboard: anonymized for regular users, full for staff/admin.
CREATE OR REPLACE FUNCTION public.get_semester_leaderboard(
  p_semester TEXT DEFAULT '2026-ganjil',
  p_limit INTEGER DEFAULT 20
)
RETURNS TABLE (
  student_id UUID,
  full_name TEXT,
  nim TEXT,
  study_program TEXT,
  total_points BIGINT,
  violation_count BIGINT
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    p.id AS student_id,
    CASE WHEN public.is_staff() THEN p.full_name ELSE 'Mahasiswa ' || RIGHT(p.nim, 4) END AS full_name,
    CASE WHEN public.is_staff() THEN p.nim ELSE RIGHT(p.nim, 4) END AS nim,
    CASE WHEN public.is_staff() THEN p.study_program ELSE '-' END AS study_program,
    COALESCE(SUM(vr.points_applied), 0)::BIGINT AS total_points,
    COUNT(vr.id)::BIGINT AS violation_count
  FROM public.profiles p
  LEFT JOIN public.violation_reports vr
    ON vr.offender_id = p.id
    AND vr.status = 'valid'
    AND vr.semester = p_semester
  WHERE p.user_type = 'mahasiswa'
  GROUP BY p.id, p.full_name, p.nim, p.study_program
  ORDER BY total_points DESC, violation_count DESC, p.full_name ASC
  LIMIT LEAST(GREATEST(p_limit, 1), 100);
$$;

-- Sensitive transitions go through RPCs only.
REVOKE UPDATE, DELETE ON public.violation_reports FROM authenticated;
REVOKE UPDATE, DELETE ON public.key_reports FROM authenticated;
REVOKE INSERT ON public.key_handling_logs FROM authenticated;