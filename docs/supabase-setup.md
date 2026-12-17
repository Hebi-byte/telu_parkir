# Panduan Setup Backend Supabase — Tel-U Parkir

Backend Tel-U Parkir menggunakan **Supabase** (PostgreSQL + Auth + Storage + Row Level Security + RPC) untuk melayani dua client:
- **Mobile (`Front-end-Mobile`)**: Flutter (Mahasiswa)
- **Web (`Front-end-Web`)**: React + Vite (Admin & Satpam)

## 1. Buat Project di Supabase
1. Buka [Supabase Dashboard](https://supabase.com/dashboard) dan buat project baru (misal: `telu-parkir`).
2. Salin `.env.example` menjadi `.env`, lalu isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari **Project Settings → API** (jangan pernah commit `.env`).

## 2. Jalankan Migrasi SQL (Urut)
Buka **SQL Editor** di Supabase Dashboard, lalu jalankan file berikut secara berurutan:
1. `supabase/migrations/202612010001_initial_schema.sql` — enum, tabel, index, sequence kode laporan/kunci, dan trigger `auth.users -> public.profiles`.
2. `supabase/migrations/202612010002_rls_and_rpcs.sql` — kebijakan Row Level Security (RLS) per role (`mahasiswa`, `satpam`, `admin`) dan fungsi RPC atomik.
3. `supabase/migrations/202612010003_storage_buckets.sql` — bucket `violation-evidence`, `lost-keys`, `avatars` beserta kebijakan upload/baca.
4. `supabase/seed.sql` — data awal `parking_zones`.

> Jika menggunakan Supabase CLI, cukup jalankan `supabase link --project-ref <PROJECT_REF>` lalu `supabase db push`.

## 3. Membuat Akun Satpam & Admin
Signup publik melalui Auth otomatis membuat profil dengan role `mahasiswa` (demi mencegah eskalasi hak akses).
Untuk membuat akun `satpam` atau `admin`:
1. Buat user di **Authentication → Users → Add user** (email + password).
2. Jalankan query berikut di SQL Editor untuk mengatur role dan `staff_id`:

```sql
UPDATE public.profiles
SET
  role = 'satpam',
  full_name = 'Budi Santoso',
  staff_id = 'SEC-2026-084',
  assigned_post = 'Pos Satpam Gerbang 1'
WHERE email = '<EMAIL_SATPAM>';
```

Untuk Admin, ubah `role = 'admin'` dan `staff_id = 'ADM-2026-001'`.

## 4. Ringkasan Tabel & RPC Utama

### Tabel
- `profiles`: data akun `mahasiswa` (`nim`, `study_program`), `satpam`/`admin` (`staff_id`, `assigned_post`).
- `parking_zones`: daftar zona & pos parkir kampus.
- `vehicles`: kendaraan terdaftar milik mahasiswa (`plate_number` otomatis ditautkan saat ada laporan masuk).
- `violation_reports`: laporan pelanggaran parkir (`status`: `pending` | `valid` | `rejected`).
- `student_follow_ups`: status pembinaan/peringatan mahasiswa per semester oleh Admin.
- `key_reports` & `key_handling_logs`: laporan kunci hilang/ditemukan/dikembalikan beserta riwayat penanganannya.

### RPC (`supabase.rpc(...)`)
- `resolve_staff_login_email(p_staff_id)` — mengubah `SEC-2026-084` / `ADM-2026-001` menjadi `email` sebelum `signInWithPassword`.
- `verify_violation_report(p_report_id, p_points_applied)` — verifikasi laporan oleh Satpam/Admin secara atomik.
- `reject_violation_report(p_report_id, p_reason, p_explanation)` — penolakan laporan dengan alasan wajib.
- `return_key_report(p_key_report_id, p_recipient_name, p_return_location, p_identity_verified, p_receipt_saved)` — serah terima kunci + catat log otomatis.
- `get_semester_leaderboard(p_semester, p_limit)` — rekap poin pelanggaran mahasiswa per semester tanpa mengekspos PII.
