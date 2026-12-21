# Tel-U Parkir — Backend & Database

Repositori ini adalah pusat **Backend & Database** untuk sistem manajemen parkir **Telkom University (Tel-U Parkir)**. Backend API dibangun dengan **NestJS (TypeScript)** di atas **Supabase (PostgreSQL)** dengan pendekatan *Security-First*, menggunakan Row Level Security (RLS) ketat, fungsi RPC atomik, serta otomatisasi trigger untuk menjaga integritas data lintas peran (`user` / `admin` dengan `user_type` `mahasiswa`, `dosen`, `staf`, `satpam`).

---

##  Tech Stack
- **Backend API**: NestJS 12 (TypeScript, Express adapter), global prefix `/api`
- **Database**: PostgreSQL 15+ (via Supabase)
- **Keamanan**: Row Level Security (RLS), Role-Based Access Control (RBAC), Trigger Proteksi Kolom Sensitif
- **Logika Bisnis**: PL/pgSQL Atomic RPCs + service NestJS
- **Penyimpanan**: Supabase Storage Buckets (`violation-evidence`, `lost-keys`, `avatars`)

---

##  Struktur Direktori Backend
```text
src/
├── main.ts                      # Bootstrap NestJS, prefix /api, ValidationPipe, CORS
├── app.module.ts                # Root module: ConfigModule, SupabaseModule, HealthModule
├── modules/
│   └── health/                  # GET /api/health
└── supabase/
    ├── supabase.module.ts
    └── supabase.service.ts      # Client anon (user JWT + RLS) & service role
supabase/
├── config.toml                 # Konfigurasi project Supabase local
├── seed.sql                    # Data awal (seed) zona & pos parkir
└── migrations/
    ├── 202612010001_initial_schema.sql  # Enums, Sequences, Triggers, & 7 Tabel Utama
    ├── 202612010002_rls_and_rpcs.sql    # RLS Policies & Atomic RPCs
    ├── 202612010003_storage_buckets.sql # Storage Policies & Bucket Creation
    ├── 202612010004_role_model.sql      # Tambah role `user` dan kolom `user_type`
    └── 202612010005_role_model_policy.sql # Perkuat RLS, RPC, dan guard profil
docs/
└── supabase-setup.md           # Panduan lengkap setup & manajemen akun petugas
plan.md                         # Dokumen perencanaan eksekusi backend untuk tim
package.json                    # Script: build, start, start:dev, start:prod, typecheck
tsconfig.json / nest-cli.json
```

---

##  Quick Start & Setup Database

1. **Buat Project Supabase**:
   Buka [Supabase Dashboard](https://supabase.com/dashboard) dan buat project baru.
2. **Konfigurasi `.env`**:
   Salin file `.env.example` menjadi `.env` di root folder dan isi kredensial dari *Project Settings -> API*:
   ```env
   PORT=5000
   SUPABASE_URL=https://<your-project-ref>.supabase.co
   SUPABASE_ANON_KEY=<your-anon-key>
   SUPABASE_SERVICE_ROLE_KEY=<your-service-role-key>
   ```
3. **Jalankan Migrasi SQL**:
   Buka **SQL Editor** di Supabase Dashboard, lalu jalankan file migrasi secara berurutan:
   - `supabase/migrations/202612010001_initial_schema.sql`
   - `supabase/migrations/202612010002_rls_and_rpcs.sql`
   - `supabase/migrations/202612010003_storage_buckets.sql`
   - `supabase/migrations/202612010004_role_model.sql`
   - `supabase/migrations/202612010005_role_model_policy.sql`
   - `supabase/seed.sql`
4. **Jalankan Backend NestJS**:
   ```bash
   npm install
   npm run start:dev
   ```
   Cek `GET http://localhost:5000/api/health`.

---

##  Cakupan platform

- Web Admin dan Web Satpam adalah portal admin/petugas.
- Mobile hanya untuk mahasiswa. Tidak ada halaman admin atau satpam di mobile untuk saat ini.
- Admin menyetujui poin/tindak lanjut dan mengelola pengaturan di web; Satpam memverifikasi laporan dan serah terima di web.
- Alur approve/reject dan update poin wajib berjalan di backend; mobile hanya membaca hasil mahasiswa.

---

##  Manajemen Akun Satpam & Admin
Pendaftaran publik melalui Auth otomatis membuat akun `user` dengan `user_type = mahasiswa`. Untuk membuat akun **Satpam** atau **Admin**, ikuti panduan di [`docs/supabase-setup.md`](docs/supabase-setup.md) atau jalankan query pemutakhiran role dan `user_type` di SQL Editor. Public signup tidak boleh memberi `user_type` selain `mahasiswa`.

---

##  Perencanaan & Koordinasi Tim
Untuk panduan detail mengenai roadmap, task breakdown, dan spesifikasi RPC, silakan merujuk ke dokumen [`plan.md`](plan.md).

Rencana implementasi backend NestJS — daftar modul, endpoint, migrasi database yang harus dibuat, checklist keamanan, dan urutan pengerjaan — ada di [`nestjs-plan.md`](nestjs-plan.md). Dokumen persyaratan fungsional rinci untuk 10 area lingkup ada di [`backend-requirements.md`](backend-requirements.md).
