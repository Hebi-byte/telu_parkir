# Tel-U Parkir — Monorepo

Repositori ini menggabungkan **backend API NestJS**, **frontend web React**, dan **aplikasi mobile Flutter** untuk sistem manajemen parkir Telkom University (Tel-U Parkir) pada branch `main`.

## Struktur

```text
/                            # Backend API NestJS + migrations Supabase
├── package.json             # Script backend: build, start, start:dev, typecheck
├── src/
│   ├── main.ts              # Bootstrap NestJS, prefix /api, validasi, CORS
│   ├── app.module.ts
│   ├── modules/health/      # GET /api/health
│   └── supabase/            # Client Supabase anon & service role
├── supabase/
│   ├── config.toml
│   ├── seed.sql
│   └── migrations/          # 202612010001 … 202612010005
├── docs/supabase-setup.md   # Setup project & akun petugas
├── nestjs-plan.md           # Rencana modul, endpoint, dan checklist NestJS
├── backend-requirements.md  # Persyaratan fungsional backend
└── README.md

tel-u-parkir/WEB-FE/         # Frontend web React + Vite (Admin & Satpam)
Mobile-FE/                   # Aplikasi mobile Flutter (mahasiswa)
```

## Cakupan platform

- **Admin dan Satpam hanya di web.** Mobile tidak memiliki halaman admin/satpam.
- **Mobile hanya untuk mahasiswa.**
- Admin menyetujui poin/tindak lanjut dan mengelola pengaturan di web; Satpam memverifikasi laporan dan serah terima di web.
- Alur approve/reject dan update poin harus berjalan di backend; web/mobile membaca hasilnya. Pada tahap ini web/mobile masih berupa prototipe UI dengan data contoh sampai tersambung ke API/Supabase.

## Prasyarat

- Node.js 20+ dan npm 10+ (backend dan web)
- Flutter SDK (mobile)
- Project Supabase (referensi proyek: `ihkprujdcvvnakonsnva`)

## Menjalankan Backend

1. Salin `.env.example` menjadi `.env` di root lalu isi:
   ```env
   PORT=5000
   SUPABASE_URL=https://<project-ref>.supabase.co
   SUPABASE_ANON_KEY=<anon-key>
   SUPABASE_SERVICE_ROLE_KEY=<service-role-key>
   ```
2. Jalankan migrations `supabase/migrations/202612010001_initial_schema.sql` sampai `202612010005_role_model_policy.sql`, lalu `supabase/seed.sql` (pakai Supabase SQL Editor atau Supabase CLI).
3. Install dan jalankan:
   ```bash
   npm install
   npm run start:dev
   ```
4. Cek health: `GET http://localhost:5000/api/health`

Jangan commit `.env`. Kredensial service role hanya untuk proses backend/server-side.

## Menjalankan Web

```bash
cd tel-u-parkir/WEB-FE
npm install
npm run dev
```

Build produksi: `npm run build`. Aplikasi memakai klien Supabase di
`src/lib/supabaseClient.js`; nilai `VITE_SUPABASE_URL` dan
`VITE_SUPABASE_ANON_KEY` bisa disediakan di `.env`, dengan fallback
ke project Tel-U Parkir. Untuk produksi, hapus fallback dan wajibkan env.

## Menjalankan Mobile

```bash
cd Mobile-FE
flutter pub get
flutter run
```

Analisis kode: `flutter analyze`.

## Keamanan & Ragam File

- File `.env` dan `.env.local` diabaikan Git. Isi hanya di lokal/deployment.
- Jangan commit kunci service role atau kunci apa pun yang berpotensi rahasia.
- Kunci anon Supabase boleh dipakai di frontend, tetapi tetap batasi dengan RLS.
- RLS dan fungsi RPC di Supabase adalah lapisan keamanan utama; jangan mengandalkan filtering di frontend.

## Catatan Integrasi

Branch `main` hasil merge `Front-end-Web`, `Front-end-Mobile`, dan `Back-end`.
Backend dirancang sebagai API authoritative; frontend dapat diarahkan ke endpoint NestJS
atau klien Supabase sesuai tahap pengembangan. Dokumen rinci backend ada di
`nestjs-plan.md`, `backend-requirements.md`, dan `docs/supabase-setup.md`.