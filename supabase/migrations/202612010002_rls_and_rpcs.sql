-- Tel-U Parkir: Row Level Security (RLS) Policies & Atomic RPCs

-- 1. Role lookup helper (avoids recursive RLS evaluation on public.profiles)
CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS public.user_role
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT role FROM public.profiles WHERE id = auth.uid();
$$;

-- Prevent non-admin users from self-escalating role or staff_id
CREATE OR REPLACE FUNCTION public.guard_profile_sensitive_columns()
RETURNS TRIGGER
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
    IF NEW.staff_id IS DISTINCT FROM OLD.staff_id THEN
      RAISE EXCEPTION 'Only administrators can change staff_id.';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_profiles_guard_sensitive ON public.profiles;
CREATE TRIGGER trg_profiles_guard_sensitive
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.guard_profile_sensitive_columns();

-- 2. Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.parking_zones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.violation_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_follow_ups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.key_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.key_handling_logs ENABLE ROW LEVEL SECURITY;

-- 3. Profiles policies
DROP POLICY IF EXISTS "profiles_select_own_or_staff" ON public.profiles;
CREATE POLICY "profiles_select_own_or_staff"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (
    id = auth.uid()
    OR public.current_user_role() IN ('satpam', 'admin')
  );

DROP POLICY IF EXISTS "profiles_update_own_or_admin" ON public.profiles;
CREATE POLICY "profiles_update_own_or_admin"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (
    id = auth.uid()
    OR public.current_user_role() = 'admin'
  )
  WITH CHECK (
    id = auth.uid()
    OR public.current_user_role() = 'admin'
  );

-- 4. Parking Zones policies
DROP POLICY IF EXISTS "parking_zones_select_authenticated" ON public.parking_zones;
CREATE POLICY "parking_zones_select_authenticated"
  ON public.parking_zones FOR SELECT
  TO authenticated
  USING (is_active = TRUE OR public.current_user_role() = 'admin');

DROP POLICY IF EXISTS "parking_zones_admin_all" ON public.parking_zones;
CREATE POLICY "parking_zones_admin_all"
  ON public.parking_zones FOR ALL
  TO authenticated
  USING (public.current_user_role() = 'admin')
  WITH CHECK (public.current_user_role() = 'admin');

-- 5. Vehicles policies
DROP POLICY IF EXISTS "vehicles_select_own_or_staff" ON public.vehicles;
CREATE POLICY "vehicles_select_own_or_staff"
  ON public.vehicles FOR SELECT
  TO authenticated
  USING (
    owner_id = auth.uid()
    OR public.current_user_role() IN ('satpam', 'admin')
  );

DROP POLICY IF EXISTS "vehicles_insert_own" ON public.vehicles;
CREATE POLICY "vehicles_insert_own"
  ON public.vehicles FOR INSERT
  TO authenticated
  WITH CHECK (
    owner_id = auth.uid()
    OR public.current_user_role() = 'admin'
  );

DROP POLICY IF EXISTS "vehicles_update_own_or_admin" ON public.vehicles;
CREATE POLICY "vehicles_update_own_or_admin"
  ON public.vehicles FOR UPDATE
  TO authenticated
  USING (
    owner_id = auth.uid()
    OR public.current_user_role() = 'admin'
  )
  WITH CHECK (
    owner_id = auth.uid()
    OR public.current_user_role() = 'admin'
  );

DROP POLICY IF EXISTS "vehicles_delete_own_or_admin" ON public.vehicles;
CREATE POLICY "vehicles_delete_own_or_admin"
  ON public.vehicles FOR DELETE
  TO authenticated
  USING (
    owner_id = auth.uid()
    OR public.current_user_role() = 'admin'
  );

-- 6. Violation Reports policies
DROP POLICY IF EXISTS "violation_reports_select_scoped" ON public.violation_reports;
CREATE POLICY "violation_reports_select_scoped"
  ON public.violation_reports FOR SELECT
  TO authenticated
  USING (
    reporter_id = auth.uid()
    OR offender_id = auth.uid()
    OR public.current_user_role() IN ('satpam', 'admin')
  );

DROP POLICY IF EXISTS "violation_reports_insert_authenticated" ON public.violation_reports;
CREATE POLICY "violation_reports_insert_authenticated"
  ON public.violation_reports FOR INSERT
  TO authenticated
  WITH CHECK (
    reporter_id = auth.uid()
    AND status = 'pending'
    AND points_applied = 0
  );

DROP POLICY IF EXISTS "violation_reports_update_staff" ON public.violation_reports;
CREATE POLICY "violation_reports_update_staff"
  ON public.violation_reports FOR UPDATE
  TO authenticated
  USING (public.current_user_role() IN ('satpam', 'admin'))
  WITH CHECK (public.current_user_role() IN ('satpam', 'admin'));

-- 7. Student Follow-ups policies
DROP POLICY IF EXISTS "student_follow_ups_select_scoped" ON public.student_follow_ups;
CREATE POLICY "student_follow_ups_select_scoped"
  ON public.student_follow_ups FOR SELECT
  TO authenticated
  USING (
    student_id = auth.uid()
    OR public.current_user_role() IN ('satpam', 'admin')
  );

DROP POLICY IF EXISTS "student_follow_ups_admin_write" ON public.student_follow_ups;
CREATE POLICY "student_follow_ups_admin_write"
  ON public.student_follow_ups FOR ALL
  TO authenticated
  USING (public.current_user_role() = 'admin')
  WITH CHECK (public.current_user_role() = 'admin');

-- 8. Key Reports policies
DROP POLICY IF EXISTS "key_reports_select_authenticated" ON public.key_reports;
CREATE POLICY "key_reports_select_authenticated"
  ON public.key_reports FOR SELECT
  TO authenticated
  USING (TRUE);

DROP POLICY IF EXISTS "key_reports_insert_scoped" ON public.key_reports;
CREATE POLICY "key_reports_insert_scoped"
  ON public.key_reports FOR INSERT
  TO authenticated
  WITH CHECK (
    (
      reported_by = auth.uid()
      AND status = 'lost'
    )
    OR public.current_user_role() IN ('satpam', 'admin')
  );

DROP POLICY IF EXISTS "key_reports_update_staff" ON public.key_reports;
CREATE POLICY "key_reports_update_staff"
  ON public.key_reports FOR UPDATE
  TO authenticated
  USING (public.current_user_role() IN ('satpam', 'admin'))
  WITH CHECK (public.current_user_role() IN ('satpam', 'admin'));

-- 9. Key Handling Logs policies
DROP POLICY IF EXISTS "key_handling_logs_select_authenticated" ON public.key_handling_logs;
CREATE POLICY "key_handling_logs_select_authenticated"
  ON public.key_handling_logs FOR SELECT
  TO authenticated
  USING (TRUE);

DROP POLICY IF EXISTS "key_handling_logs_insert_staff" ON public.key_handling_logs;
CREATE POLICY "key_handling_logs_insert_staff"
  ON public.key_handling_logs FOR INSERT
  TO authenticated
  WITH CHECK (public.current_user_role() IN ('satpam', 'admin'));

-- 10. Atomic RPCs

-- Verify a pending violation report and apply points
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
  v_role public.user_role;
  v_report public.violation_reports;
BEGIN
  v_role := public.current_user_role();
  IF v_role NOT IN ('satpam', 'admin') THEN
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

  UPDATE public.violation_reports
  SET
    status = 'valid',
    points_applied = COALESCE(p_points_applied, potential_points),
    handled_by = auth.uid(),
    handled_at = timezone('utc', now()),
    rejection_reason = NULL,
    rejection_explanation = NULL
  WHERE id = p_report_id
  RETURNING * INTO v_report;

  RETURN v_report;
END;
$$;

-- Reject a pending violation report with reason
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
  v_role public.user_role;
  v_report public.violation_reports;
BEGIN
  v_role := public.current_user_role();
  IF v_role NOT IN ('satpam', 'admin') THEN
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

-- Atomically mark a key report as returned and append an audit log entry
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
  v_role public.user_role;
  v_actor_name TEXT;
  v_key public.key_reports;
BEGIN
  v_role := public.current_user_role();
  IF v_role NOT IN ('satpam', 'admin') THEN
    RAISE EXCEPTION 'Unauthorized: only satpam or admin can process key returns.';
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

-- Aggregated semester leaderboard (safe public summary without PII like email/phone)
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
    p.full_name,
    p.nim,
    p.study_program,
    COALESCE(SUM(vr.points_applied), 0)::BIGINT AS total_points,
    COUNT(vr.id)::BIGINT AS violation_count
  FROM public.profiles p
  LEFT JOIN public.violation_reports vr
    ON vr.offender_id = p.id
    AND vr.status = 'valid'
    AND vr.semester = p_semester
  WHERE p.role = 'mahasiswa'
  GROUP BY p.id, p.full_name, p.nim, p.study_program
  ORDER BY total_points DESC, violation_count DESC, p.full_name ASC
  LIMIT LEAST(GREATEST(p_limit, 1), 100);
$$;

-- Resolve Satpam/Admin staff_id (e.g. SEC-2026-084 / ADM-2026-001) to email for login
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
    AND role IN ('satpam', 'admin')
  LIMIT 1;
$$;

GRANT EXECUTE ON FUNCTION public.verify_violation_report(UUID, INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reject_violation_report(UUID, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.return_key_report(UUID, TEXT, TEXT, BOOLEAN, BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_semester_leaderboard(TEXT, INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION public.resolve_staff_login_email(TEXT) TO anon, authenticated;
