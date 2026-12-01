-- Tel-U Parkir: Supabase Storage Buckets & Policies

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('violation-evidence', 'violation-evidence', FALSE, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('lost-keys', 'lost-keys', FALSE, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp']),
  ('avatars', 'avatars', TRUE, 2097152, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO NOTHING;

-- Authenticated users can read violation evidence and lost-key photos
DROP POLICY IF EXISTS "storage_authenticated_read_evidence_and_keys" ON storage.objects;
CREATE POLICY "storage_authenticated_read_evidence_and_keys"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (bucket_id IN ('violation-evidence', 'lost-keys', 'avatars'));

-- Public read for avatars
DROP POLICY IF EXISTS "storage_public_read_avatars" ON storage.objects;
CREATE POLICY "storage_public_read_avatars"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'avatars');

-- Users can upload files into their own <user_id>/... prefix
DROP POLICY IF EXISTS "storage_authenticated_insert_own_folder" ON storage.objects;
CREATE POLICY "storage_authenticated_insert_own_folder"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id IN ('violation-evidence', 'lost-keys', 'avatars')
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

-- Owners or staff can delete files in their folder (staff can clean up evidence/keys)
DROP POLICY IF EXISTS "storage_delete_own_or_admin" ON storage.objects;
CREATE POLICY "storage_delete_own_or_admin"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (
    bucket_id IN ('violation-evidence', 'lost-keys', 'avatars')
    AND (
      (storage.foldername(name))[1] = auth.uid()::TEXT
      OR public.current_user_role() = 'admin'
    )
  );
