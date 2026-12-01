-- Tel-U Parkir: Initial PostgreSQL Schema for Supabase
-- Run this first in Supabase SQL Editor or via `supabase db push`.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. Enums
DO $$ BEGIN
  CREATE TYPE public.user_role AS ENUM ('mahasiswa', 'satpam', 'admin');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.vehicle_type AS ENUM ('motor', 'mobil');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.report_status AS ENUM ('pending', 'valid', 'rejected');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.follow_up_status AS ENUM (
    'Dalam pemantauan',
    'Peringatan dikirim',
    'Perlu pembinaan',
    'Selesai'
  );
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

DO $$ BEGIN
  CREATE TYPE public.key_status AS ENUM ('lost', 'found', 'returned');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

-- 2. Sequences for human-readable codes
CREATE SEQUENCE IF NOT EXISTS public.violation_report_code_seq START WITH 8825;
CREATE SEQUENCE IF NOT EXISTS public.found_key_code_seq START WITH 205;
CREATE SEQUENCE IF NOT EXISTS public.lost_key_code_seq START WITH 88;

-- 3. Utility trigger function for updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = timezone('utc', now());
  RETURN NEW;
END;
$$;

-- 4. Profiles (1-to-1 with auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  role public.user_role NOT NULL DEFAULT 'mahasiswa',
  nim TEXT UNIQUE,
  study_program TEXT,
  staff_id TEXT UNIQUE,
  assigned_post TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  CONSTRAINT profiles_nim_not_blank CHECK (nim IS NULL OR length(btrim(nim)) > 0),
  CONSTRAINT profiles_staff_id_not_blank CHECK (staff_id IS NULL OR length(btrim(staff_id)) > 0)
);

CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_nim ON public.profiles(nim) WHERE nim IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_profiles_staff_id ON public.profiles(staff_id) WHERE staff_id IS NOT NULL;

DROP TRIGGER IF EXISTS trg_profiles_updated_at ON public.profiles;
CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- Auto-create profile when a new auth user signs up.
-- Role is intentionally locked to 'mahasiswa' on public signup;
-- Satpam and Admin accounts must be promoted by an administrator or service_role.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (
    id,
    full_name,
    email,
    phone,
    role,
    nim,
    study_program
  )
  VALUES (
    NEW.id,
    COALESCE(NULLIF(btrim(NEW.raw_user_meta_data ->> 'full_name'), ''), split_part(COALESCE(NEW.email, 'user'), '@', 1)),
    COALESCE(NEW.email, ''),
    NULLIF(btrim(NEW.raw_user_meta_data ->> 'phone'), ''),
    'mahasiswa',
    NULLIF(btrim(NEW.raw_user_meta_data ->> 'nim'), ''),
    NULLIF(btrim(NEW.raw_user_meta_data ->> 'study_program'), '')
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- 5. Parking Zones & Guard Posts
CREATE TABLE IF NOT EXISTS public.parking_zones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  post_name TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

-- 6. Vehicles
CREATE TABLE IF NOT EXISTS public.vehicles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  plate_number TEXT NOT NULL UNIQUE,
  brand_model TEXT NOT NULL,
  vehicle_type public.vehicle_type NOT NULL DEFAULT 'motor',
  color TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  CONSTRAINT vehicles_plate_not_blank CHECK (length(btrim(plate_number)) >= 3)
);

CREATE INDEX IF NOT EXISTS idx_vehicles_owner_id ON public.vehicles(owner_id);
CREATE INDEX IF NOT EXISTS idx_vehicles_plate_upper ON public.vehicles(upper(replace(plate_number, ' ', '')));

DROP TRIGGER IF EXISTS trg_vehicles_updated_at ON public.vehicles;
CREATE TRIGGER trg_vehicles_updated_at
  BEFORE UPDATE ON public.vehicles
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- 7. Violation Reports
CREATE TABLE IF NOT EXISTS public.violation_reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  report_code TEXT NOT NULL UNIQUE DEFAULT ('RPT-' || lpad(nextval('public.violation_report_code_seq')::TEXT, 4, '0')),
  reporter_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  reported_plate TEXT NOT NULL,
  vehicle_id UUID REFERENCES public.vehicles(id) ON DELETE SET NULL,
  offender_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  violation_type TEXT NOT NULL,
  category TEXT NOT NULL,
  location TEXT NOT NULL,
  zone TEXT NOT NULL,
  evidence_photos TEXT[] NOT NULL DEFAULT '{}',
  status public.report_status NOT NULL DEFAULT 'pending',
  potential_points INTEGER NOT NULL DEFAULT 2 CHECK (potential_points >= 0 AND potential_points <= 20),
  points_applied INTEGER NOT NULL DEFAULT 0 CHECK (points_applied >= 0 AND points_applied <= 20),
  priority BOOLEAN NOT NULL DEFAULT FALSE,
  semester TEXT NOT NULL DEFAULT '2026-ganjil',
  handled_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  handled_at TIMESTAMPTZ,
  rejection_reason TEXT,
  rejection_explanation TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE INDEX IF NOT EXISTS idx_violation_reports_status_created ON public.violation_reports(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_violation_reports_reporter ON public.violation_reports(reporter_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_violation_reports_offender_semester ON public.violation_reports(offender_id, semester) WHERE offender_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_violation_reports_plate ON public.violation_reports(upper(replace(reported_plate, ' ', '')));

DROP TRIGGER IF EXISTS trg_violation_reports_updated_at ON public.violation_reports;
CREATE TRIGGER trg_violation_reports_updated_at
  BEFORE UPDATE ON public.violation_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- Auto-link vehicle_id and offender_id from plate_number on insert when not explicitly provided
CREATE OR REPLACE FUNCTION public.link_vehicle_on_report()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_vehicle RECORD;
BEGIN
  IF NEW.vehicle_id IS NULL THEN
    SELECT id, owner_id
    INTO v_vehicle
    FROM public.vehicles
    WHERE upper(replace(plate_number, ' ', '')) = upper(replace(NEW.reported_plate, ' ', ''))
    LIMIT 1;

    IF FOUND THEN
      NEW.vehicle_id := v_vehicle.id;
      IF NEW.offender_id IS NULL THEN
        NEW.offender_id := v_vehicle.owner_id;
      END IF;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_violation_reports_link_vehicle ON public.violation_reports;
CREATE TRIGGER trg_violation_reports_link_vehicle
  BEFORE INSERT ON public.violation_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.link_vehicle_on_report();

-- 8. Student Follow-ups (Admin Violation Management)
CREATE TABLE IF NOT EXISTS public.student_follow_ups (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  semester TEXT NOT NULL,
  follow_up_required BOOLEAN NOT NULL DEFAULT FALSE,
  follow_up_status public.follow_up_status NOT NULL DEFAULT 'Dalam pemantauan',
  action_description TEXT,
  updated_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  CONSTRAINT uq_student_follow_ups_student_semester UNIQUE (student_id, semester)
);

CREATE INDEX IF NOT EXISTS idx_student_follow_ups_semester ON public.student_follow_ups(semester, follow_up_status);

DROP TRIGGER IF EXISTS trg_student_follow_ups_updated_at ON public.student_follow_ups;
CREATE TRIGGER trg_student_follow_ups_updated_at
  BEFORE UPDATE ON public.student_follow_ups
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- 9. Key Reports (Lost & Found Keys)
CREATE TABLE IF NOT EXISTS public.key_reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key_code TEXT NOT NULL UNIQUE,
  status public.key_status NOT NULL DEFAULT 'lost',
  key_name TEXT NOT NULL,
  description TEXT NOT NULL,
  location TEXT NOT NULL,
  storage_post TEXT,
  reported_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  owner_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  owner_name TEXT,
  owner_nim TEXT,
  vehicle_name TEXT,
  plate_number TEXT,
  photo_url TEXT,
  recipient_name TEXT,
  return_location TEXT,
  returned_at TIMESTAMPTZ,
  handled_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  identity_verified BOOLEAN NOT NULL DEFAULT FALSE,
  receipt_saved BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE INDEX IF NOT EXISTS idx_key_reports_status_created ON public.key_reports(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_key_reports_reported_by ON public.key_reports(reported_by);
CREATE INDEX IF NOT EXISTS idx_key_reports_owner_id ON public.key_reports(owner_id) WHERE owner_id IS NOT NULL;

DROP TRIGGER IF EXISTS trg_key_reports_updated_at ON public.key_reports;
CREATE TRIGGER trg_key_reports_updated_at
  BEFORE UPDATE ON public.key_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

CREATE OR REPLACE FUNCTION public.assign_key_code()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  IF NEW.key_code IS NULL OR btrim(NEW.key_code) = '' THEN
    IF NEW.status = 'lost' THEN
      NEW.key_code := 'LST-' || lpad(nextval('public.lost_key_code_seq')::TEXT, 3, '0');
    ELSE
      NEW.key_code := 'FND-' || lpad(nextval('public.found_key_code_seq')::TEXT, 3, '0');
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_key_reports_assign_code ON public.key_reports;
CREATE TRIGGER trg_key_reports_assign_code
  BEFORE INSERT ON public.key_reports
  FOR EACH ROW
  EXECUTE FUNCTION public.assign_key_code();

-- 10. Key Handling History Logs
CREATE TABLE IF NOT EXISTS public.key_handling_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key_report_id UUID NOT NULL REFERENCES public.key_reports(id) ON DELETE CASCADE,
  action TEXT NOT NULL,
  actor_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  actor_name TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now())
);

CREATE INDEX IF NOT EXISTS idx_key_handling_logs_report ON public.key_handling_logs(key_report_id, created_at ASC);
