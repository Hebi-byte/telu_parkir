# Tel-U Parkir — Backend & Database

Repositori ini adalah pusat **Backend & Database** untuk sistem manajemen parkir **Telkom University (Tel-U Parkir)**. Backend ini dibangun di atas **Supabase (PostgreSQL)** dengan pendekatan *Security-First*, menggunakan Row Level Security (RLS) ketat, fungsi RPC atomik, serta otomatisasi trigger untuk menjaga integritas data lintas peran (`mahasiswa`, `satpam`, `admin`).

---

## 🛠 Tech Stack
- **Database**: PostgreSQL 15+ (via Supabase)
- **Keamanan**: Row Level Security (RLS), Role-Based Access Control (RBAC), Trigger Proteksi Kolom Sensitif
- **Logika Bisnis**: PL/pgSQL Atomic RPCs
- **Penyimpanan**: Supabase Storage Buckets (`violation-evidence`, `lost-keys`, `avatars`)

---

## 📂 Struktur Direktori Backend
```text
supabase/
├── config.toml                 # Konfigurasi project Supabase local
├── seed.sql                    # Data awal (seed) zona & pos parkir
└── migrations/
    ├── 202612010001_initial_schema.sql  # Enums, Sequences, Triggers, & 7 Tabel Utama
    ├── 202612010002_rls_and_rpcs.sql    # RLS Policies & Atomic RPCs
    └── 202612010003_storage_buckets.sql # Storage Policies & Bucket Creation
docs/
└── supabase-setup.md           # Panduan lengkap setup & manajemen akun petugas
plan.md                         # Dokumen perencanaan eksekusi backend untuk tim
```

---

## 🚀 Quick Start & Setup Database

1. **Buat Project Supabase**:
   Buka [Supabase Dashboard](https://supabase.com/dashboard) dan buat project baru.
2. **Konfigurasi `.env`**:
   Salin file `.env.example` menjadi `.env` di root folder dan isi kredensial dari *Project Settings -> API*:
   ```env
   SUPABASE_URL=https://<your-project-ref>.supabase.co
   SUPABASE_ANON_KEY=<your-anon-key>
   SUPABASE_SERVICE_ROLE_KEY=<your-service-role-key>
   DATABASE_URL=postgresql://postgres:<password>@db.<project-ref>.supabase.co:5432/postgres
   ```
3. **Jalankan Migrasi SQL**:
   Buka **SQL Editor** di Supabase Dashboard, lalu jalankan file migrasi secara berurutan:
   - `supabase/migrations/202612010001_initial_schema.sql`
   - `supabase/migrations/202612010002_rls_and_rpcs.sql`
   - `supabase/migrations/202612010003_storage_buckets.sql`
   - `supabase/seed.sql`

---

## 🔐 Manajemen Akun Satpam & Admin
Pendaftaran publik melalui Auth otomatis memberikan role `mahasiswa`. Untuk membuat akun **Satpam** atau **Admin**, ikuti panduan di [`docs/supabase-setup.md`](docs/supabase-setup.md) atau jalankan query pemutakhiran role di SQL Editor.

---

## 📋 Perencanaan & Koordinasi Tim
Untuk panduan detail mengenai roadmap, task breakdown, dan spesifikasi RPC, silakan merujuk ke dokumen [`plan.md`](plan.md).
