-- Tel-U Parkir: Initial Seed Data (Parking Zones)
-- Safe to run multiple times (uses ON CONFLICT DO NOTHING).

INSERT INTO public.parking_zones (code, name, post_name)
VALUES
  ('GKU', 'Parkiran GKU', 'Pos Satpam Gerbang 1'),
  ('FIT', 'Zona Parkir FIT', 'Pos Satpam FIT'),
  ('TULT', 'Area Gedung TULT', 'Pos Satpam TULT'),
  ('OPLIB', 'Parkiran Open Library', 'Pos Satpam Open Library'),
  ('FEB', 'Parkiran Fakultas Ekonomi & Bisnis (FEB)', 'Pos Satpam FEB'),
  ('UTAMA', 'Pos Satpam Utama', 'Pos Satpam Utama')
ON CONFLICT (code) DO NOTHING;
