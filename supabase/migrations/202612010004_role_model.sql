-- Tel-U Parkir: Role model migration 1/2
-- Adds the generic 'user' role and the user_type discriminator.
-- Run after 202612010003_storage_buckets.sql.

ALTER TYPE public.user_role ADD VALUE IF NOT EXISTS 'user';

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_type') THEN
    CREATE TYPE public.user_type AS ENUM ('mahasiswa', 'dosen', 'staf', 'satpam');
  END IF;
END $$;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS user_type public.user_type NOT NULL DEFAULT 'mahasiswa';