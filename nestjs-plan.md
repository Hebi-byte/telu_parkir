# NestJS Backend Implementation Plan — Tel-U Parkir

Dokumen perencanaan implementasi **Backend API NestJS + Database Supabase** untuk proyek Tel-U Parkir. Fokus dokumen ini hanya **backend dan database** (tanpa perubahan kode web/mobile).

- Status dokumen: living document
- Branch kerja: `Back-end`
- Terakhir diperbarui: 2026-12-21
- Basis: NestJS 12 + TypeScript, Supabase (PostgreSQL 15+, Auth, Storage, RLS, RPC PL/pgSQL)

---

## 1. Ringkasan Eksekutif

Backend Tel-U Parkir adalah REST API NestJS di bawah prefix `/api` yang menjadi satu-satunya pintu masuk logika bisnis. Database, autentikasi, dan penyimpanan file tetap di Supabase. NestJS **tidak** menggantikan RLS/RPC database; NestJS memanggil Supabase dengan JWT milik user sehingga RLS dan pengecekan role di database tetap berlaku.

Prinsip utama:

1. **Security-first**: setiap endpoint wajib punya guard autentikasi dan otorisasi; RLS tetap menjadi lapisan pertahanan kedua.
2. **Dual Supabase client**: client anon + JWT user untuk operasi user-scoped; client service-role hanya untuk operasi admin/sistem yang tidak mungkin dilakukan dengan RLS.
3. **Transisi status lewat RPC atomik**: verifikasi laporan, penolakan laporan, dan serah terima kunci tidak boleh berupa UPDATE langsung dari aplikasi.
4. **Validasi di batas sistem**: DTO `class-validator` di NestJS + constraint/trigger/RPC di PostgreSQL.
5. **Tidak ada fitur setengah jadi**: setiap modul yang ditandai selesai harus punya guard, validasi, error mapping, dan test.

---

## 2. Baseline yang Sudah Ada

### 2.1 Database (Sudah)

- Migrasi `202612010001_initial_schema.sql` — enum, sequence, 7 tabel utama, trigger `handle_new_user`, auto-link kendaraan, kode kunci.
- Migrasi `202612010002_rls_and_rpcs.sql` — RLS semua tabel, RPC awal.
- Migrasi `202612010003_storage_buckets.sql` — bucket `violation-evidence`, `lost-keys`, `avatars` + policy storage.
- Migrasi `202612010004_role_model.sql` — role `user` + enum `user_type` (`mahasiswa`, `dosen`, `staf`, `satpam`).
- Migrasi `202612010005_role_model_policy.sql` — `is_staff()`, hardening RLS, guard profil, RPC `verify_violation_report`, `reject_violation_report`, `return_key_report`, `get_semester_leaderboard`, `resolve_staff_login_email`.
- Seed 6 zona parkir di `supabase/seed.sql`.

### 2.2 NestJS (Sudah)

- `package.json` — NestJS 12.7.2, `@nestjs/config`, `@supabase/supabase-js` 2.120.1, `class-validator`, `class-transformer`.
- `tsconfig.json`, `tsconfig.build.json`, `nest-cli.json`.
- `src/main.ts` — prefix global `/api`, `ValidationPipe` (`whitelist`, `forbidNonWhitelisted`, `transform`), CORS.
- `src/app.module.ts` — `ConfigModule.forRoot({ isGlobal: true })`, `SupabaseModule`, `HealthModule`.
- `src/supabase/supabase.module.ts`, `supabase.service.ts` — client `anon` dan `admin` (service role), lazy, error jelas bila env belum diisi.
- `src/modules/health/health.controller.ts` — `GET /api/health`.
- Terverifikasi: `npm run build` lolos, `npm run typecheck` lolos, `GET /api/health` → `200`.

### 2.3 Belum Ada

- Auth guard, roles guard, decorator, dan seluruh module domain.
- Modul auth, profil, admin user, zona, kendaraan, laporan pelanggaran, sanggah, follow-up, leaderboard, kunci, dashboard, storage, audit.
- Migrasi perbaikan keamanan dan migrasi fitur baru (sanggah, ledger poin, notifikasi).
- Test suite NestJS dan test RLS SQL.

### 2.4 Cakupan platform (keputusan 2026-12-21)

- Web Admin: hanya admin. Berisi dashboard, verifikasi laporan, manajemen pelanggaran/follow-up, kehilangan kunci, profil/pengaturan.
- Web Satpam: hanya satpam/staff. Berisi dashboard, antrean verifikasi, serah terima kunci, profil, dan riwayat.
- Mobile: hanya mahasiswa. Tidak ada halaman admin atau satpam di mobile untuk saat ini.
- Login mobile hanya mahasiswa. Jangan menampilkan Admin/Satpam sebagai pilihan login yang berfungsi.
- Admin menyetujui poin/tindak lanjut di web; Satpam memverifikasi laporan/serah terima di web. Mobile hanya membaca hasil mahasiswa.
- Alur approve/reject laporan dan update poin wajib berjalan di backend. Mobile tidak boleh memutuskan poin atau menyimpan status “sudah disetujui” tanpa panggilan server.
- Jika nanti admin/satpam butuh mobile, buat aplikasi/role terpisah; jangan tambahkan halaman admin ke aplikasi mahasiswa.

---

## 3. Arsitektur Target

```text
Web Admin / Web Satpam / Mobile (Mahasiswa)
            │  HTTPS + Authorization: Bearer <supabase_access_token>
            ▼
┌───────────────────────────────────────────────┐
│                NestJS API (/api)              │
│  SupabaseAuthGuard → RolesGuard → Controller   │
│  ValidationPipe (DTO) → Service                │
│  ExceptionFilter → response envelope           │
└───────────────┬───────────────────────────────┘
                │
      ┌─────────┴──────────┐
      ▼                    ▼
Anon client + JWT     Service-role client
(RLS & auth.uid()     (Admin API, operasi
 berlaku)              sistem terbatas)
      │                    │
      └─────────┬──────────┘
                ▼
        Supabase: Auth · PostgreSQL (RLS, RPC, Trigger) · Storage
```

Aturan pemakaian client:

| Client | Key | Kapan dipakai | Contoh |
|---|---|---|---|
| Anon + JWT user | `SUPABASE_ANON_KEY` + `Authorization: Bearer <token user>` | Semua operasi atas nama user | CRUD kendaraan, buat laporan, panggil RPC, baca profil sendiri |
| Service role | `SUPABASE_SERVICE_ROLE_KEY` | Hanya operasi admin/sistem yang disengaja | Admin API buat user, reset password, query agregat dashboard, signed URL setelah otorisasi manual, job cron |
| Anon tanpa JWT | `SUPABASE_ANON_KEY` | Hanya endpoint publik | register/login/forgot-password |

**Larangan keras:** service role tidak boleh dipakai untuk query yang bisa dilakukan dengan JWT user; key service role tidak boleh pernah dikirim ke client/log; RPC yang mengandalkan `auth.uid()` wajib dipanggil dengan JWT user.

---

## 4. Struktur Folder Target

```text
src/
├── main.ts
├── app.module.ts
├── common/
│   ├── decorators/          # @Public, @StaffOnly, @AdminOnly, @CurrentUser
│   ├── guards/              # SupabaseAuthGuard, RolesGuard
│   ├── filters/             # SupabaseExceptionFilter / HttpExceptionFilter
│   ├── interceptors/        # logging, response envelope (opsional)
│   ├── pipes/               # validasi tambahan bila perlu
│   └── dto/                 # PaginationQueryDto, dsb.
├── config/
│   └── env.validation.ts    # validasi env saat startup
├── supabase/
│   ├── supabase.module.ts
│   └── supabase.service.ts  # anon, admin, forUser(token)
├── modules/
│   ├── health/
│   ├── auth/
│   ├── profiles/
│   ├── admin-users/
│   ├── zones/
│   ├── vehicles/
│   ├── violation-reports/
│   ├── appeals/
│   ├── follow-ups/
│   ├── leaderboard/
│   ├── key-reports/
│   ├── dashboard/
│   ├── storage/
│   ├── audit/
│   └── notifications/       # backlog
└── main.ts
```

Setiap module berisi: `*.module.ts`, `*.controller.ts`, `*.service.ts`, `dto/`, dan test (`*.spec.ts` / e2e).

---

## 5. Konvensi API

### 5.1 Format request/response

- Base path: `/api`
- Auth: header `Authorization: Bearer <access_token>`
- Content-Type: `application/json` (upload file lewat storage signed URL, bukan multipart ke API)
- Sukses:

```json
{
  "success": true,
  "data": {},
  "meta": { "page": 1, "limit": 20, "total": 100 }
}
```

- Error:

```json
{
  "success": false,
  "error": {
    "code": "VIOLATION_ALREADY_PROCESSED",
    "message": "Laporan RPT-8825 sudah diproses (status: valid)."
  }
}
```

### 5.2 Status HTTP & mapping error

| Kondisi | HTTP | Catatan |
|---|---|---|
| Validasi DTO gagal | 400 | `class-validator` |
| Token tidak ada / invalid / expired | 401 | `SupabaseAuthGuard` |
| Role tidak cukup | 403 | `RolesGuard`; RPC juga menolak dengan pesan `Unauthorized` |
| Resource tidak ditemukan / tidak terlihat karena RLS | 404 | Jangan bocorkan keberadaan resource |
| Duplikat (plat, kode zona, follow-up) | 409 | Constraint unique |
| Transisi status ilegal (verify laporan yang sudah diproses, return kunci yang sudah returned) | 409 | Dari pesan RPC |
| Aturan domain dilanggar (poin > potential, alasan kosong) | 422 atau 400 | Konsisten per modul |
| Rate limit | 429 | `@nestjs/throttler` |
| Error tak terduga | 500 | Log internal, pesan generik |

Pesan `RAISE EXCEPTION` dari PL/pgSQL masuk sebagai error PostgREST (`code = P0001`). Buat satu helper pemetaan pesan → HTTP code di `common/supabase-error.ts` agar konsisten, contoh: `already been processed` → 409, `Unauthorized` → 403, `not found` → 404, `must be between`/`required` → 422.

### 5.3 Aturan umum

- Pagination: `page` (default 1, min 1), `limit` (default 20, max 100); response `meta.total` bila memungkinkan.
- Sorting: hanya kolom yang di-whitelist (`created_at`, `updated_at`, `total_points`, `full_name`).
- Tanggal: ISO-8601 UTC.
- Semester: format `YYYY-ganjil` / `YYYY-genap`; default dari setting `current_semester` (sementara `2026-ganjil`).
- Plat kendaraan: normalisasi `trim().toUpperCase()`, bandingkan tanpa spasi (`upper(replace(plate,' ',''))`).
- Pencarian `q`: batasi panjang (mis. 100), jangan pernah interpolasi ke string filter PostgREST mentah; pakai `.ilike()` dengan nilai yang di-escape.
- ID: UUID; validasi dengan `ParseUUIDPipe` di parameter path.
- Idempotensi: transisi status hanya lewat RPC `FOR UPDATE`; retry setelah sukses akan mendapat 409, bukan double points/log.
- Logging: jangan log token, password, service key, atau isi file; sertakan request id.
- CORS: ganti `origin: true` menjadi allowlist dari env `CORS_ORIGINS` sebelum produksi (web admin/satpam + dev mobile).

---

## 6. Autentikasi & Otorisasi

### 6.1 Model role

| Istilah | Definisi di database | Akses |
|---|---|---|
| Publik | tanpa token | health, register, login, staff-login, refresh, forgot/reset password |
| `Auth` | user login (`role = 'user'` atau `admin`) | data milik sendiri sesuai RLS |
| `Staff` | `role = 'admin'` ATAU `user_type = 'satpam'` (sama dengan `public.is_staff()`) | operasi operasional: verifikasi/tolak laporan, return kunci, baca semua laporan/kendaraan/profil |
| `Admin` | `role = 'admin'` | semua akses Staff + kelola zona, follow-up, akun petugas, audit log, pengaturan |

Catatan: `user_type` (`mahasiswa`, `dosen`, `staf`, `satpam`) adalah diskriminator, bukan role. Jangan pernah memakai `role IN ('satpam','admin')` di kode baru — itu sisa model lama. Untuk cakupan sekarang, Admin/Satpam diakses melalui web; mobile hanya untuk `user` mahasiswa.

### 6.2 Guard & decorator

- `SupabaseAuthGuard`:
  1. Ambil Bearer token.
  2. Verifikasi ke Supabase Auth (`auth.getUser(token)`), tolak 401 bila gagal.
  3. Ambil profil dari `profiles` (role, user_type, staff_id) memakai client anon + JWT atau service role minimal-read; **jangan percaya `user_metadata` untuk role**.
  4. Tempel `request.user = { authUser, profile, token }`.
  5. Tolak 401/403 bila profil belum ada (mis. trigger signup gagal).
- `RolesGuard` membaca metadata `@StaffOnly()` / `@AdminOnly()` / `@UserTypes(...)`.
- `@Public()` menandai endpoint tanpa auth.
- `@CurrentUser()` mengambil `request.user`.
- Per-request client: `SupabaseService.forUser(token)` membuat client anon dengan header `Authorization: Bearer <token>` sehingga `auth.uid()` dan RLS bekerja. Jangan memakai satu client global yang di-set session-nya (rawan bocor antar request).

### 6.3 Alur auth

| Method | Endpoint | Akses | Body | Catatan |
|---|---|---|---|---|
| POST | `/api/auth/register` | Public | `email`, `password`, `full_name`, `nim?`, `study_program?`, `phone?` | Panggil `auth.signUp` dengan metadata; trigger `handle_new_user` membuat profil `role=user, user_type=mahasiswa`. Jangan izinkan metadata mengisi role/user_type. |
| POST | `/api/auth/login` | Public | `email`, `password` | `signInWithPassword`, kembalikan session + profil. |
| POST | `/api/auth/staff-login` | Public | `staff_id`, `password` | Resolve `staff_id` → email lewat service role (bukan RPC anon), lalu login. Throttle ketat; pesan gagal generik. |
| POST | `/api/auth/refresh` | Public | `refresh_token` | `auth.refreshSession`. |
| POST | `/api/auth/logout` | Auth | — | Revoke session user (atau client cukup buang token; dokumentasikan). |
| GET | `/api/auth/me` | Auth | — | Kembalikan `{ user, profile }`. |
| POST | `/api/auth/forgot-password` | Public | `email`, `redirect_to?` | `resetPasswordForEmail`; selalu balas sukses generik (anti-enumerasi). |
| POST | `/api/auth/reset-password` | Public | `access_token`, `new_password` | Verifikasi token recovery lalu `updateUser({ password })`. |
| POST | `/api/auth/change-password` | Auth | `current_password`, `new_password` | Re-autentikasi email + current password dulu, baru update. |

Perbaikan database yang menyertai: `resolve_staff_login_email` dicabut dari `anon`/`authenticated` dan hanya untuk `service_role`; rate limit `staff-login` (mis. 5/menit per IP + per staff_id), `login` (10/menit), `forgot-password` (3/menit).

---

## 7. Spesifikasi Modul & Endpoint

Legenda akses: **Public**, **Auth**, **Staff** (admin atau satpam), **Admin**.

### 7.1 Health

| Method | Endpoint | Akses | Keterangan |
|---|---|---|---|
| GET | `/api/health` | Public | Sudah ada. Kembalikan status API. Opsional: cek koneksi Supabase (`/api/health/db`) untuk monitoring. |

### 7.2 Profiles

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/profiles/me` | Auth | — | Profil sendiri. |
| PATCH | `/api/profiles/me` | Auth | `full_name?`, `phone?`, `avatar_url?` | Field identitas (`nim`, `study_program`, `email`) belum boleh diubah user sampai guard DB ditambah (lihat §8). `role`, `user_type`, `staff_id` selalu ditolak. |
| GET | `/api/profiles` | Staff | `q`, `role`, `user_type`, `page`, `limit` | Daftar profil. Satpam melihat profil untuk kebutuhan operasional; pertimbangkan masking `email`/`phone` bila tidak perlu. |
| GET | `/api/profiles/:id` | Staff | — | Detail profil. |
| POST | `/api/profiles/me/avatar` | Auth | `avatar_path` | Bila upload lewat signed URL; validasi path milik sendiri di bucket `avatars`. |

### 7.3 Admin Users (manajemen akun petugas)

Butuh service role (Supabase Admin API). Hanya `Admin`.

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| POST | `/api/admin/users` | Admin | `email`, `password?`, `full_name`, `role`, `user_type`, `staff_id?`, `assigned_post?`, `nim?`, `study_program?` | Buat auth user (`auth.admin.createUser`) lalu update profil (trigger membuat profil awal; update role/user_type/staff_id via service role). Validasi: `role=admin` atau `user_type=satpam` wajib punya `staff_id` unik. |
| PATCH | `/api/admin/users/:id` | Admin | field profil yang boleh diubah | Termasuk promosi/demosi role & `user_type`. Tolak menurunkan admin terakhir / diri sendiri. |
| POST | `/api/admin/users/:id/reset-password` | Admin | `redirect_to?` | Kirim email reset atau generate recovery link. |
| POST | `/api/admin/users/:id/ban` | Admin | `ban: boolean` | Opsional; ban/unban auth user. Catat audit log. |

### 7.4 Zones

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/zones` | Auth | `include_inactive?` (admin) | User biasa hanya melihat `is_active = true` (RLS). |
| GET | `/api/zones/:id` | Auth | — | Zona nonaktif hanya admin. |
| POST | `/api/zones` | Admin | `code`, `name`, `post_name`, `is_active?` | `code` unik; normalisasi uppercase. |
| PATCH | `/api/zones/:id` | Admin | field yang boleh diubah | `code` bentrok → 409. |
| DELETE | `/api/zones/:id` | Admin | — | Soft delete: `is_active = false`. Jangan hard delete karena laporan historis menyimpan nama zona. |

### 7.5 Vehicles

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/vehicles/me` | Auth | — | Kendaraan milik sendiri. |
| POST | `/api/vehicles` | Auth | `plate_number`, `brand_model`, `vehicle_type` (`motor`/`mobil`), `color?` | `owner_id` dari token. Normalisasi plat. Duplikat plat (case/space-insensitive) → 409 setelah unique index diperbaiki. |
| PATCH | `/api/vehicles/:id` | Auth (owner) / Staff | `plate_number?`, `brand_model?`, `vehicle_type?`, `color?` | `is_verified` **tidak boleh** diterima dari owner. Staff boleh update data operasional. |
| DELETE | `/api/vehicles/:id` | Auth (owner) / Staff | — | Hapus kendaraan; laporan lama `vehicle_id` menjadi NULL (ON DELETE SET NULL). |
| GET | `/api/vehicles` | Staff | `q`, `owner_id`, `is_verified`, `page`, `limit` | Pencarian plat/nama/NIM pemilik. |
| GET | `/api/vehicles/:id` | Staff / owner | — | Detail. |
| POST | `/api/vehicles/:id/verify` | Staff | `is_verified: boolean` | Panggil RPC baru `verify_vehicle` (staff-only) atau update setelah guard kolom DB ada. Catat audit. |

### 7.6 Violation Reports

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| POST | `/api/violation-reports` | Auth | `reported_plate`, `violation_type`, `category`, `location`, `zone`, `reporter_note?`, `evidence_photos[]?` | Server mengisi: `reporter_id`, `status='pending'`, `points_applied=0`, `semester` aktif, `potential_points` dari aturan kategori. `offender_id`/`vehicle_id` dihitung database dari plat (trigger). Foto = array path storage di folder user (maks 5). |
| GET | `/api/violation-reports` | Auth | `status`, `semester`, `zone`, `q`, `priority`, `from`, `to`, `page`, `limit`, `sort` | RLS: user melihat laporan sebagai pelapor atau terlapor; Staff melihat semua. |
| GET | `/api/violation-reports/me` | Auth | `scope=reporter\|offender`, filter lain | Riwayat laporan saya (mobile). |
| GET | `/api/violation-reports/:id` | Auth | — | Detail; pastikan 404 untuk laporan di luar scope. Sertakan signed URL foto bukti bila berhak. |
| POST | `/api/violation-reports/:id/verify` | Staff | `points_applied?`, `officer_note?` | Panggil RPC `verify_violation_report` (versi dengan `p_officer_note`). Laporan sudah diproses → 409. Poin di luar 0..potential → 422. |
| POST | `/api/violation-reports/:id/reject` | Staff | `reason`, `explanation?`, `officer_note?` | Panggil RPC `reject_violation_report`. Alasan wajib. |
| POST | `/api/violation-reports/:id/appeals` | Auth (terlapor) | `reason`, `evidence_photos[]?` | Ajukan keberatan; hanya untuk laporan `valid`, dalam batas waktu sanggah, satu pending per laporan. |
| GET | `/api/violation-reports/:id/appeals` | Auth (pemilik laporan/terlapor) / Staff | — | Riwayat sanggah untuk laporan. |

Kebutuhan database: kolom `reporter_note` dan `officer_note` (UI sudah menampilkan keduanya), plus tabel sanggah (lihat §8).

### 7.7 Appeals (Sanggah Pelanggaran)

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/appeals` | Staff | `status`, `semester`, `q`, `page`, `limit` | Antrean sanggah. |
| GET | `/api/appeals/:id` | Auth (pengaju) / Staff | — | Detail sanggah. |
| PATCH | `/api/appeals/:id/review` | Staff | `status` (`accepted`/`rejected`), `review_note` | Lewat RPC `review_violation_appeal`; keputusan diterima harus mendefinisikan efek ke poin (lihat Open Decisions). Catat audit. |

### 7.8 Student Follow-Ups & Manajemen Pelanggaran

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/students/summary` | Staff | `semester`, `q`, `follow_up_status`, `sort`, `page`, `limit` | Rekap per mahasiswa: total poin, jumlah laporan valid, status follow-up, action description. Butuh RPC agregat baru (lihat §8) karena join + pagination lintas tabel. |
| GET | `/api/students/:id/violations` | Staff | `semester` | Daftar laporan valid milik mahasiswa (atau pakai `/api/violation-reports?offender_id=...`). |
| GET | `/api/follow-ups` | Staff | `semester`, `status`, `page`, `limit` | Daftar follow-up. |
| GET | `/api/follow-ups/me` | Auth | — | Follow-up milik sendiri (mahasiswa). |
| PUT | `/api/follow-ups/:studentId/:semester` | Admin | `follow_up_required`, `follow_up_status`, `action_description` | Upsert via RPC `upsert_student_follow_up` (set `updated_by = auth.uid()`). Status enum: `Dalam pemantauan`, `Peringatan dikirim`, `Perlu pembinaan`, `Selesai`. |
| PATCH | `/api/follow-ups/:id` | Admin | sama | Alternatif update per id. |
| POST | `/api/follow-ups/recalculate` | Admin | `semester` | Jalankan RPC pembentukan/refresh follow-up otomatis berdasarkan ambang poin. |

### 7.9 Leaderboard & Poin Saya

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/leaderboard` | Auth | `semester?`, `limit?` (1..100) | Panggil `get_semester_leaderboard`. User biasa: nama/NIM disamarkan; Staff/Admin: lengkap. Perbaiki RPC agar `student_id` tidak bocor ke non-staff. |
| GET | `/api/me/points` | Auth | `semester?` | Ringkasan poin saya: total poin, jumlah pelanggaran valid, peringkat, status follow-up, saldo mutasi. Butuh RPC `get_my_point_summary`. |
| GET | `/api/me/points/mutations` | Auth | `semester?`, `page`, `limit` | Riwayat & mutasi poin (butuh tabel `point_mutations`). |

### 7.10 Key Reports (Kunci Hilang & Temuan)

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| POST | `/api/key-reports` | Auth | `status` (`lost`/`found`), `key_name`, `description`, `location`, `storage_post?`, `owner_name?`, `owner_nim?`, `vehicle_name?`, `plate_number?`, `photo_url?` | `reported_by` dari token; `key_code` digenerate trigger (`LST-`/`FND-`); `owner_id` wajib NULL untuk non-staff. Keputusan: apakah user boleh membuat `found` (lihat Open Decisions). |
| GET | `/api/key-reports` | Auth | `status`, `q`, `location`, `from`, `to`, `page`, `limit` | Staff melihat semua; user hanya miliknya (`reported_by`/`owner_id`) sesuai RLS saat ini. |
| GET | `/api/key-reports/me` | Auth | `status?` | Laporan kunci milik saya. |
| GET | `/api/key-reports/:id` | Auth (scoped) / Staff | — | Detail + signed URL foto. |
| POST | `/api/key-reports/:id/return` | Staff | `recipient_name`, `return_location`, `identity_verified`, `receipt_saved` | Panggil RPC `return_key_report`; kunci sudah returned → 409. Log otomatis. |
| GET | `/api/key-reports/:id/logs` | Staff | — | Riwayat penanganan (`key_handling_logs`). |
| PATCH | `/api/key-reports/:id` | Staff | `storage_post?`, `description?`, `location?`, `photo_url?`, `owner_id?` | Direct UPDATE dicabut dari `authenticated`; perlu RPC `update_key_report` atau service role terbatas. |
| POST | `/api/key-reports/:id/claim` | Auth | `proof_note?`, `proof_photo?` | Klaim kepemilikan; butuh tabel `key_claim_requests` + RPC. Staff menyetujui/menolak klaim. |

### 7.11 Dashboard

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/dashboard/admin` | Admin | `semester?` | Statistik: total laporan per status, antrean pending, total mahasiswa/kendaraan, kunci lost/found/returned, follow-up aktif, tren 7/30 hari, laporan terbaru, pelanggar teratas, aktivitas terbaru. Implementasi: RPC `get_admin_dashboard` atau query service role teragregasi. |
| GET | `/api/dashboard/satpam` | Staff | — | Antrean pending, jumlah ditangani hari ini, tugas kunci, laporan terbaru. |
| GET | `/api/dashboard/me` | Auth | `semester?` | Poin saya, peringkat, laporan aktif, laporan kunci aktif, status follow-up, info pengurangan poin bulanan. |

### 7.12 Storage

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| POST | `/api/storage/signed-upload` | Auth | `bucket`, `file_name`, `content_type`, `size` | Validasi bucket + MIME + ukuran (5 MB evidence/lost-keys, 2 MB avatar); path wajib `{user.id}/{uuid}-{nama-aman}`; kembalikan signed upload URL/token. |
| POST | `/api/storage/signed-download` | Auth | `bucket`, `path` | Otorisasi manual: pemilik folder, Staff, atau pihak terkait laporan (terlapor) → signed URL kedaluwarsa pendek (mis. 60 detik). |
| DELETE | `/api/storage/object` | Auth | `bucket`, `path` | Pemilik folder atau Admin. |

Alternatif yang direkomendasikan untuk MVP: upload langsung dari client ke Supabase Storage memakai JWT user (policy folder sudah ada), backend hanya menerbitkan signed URL baca untuk bucket private. Yang penting: policy baca storage diperbaiki lebih dulu (§8.1).

### 7.13 Audit & Pengaturan (Admin)

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| GET | `/api/admin/activity-logs` | Admin | `actor_id`, `action`, `from`, `to`, `page`, `limit` | Butuh tabel `activity_logs`. |
| GET | `/api/admin/settings` | Admin | — | Butuh tabel `app_settings` (current_semester, point_reduction_amount, point_reduction_interval_days, appeal_window_days, follow_up_thresholds). |
| PATCH | `/api/admin/settings` | Admin | key/value yang diizinkan | Validasi tipe & rentang; catat audit. |

### 7.14 Notifications (Backlog)

| Method | Endpoint | Akses | Request | Catatan |
|---|---|---|---|---|
| POST | `/api/notifications/device-token` | Auth | `token`, `platform` | Simpan device token (FCM). |
| GET | `/api/notifications` | Auth | `unread_only?`, `page`, `limit` | Daftar notifikasi. |
| POST | `/api/notifications/:id/read` | Auth | — | Tandai dibaca. |

Pemicu: laporan diverifikasi/ditolak, sanggah diputus, kunci berhasil dikembalikan/klaim disetujui, peringatan follow-up.

---

## 8. Pekerjaan Database yang Wajib Dibuat / Dipastikan

Migrasi baru diberi nomor lanjut setelah `202612010005`. Semua migrasi harus idempoten dan aman dijalankan ulang.

### 8.1 Migrasi `202612010006_security_hardening.sql` (P0)

| No | Masalah | Perbaikan yang diminta |
|---|---|---|
| 1 | Policy storage membaca `violation-evidence` & `lost-keys` untuk semua user authenticated | Ganti policy SELECT: hanya pemilik folder (`(storage.foldername(name))[1] = auth.uid()::text`) atau `public.is_staff()`. Bucket `avatars` tetap publik. Akses terlapor ke foto bukti lewat signed URL dari backend setelah cek laporan. |
| 2 | `vehicles.is_verified` bisa diubah pemilik kendaraan | Tambah trigger guard (hanya `is_staff()` yang boleh mengubah `is_verified`) dan/atau RPC `verify_vehicle(p_vehicle_id uuid, p_is_verified boolean)` staff-only. |
| 3 | `plate_number` unik case-sensitive; index ekspresi tidak unik | Bersihkan duplikat, lalu `CREATE UNIQUE INDEX vehicles_plate_normalized_uidx ON public.vehicles (upper(replace(plate_number, ' ', '')))`. Normalisasi plat di trigger insert/update. |
| 4 | Insert `violation_reports` menerima `offender_id`, `vehicle_id`, `priority`, `potential_points`, `semester` dari client | Perkuat trigger `link_vehicle_on_report()`: untuk non-staff paksa `status='pending'`, `points_applied=0`, `priority=false`, `semester` default server, dan **abaikan** `offender_id`/`vehicle_id` kiriman client (selalu derive dari plat). `potential_points` dihitung backend dari master kategori; DB memvalidasi rentang. |
| 5 | Profil: `nim`, `study_program`, `email` bisa diubah sendiri oleh non-admin | Perluas `guard_profile_sensitive_columns()` agar `nim`, `study_program`, `email` hanya bisa diubah admin (putuskan apakah user boleh ubah `full_name`, `phone`, `avatar_url`). |
| 6 | `key_reports`: client bisa mengisi `owner_id`/`key_code` | Trigger insert: non-staff wajib `owner_id IS NULL`, `key_code` selalu digenerate, `reported_by = auth.uid()`. Batasi `status='found'` sesuai keputusan produk. |
| 7 | `resolve_staff_login_email` bisa dipanggil `anon` → enumerasi email petugas | `REVOKE EXECUTE ... FROM anon, authenticated; GRANT EXECUTE ... TO service_role;` Backend memanggil lewat service role di endpoint `staff-login` yang di-throttle. |
| 8 | Leaderboard membocorkan `student_id` UUID ke user biasa | Untuk non-staff, kembalikan `student_id NULL` (atau hash) dan pastikan `full_name`/`nim` null-safe. |
| 9 | `verify_violation_report` belum menerima catatan petugas | Tambah parameter `p_officer_note TEXT DEFAULT NULL` (drop signature lama, buat ulang, grant ulang). `reject_violation_report` memakai `p_explanation` sebagai catatan petugas atau tambah parameter yang sama. |
| 10 | `student_follow_ups_select_scoped` dibuat dua kali (0002 & 0005) tanpa `DROP POLICY IF EXISTS` di 0005 | Perbaiki 0005 untuk replays fresh (tambah `DROP POLICY IF EXISTS` sebelum `CREATE`), atau pastikan 0006 men-drop & membuat ulang policy dengan benar. Uji migrasi dari nol di database kosong. |
| 11 | Kolom `reporter_note` dan `officer_note` di `violation_reports` belum ada padahal dipakai UI | `ALTER TABLE ... ADD COLUMN IF NOT EXISTS reporter_note TEXT; ... officer_note TEXT;` dengan batas panjang di DTO (mis. 1000 karakter). |

### 8.2 Migrasi `202612010007_violation_appeals.sql` (P1)

- Tabel `public.violation_appeals`:
  - `id UUID PK`, `violation_report_id UUID NOT NULL REFERENCES violation_reports(id) ON DELETE CASCADE`
  - `appellant_id UUID NOT NULL REFERENCES profiles(id)`
  - `reason TEXT NOT NULL`, `evidence_photos TEXT[] NOT NULL DEFAULT '{}'`
  - `status` enum baru `appeal_status` (`pending`, `accepted`, `rejected`)
  - `reviewed_by UUID REFERENCES profiles(id)`, `reviewed_at TIMESTAMPTZ`, `review_note TEXT`
  - `created_at`, `updated_at`
  - Constraint: maksimal satu appeal `pending` per laporan (partial unique index).
- RLS: SELECT hanya appellant atau `is_staff()`; INSERT hanya appellant dengan `appellant_id = auth.uid()`; UPDATE hanya lewat RPC (revoke update langsung).
- RPC `submit_violation_appeal(p_report_id, p_reason, p_evidence_photos TEXT[] DEFAULT '{}')`:
  - cek pelapor adalah `offender_id` laporan, status laporan `valid`, `handled_at` masih dalam `appeal_window_days` (default perlu keputusan, mis. 3×24 jam), belum ada pending.
- RPC `review_violation_appeal(p_appeal_id, p_status, p_review_note)`:
  - staff-only; `FOR UPDATE`; bila `accepted` terapkan kebijakan poin (usulan: `points_applied = 0` pada laporan atau nilai koreksi; catat di `point_mutations`); tulis `activity_logs`.

### 8.3 Migrasi `202612010008_followups_points.sql` (P1)

- RPC `get_student_violation_summary(p_semester TEXT, p_search TEXT DEFAULT NULL, p_follow_up_status TEXT DEFAULT NULL, p_limit INTEGER DEFAULT 20, p_offset INTEGER DEFAULT 0)`:
  - returns: `student_id, full_name, nim, study_program, total_points, violation_count, follow_up_required, follow_up_status, action_description, plates TEXT[]`.
  - Staff-only (cek `is_staff()`), sumber data profil `user_type='mahasiswa'` + laporan valid + follow-up semester.
- RPC `upsert_student_follow_up(p_student_id, p_semester, p_follow_up_required, p_follow_up_status, p_action_description)`:
  - Admin-only; set `updated_by = auth.uid()`, validasi enum, tulis audit.
- RPC `recalculate_follow_ups(p_semester)`:
  - Admin-only; buat/refresh baris follow-up untuk mahasiswa yang poinnya melewati ambang (ambang perlu keputusan, simpan di `app_settings`).
- Tabel `public.point_mutations` (ledger poin):
  - `id, student_id, semester, amount INTEGER (positif menambah, negatif mengurangi), kind enum('violation','auto_reduction','reward','appeal','manual'), reference_id UUID NULL, note TEXT, created_by UUID NULL, created_at`.
  - Index `(student_id, semester, created_at)`.
  - RLS SELECT: pemilik atau Staff; INSERT hanya sistem/service role atau RPC.
- Fungsi/job `apply_monthly_point_reduction()`:
  - Untuk mahasiswa tanpa pelanggaran valid dalam 30 hari terakhir, saldo poin > 0 → catat mutasi `-10` (tidak di bawah 0), hanya sekali per periode (partial unique index / cek `kind='auto_reduction'` di rentang tanggal).
  - Jalankan lewat `pg_cron` (jadwal harian/bulanan) atau cron NestJS dengan service role. Pilih satu; dokumentasikan.
- RPC `get_my_point_summary(p_semester TEXT)` dan `get_point_mutations(p_semester, p_limit, p_offset)`.

### 8.4 Migrasi `202612010009_keys_audit_settings.sql` (P1/P2)

- Tabel `public.key_claim_requests`: `id, key_report_id, claimant_id, proof_note, proof_photo, status enum('pending','approved','rejected'), reviewed_by, reviewed_at, review_note, created_at`; partial unique index satu pending per laporan per claimant.
- RPC `claim_key_report(p_key_report_id, p_proof_note, p_proof_photo)` (Auth) dan `review_key_claim(p_claim_id, p_status, p_review_note)` (Staff; approved → set `key_reports.owner_id = claimant_id`).
- RPC `update_key_report(...)` Staff-only untuk edit data kunci (karena UPDATE langsung sudah dicabut).
- RPC `verify_vehicle(p_vehicle_id, p_is_verified)` Staff-only.
- Tabel `public.activity_logs`: `id, actor_id, actor_name, action, entity, entity_id, metadata JSONB, created_at`; RLS SELECT admin only; INSERT via trigger/RPC atau service role.
- Tabel `public.app_settings`: `key TEXT PK, value JSONB, updated_by, updated_at`; seed: `current_semester`, `point_reduction_amount=-10`, `point_reduction_interval_days=30`, `appeal_window_days`, `follow_up_thresholds`.
- RPC dashboard: `get_admin_dashboard(p_semester)`, `get_satpam_dashboard()` (Staff/Admin), atau izinkan service role query agregat di Nest dengan catatan performa.
- (Backlog) Tabel `notifications`, `device_tokens` + RPC pendaftaran token.

### 8.5 Master Kategori Pelanggaran & Poin (P1, perlu keputusan)

UI menampilkan daftar kategori/jenis pelanggaran dan "Tabel Sanksi Poin". Saat ini `violation_type`, `category`, dan `potential_points` adalah teks/angka bebas dari client. Opsi:

1. **Rekomendasi**: tabel `violation_types (code, label, category, default_points, is_active)` + seed; backend mengambil `potential_points` dari sini; client hanya mengirim `code`.
2. Konstanta di backend (lebih cepat, tapi tidak bisa diubah admin tanpa deploy).

Pilih opsi 1 bila admin perlu mengelola kategori; minimal backend harus memvalidasi `violation_type`/`category` terhadap daftar resmi.

---

## 9. Pemetaan Fitur UI → Backend

### 9.1 Web Admin

| Halaman / Fitur | Modul Backend | Endpoint utama |
|---|---|---|
| Login, lupa kata sandi | Auth | `/api/auth/login`, `/api/auth/forgot-password`, `/api/auth/reset-password` |
| Dashboard admin (statistik, antrean, aktivitas) | Dashboard | `GET /api/dashboard/admin` |
| Antrean verifikasi | Violation Reports | `GET /api/violation-reports?status=pending` |
| Detail verifikasi (foto, catatan pelapor, catatan petugas, setujui/tolak) | Violation Reports | `GET /api/violation-reports/:id`, `POST .../verify`, `POST .../reject` |
| Manajemen pelanggaran (semester, poin, follow-up, tindakan) | Follow-ups | `GET /api/students/summary`, `PUT /api/follow-ups/:studentId/:semester`, `POST /api/follow-ups/recalculate` |
| Kehilangan kunci (filter, tambah temuan, kembalikan, log) | Key Reports | `GET/POST /api/key-reports`, `POST .../return`, `GET .../logs` |
| Profil & pengaturan admin (akun, zona, aturan poin, log aktivitas) | Profiles, Zones, Audit | `PATCH /api/profiles/me`, `/api/zones`, `/api/admin/settings`, `/api/admin/activity-logs` |

### 9.2 Web Satpam

| Halaman / Fitur | Modul Backend | Endpoint utama |
|---|---|---|
| Login staff / kata sandi | Auth | `POST /api/auth/staff-login`, forgot/reset |
| Dashboard satpam | Dashboard | `GET /api/dashboard/satpam` |
| Antrean laporan | Violation Reports | `GET /api/violation-reports?status=pending` |
| Verifikasi laporan | Violation Reports | `GET /api/violation-reports/:id`, `POST .../verify` |
| Tolak laporan | Violation Reports | `POST .../reject` |
| Buat laporan kunci (temuan) | Key Reports | `POST /api/key-reports` |
| Kehilangan / pencarian kunci | Key Reports | `GET /api/key-reports`, `POST .../return` |
| Riwayat laporan | Violation Reports | `GET /api/violation-reports` (filter status/semester/tanggal) |
| Profil satpam | Profiles | `GET/PATCH /api/profiles/me`, `POST /api/auth/change-password` |

### 9.3 Mobile (Mahasiswa saja)

Keputusan: mobile hanya untuk mahasiswa. Tidak ada halaman admin, satpam, atau approve poin di mobile. Semua data dan keputusan poin datang dari backend; mobile hanya menampilkan dan melaporkan.

| Halaman / Fitur | Modul Backend | Endpoint utama |
|---|---|---|
| Login mahasiswa | Auth | `POST /api/auth/login`, `GET /api/auth/me` |
| Dashboard (poin, status, info kunci) | Dashboard | `GET /api/dashboard/me` |
| Leaderboard | Leaderboard | `GET /api/leaderboard` |
| Lapor parkir liar | Violation Reports + Storage | `POST /api/violation-reports`, `POST /api/storage/signed-upload` |
| Ajukan keberatan / banding bukti | Appeals | `POST /api/violation-reports/:id/appeals`, `GET /api/violation-reports/:id/appeals` |
| Kehilangan kunci (buat laporan, saya menemukan, klaim) | Key Reports | `POST/GET /api/key-reports`, `POST /api/key-reports/:id/claim` |
| Profil (riwayat laporan, riwayat pelanggaran, mutasi poin) | Profiles, Leaderboard, Violation Reports | `/api/profiles/me`, `/api/me/points`, `/api/me/points/mutations`, `/api/violation-reports/me` |
| Notifikasi push (backlog) | Notifications | `/api/notifications/*` |

---

## 10. Roadmap & Checklist Pengerjaan

### Fase 0 — Fondasi NestJS (SELESAI)

- [x] Scaffold NestJS 12 + TypeScript + `@nestjs/config`.
- [x] `SupabaseModule` / `SupabaseService` (anon + service role, lazy).
- [x] `ValidationPipe` global, prefix `/api`, CORS.
- [x] `GET /api/health`, build & typecheck lolos.
- [x] Dokumentasi awal (`README.md`, `plan.md`, dokumen ini).

### Fase 1 — Auth, Guard, Profil Dasar (P0)

- [ ] `SupabaseAuthGuard` + `RolesGuard` + decorator `@Public`, `@StaffOnly`, `@AdminOnly`, `@CurrentUser`.
- [ ] `SupabaseService.forUser(token)`.
- [ ] AuthModule: register, login, staff-login, refresh, logout, me, forgot-password, reset-password, change-password.
- [ ] Throttling endpoint auth; pesan gagal generik.
- [ ] Migrasi 0006 bagian `resolve_staff_login_email` (revoke anon) & guard profil.
- [ ] Test e2e: akses tanpa token 401, user biasa 403 di endpoint staff, staff/admin sesuai role.

### Fase 2 — Profiles, Admin Users, Zones, Vehicles (P1)

- [ ] Profiles endpoints (`/me`, list, detail).
- [ ] Admin users endpoints (service role) + validasi staff_id.
- [ ] Zones CRUD (soft delete).
- [ ] Vehicles CRUD + verify (butuh migrasi guard `is_verified` + unique plate).
- [ ] Test: user tidak bisa mengubah role/staff_id, tidak bisa set `is_verified`; plat duplikat 409.

### Fase 3 — Violation Reports (P0/P1)

- [ ] Migrasi 0006: `reporter_note`, `officer_note`, insert integrity, update RPC `verify_violation_report` (dengan catatan petugas).
- [ ] Endpoint create/list/detail/me/verify/reject.
- [ ] Alur ujung-ke-ujung admin web: antrean → detail → approve/reject → update poin mahasiswa → cek dashboard/leaderboard.
- [ ] DTO + aturan `potential_points` (master kategori atau konstanta).
- [ ] Storage signed URL atau direct-upload + validasi path.
- [ ] Test: user tidak bisa memalsukan offender/poin; verify dua kali 409; reject tanpa alasan 422; poin melebihi potential ditolak; user lain tidak bisa lihat laporan (404).

### Fase 4 — Follow-up, Leaderboard, Dashboard (P1)

- [ ] Migrasi 0008: RPC summary mahasiswa, upsert follow-up, recalculate, `point_mutations`, `get_my_point_summary`.
- [ ] Endpoint `/students/summary`, `/follow-ups`, `/follow-ups/me`, `/leaderboard`, `/me/points`, `/me/points/mutations`.
- [ ] Dashboard endpoints (admin, satpam, me) + RPC/query agregat.
- [ ] Migrasi 0006 bagian leaderboard (sembunyikan `student_id` non-staff).
- [ ] Test: anonimisasi leaderboard untuk user vs staff; user hanya bisa lihat follow-up sendiri.

### Fase 5 — Key Reports (P1)

- [ ] Endpoint create/list/detail/me/return/logs/update.
- [ ] Migrasi 0006 bagian key insert guard; RPC `update_key_report`.
- [ ] Upload foto + signed URL.
- [ ] Test: user tidak bisa set `owner_id`; return dua kali 409; log tercatat; user lain tidak bisa lihat laporan kunci orang lain.

### Fase 6 — Appeals, Klaim Kunci, Poin Otomatis, Audit (P2)

- [ ] Migrasi 0007 appeals + RPC submit/review + endpoint.
- [ ] Migrasi 0009 claim kunci + endpoint + review staff.
- [ ] Job pengurangan poin otomatis -10 (30 hari tanpa pelanggaran) + `point_mutations`.
- [ ] `activity_logs` + `app_settings` + endpoint admin.
- [ ] (Backlog) notifikasi push.

### Fase 7 — Hardening, Test, Dokumentasi (P0/P1)

- [ ] Test SQL RLS untuk semua role (anon, user, satpam, admin) di `supabase/tests/`.
- [ ] Test e2e NestJS (supertest) untuk alur utama + negatif.
- [ ] Audit seluruh endpoint: guard, DTO, error mapping, tidak ada service key bocor.
- [ ] Perbaiki migrasi 0005 agar idempoten saat dijalankan dari database kosong; uji ulang 0001→0009 berurutan.
- [ ] Update README, plan.md, dan dokumen ini; contoh `.env.example`.
- [ ] CI: `npm run build`, `npm run typecheck`, `npm test`.

---

## 11. Definition of Done per Modul

Sebuah modul dianggap selesai hanya jika:

1. Semua endpoint punya guard yang benar dan DTO tervalidasi.
2. Otorisasi diuji untuk minimal 4 peran: tanpa token, user, satpam, admin.
3. Error dari Supabase/RPC dipetakan ke HTTP code yang konsisten.
4. Tidak ada query yang memakai service role untuk operasi user-scoped.
5. RLS tetap aktif; tidak ada kebijakan yang melebar tanpa alasan.
6. Test unit (service/DTO) dan e2e (endpoint) ada dan lolos.
7. `npm run build` dan `npm run typecheck` lolos.
8. Dokumentasi endpoint (tabel di dokumen ini atau Swagger) diperbarui.

---

## 12. Strategi Pengujian

### 12.1 Matriks test SQL/RLS (`supabase/tests/`)

| Skenario | Anon | User A | User B | Satpam | Admin |
|---|---|---|---|---|---|
| Baca profil sendiri | 401 | OK | OK | OK | OK |
| Baca profil orang lain | 401 | 404/0 row | 404/0 row | OK | OK |
| Update role sendiri jadi admin | gagal | gagal | gagal | gagal | boleh |
| Insert kendaraan | gagal | boleh (owner=self) | boleh | boleh | boleh |
| Set `is_verified=true` kendaraan sendiri | gagal | gagal | gagal | boleh | boleh |
| Buat laporan pelanggaran | gagal | boleh | boleh | boleh | boleh |
| Set `offender_id` orang lain saat insert | gagal | diabaikan/ditolak | diabaikan/ditolak | boleh (jika diizinkan) | boleh |
| Verify laporan | gagal | gagal | gagal | boleh | boleh |
| Return kunci | gagal | gagal | gagal | boleh | boleh |
| Baca foto evidence orang lain | gagal | gagal | gagal | boleh | boleh |
| Leaderboard (nama lengkap) | gagal | anonim | anonim | lengkap | lengkap |

### 12.2 Test e2e NestJS

- Jalankan terhadap Supabase lokal (`supabase start`) atau project test terpisah; jangan pernah mengarah ke production.
- Buat fixture: 1 admin, 1 satpam, 2 mahasiswa, 1 kendaraan per mahasiswa, 1 laporan pending, 1 kunci.
- Uji juga jalur negatif: token kedaluwarsa, UUID invalid, body dengan field terlarang (`role`, `points_applied`, `is_verified`), akses lintas user.

---

## 13. Environment & Konfigurasi

`.env.example` saat ini:

```env
PORT=5000
SUPABASE_URL=
SUPABASE_ANON_KEY=
SUPABASE_SERVICE_ROLE_KEY=
```

Tambahan yang direkomendasikan (isi saat fitur terkait dibuat):

```env
CORS_ORIGINS=http://localhost:5173
SUPABASE_JWT_SECRET=            # hanya bila verifikasi JWT lokal dipilih (opsional; default pakai auth.getUser)
APP_SEMESTER_DEFAULT=2026-ganjil
```

Validasi env saat startup (`@nestjs/config` + schema) agar aplikasi gagal cepat bila `SUPABASE_URL`/key kosong di produksi; untuk health-only development tetap boleh tanpa Supabase (perilaku lazy saat ini dipertahankan).

---

## 14. Keputusan yang Masih Perlu Dikonfirmasi (Open Decisions)

1. **Auth lewat Nest atau langsung Supabase?** Rekomendasi: lewat Nest untuk login staff, throttling, dan konsistensi; refresh token tetap dikelola client.
2. **Sumber kategori pelanggaran & poin**: tabel master `violation_types` (rekomendasi) atau konstanta backend?
3. **Ambang poin follow-up** untuk setiap status (`Dalam pemantauan`, `Peringatan dikirim`, `Perlu pembinaan`, `Selesai`) — perlu diambil dari "Tabel Sanksi Poin" produk.
4. **Batas waktu sanggah** (UI menampilkan "Batas sanggah: 1 hari lagi") dan **efek bila sanggah diterima**: poin jadi 0, status laporan berubah, atau koreksi nilai?
5. **Apakah user biasa boleh membuat laporan kunci `found`?** RLS saat ini mengizinkan; UI mobile punya "Saya Menemukan".
6. **Apakah daftar kunci temuan boleh dilihat semua user** ("Info Kunci Tertinggal") atau hanya pemilik laporan + petugas? Jika publik, perlu RPC/endpoint khusus tanpa data pribadi.
7. **Aturan pengurangan poin otomatis**: -10 setelah 30 hari tanpa pelanggaran — apakah rolling 30 hari atau bulan kalender? Apakah poin bisa negatif? Apakah reward/bonus disiplin terpisah?
8. **Apakah `nim`, `study_program`, `email` boleh diubah sendiri oleh user** atau dikunci admin?
9. **Notifikasi push** (FCM) masuk MVP atau backlog?
10. **Semester aktif**: apakah disimpan di `app_settings` (rekomendasi) atau tetap default `2026-ganjil` di kode?

---

## 15. Referensi

- `backend/plan.md` — rencana database & RPC yang sudah berjalan.
- `backend/README.md` — setup, env, cara menjalankan.
- `backend/supabase/migrations/202612010001_initial_schema.sql` — skema awal.
- `backend/supabase/migrations/202612010002_rls_and_rpcs.sql` — RLS & RPC awal.
- `backend/supabase/migrations/202612010003_storage_buckets.sql` — bucket & policy storage.
- `backend/supabase/migrations/202612010004_role_model.sql` — role `user` + `user_type`.
- `backend/supabase/migrations/202612010005_role_model_policy.sql` — hardening role model.
- `backend/supabase/seed.sql` — seed zona parkir.
- `backend/docs/supabase-setup.md` — panduan setup Supabase & akun petugas.
