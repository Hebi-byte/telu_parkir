# Backend Execution Plan — Tel-U Parkir

Dokumen ini adalah panduan teknis operasional dan arsitektur backend untuk proyek **Tel-U Parkir**. Dokumen ini dirancang agar anggota tim (*co-worker*) dapat langsung memahami, melanjutkan, dan mengeksekusi pengembangan backend secara mandiri dan terstandarisasi.

---

## 1. Tech Stack & Arsitektur
- **Database & BaaS**: Supabase (PostgreSQL 15+)
- **Bahasa & Pemrograman**: PL/pgSQL (Triggers, Functions, RPCs), SQL Migrations
- **Keamanan**: 
  - Row Level Security (RLS) diaktifkan pada seluruh tabel.
  - Role-Based Access Control (RBAC) dengan 3 peran: `mahasiswa`, `satpam`, `admin`.
  - Trigger pengaman kolom sensitif (`guard_profile_sensitive_columns`).
- **Storage**: Supabase Storage Buckets (`violation-evidence`, `lost-keys`, `avatars`).

---

## 2. Struktur Skema Database & Relasi

```text
auth.users (Supabase Auth)
 └── public.profiles (1-to-1)
      ├── vehicles (1-to-many: owner_id -> profiles.id)
      ├── violation_reports (1-to-many: reporter_id, offender_id, handled_by)
      ├── student_follow_ups (1-to-many: student_id, updated_by)
      ├── key_reports (1-to-many: reported_by, owner_id, handled_by)
      └── key_handling_logs (1-to-many: key_report_id, actor_id)

public.parking_zones (Master data pos & zona parkir)
```

---

## 3. Daftar Fungsi RPC Atomik (Backend API Layer)

Seluruh logika bisnis kritikal dijalankan melalui fungsi RPC PostgreSQL berbasis `SECURITY DEFINER` untuk menjamin konsistensi transaksi dan keamanan:

1. **`public.verify_violation_report(p_report_id UUID, p_points_applied INTEGER)`**
   - **Fungsi**: Memverifikasi laporan pelanggaran parkir oleh Satpam/Admin dan menerapkan poin penalti secara atomik.
   - **Validasi**: Hanya `satpam` / `admin`, status laporan harus `pending`, menggunakan `FOR UPDATE` lock untuk mencegah *race condition*.

2. **`public.reject_violation_report(p_report_id UUID, p_reason TEXT, p_explanation TEXT)`**
   - **Fungsi**: Menolak laporan pelanggaran parkir dengan alasan wajib.
   - **Validasi**: Hanya `satpam` / `admin`, `p_reason` tidak boleh kosong.

3. **`public.return_key_report(p_key_report_id UUID, p_recipient_name TEXT, p_return_location TEXT, p_identity_verified BOOLEAN, p_receipt_saved BOOLEAN)`**
   - **Fungsi**: Proses serah terima kunci hilang/ditemukan kepada pemilik sah.
   - **Efek Samping**: Mengubah status menjadi `returned` dan otomatis mencatat riwayat ke `key_handling_logs`.

4. **`public.get_semester_leaderboard(p_semester TEXT, p_limit INTEGER)`**
   - **Fungsi**: Menghasilkan rekapitulasi poin pelanggaran mahasiswa per semester (untuk dashboard/sanksi) tanpa mengekspos PII sensitif.

5. **`public.resolve_staff_login_email(p_staff_id TEXT)`**
   - **Fungsi**: Menerjemahkan ID staff (contoh: `SEC-2026-084` atau `ADM-2026-001`) menjadi email autentikasi Supabase untuk mempermudah login petugas.

---

## 4. Task Breakdown & Roadmap Pengerjaan Tim Backend

| No | Modul / Fitur | File Migrasi Terkait | Status | Target Pengerjaan |
|---|---|---|---|---|
| 1 | **Initial Schema & Enums** | `202612010001_initial_schema.sql` | Selesai | Fondasi Tabel & Trigger Profil |
| 2 | **RLS Policies & RPCs** | `202612010002_rls_and_rpcs.sql` | Selesai | Keamanan RLS & Fungsi Atomik |
| 3 | **Storage Buckets & Security** | `202612010003_storage_buckets.sql` | Selesai | Bucket Upload Bukti & Kunci |
| 4 | **Seed Data (Zones)** | `seed.sql` | Selesai | Data Awal Pos & Zona Parkir |
| 5 | **Unit Testing RLS & RPC** | `supabase/tests/` | *Backlog* | Pengujian otomatis skenario role |
| 6 | **Webhook & Notifikasi** | *Future enhancement* | *Backlog* | Integrasi WhatsApp/Email notif |

---

## 5. Panduan Quick Start untuk Kontributor Backend

1. **Clone & Setup Branch**:
   ```bash
   git checkout Back-end
   git pull origin Back-end
   ```
2. **Koneksi Supabase**:
   Pastikan file `.env` di root folder terisi dengan `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, dan `DATABASE_URL`.
3. **Menjalankan Migrasi**:
   Jalankan file SQL di folder `supabase/migrations/` secara berurutan di Supabase SQL Editor atau via script migrasi Python.
4. **Membuat Akun Satpam / Admin**:
   Gunakan query SQL pada `docs/supabase-setup.md` untuk mempromosikan user auth menjadi `satpam` atau `admin` dengan mengisi `staff_id` dan `assigned_post`.
