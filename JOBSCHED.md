# Job Desk Backend — Tel-U Parkir

Tanggal: 2026-12-21  
Branch: `Back-end`  
Scope: API NestJS + Supabase/PostgreSQL. Web Admin/Satpam dan mobile tetap mengikuti keputusan 2026-12-21: admin/satpam hanya di web, mobile hanya mahasiswa.

## 1. Tujuan

Membagi pekerjaan backend antara **Danu** (pengguna) dan **Cikal** agar:

- tiap area punya satu pemilik, tidak ada dua orang menulis file yang sama;
- backend punya urutan pengerjaan yang realistis, mulai dari fondasi auth/guard lalu domain operasional;
- integrasi terjadi cepat, bukan menunggu semua selesai;
- setiap task punya kriteria penerimaan yang bisa diuji.

Rujukan teknis: [`nestjs-plan.md`](nestjs-plan.md) §7–§14, [`backend-requirements.md`](backend-requirements.md) §5–§18, [`plan.md`](plan.md).

## 2. Asumsi kapasitas

- Dua orang, full-time, sprint 2 minggu. Target 4 sprint (8 minggu) untuk inti P0–P2.
- Jika ada deadline lebih ketat, potong bagian backlog (notifikasi push, klaim/sanggah lanjutan, ekspor data), **jangan** potong auth/guard, migration 0006, dan alur verifikasi laporan.
- Backend masih hanya `health` + Supabase service. Seluruh modul domain belum ada.
- Pakai Supabase lokal/project test. Jangan jalankan test atau migration ke production.
- `.env` tidak di-commit. Service role hanya dipakai di server.
- Estimasi adalah orang-day (orang-menunggu-bisa), bukan kalender. Dua orang dapat menyelesaikan task paralel kalau tidak bergantung.

## 3. Aturan kerja

1. **Satu pemilik per area.** Yang lain review, bukan menulis di file yang sama.
2. **Contract dulu, lalu implementasi.** DTO/response/HTTP mapping disepakati sebelum modul dimulai.
3. **Migration PR terpisah.** Migration harus idempotent, aman dijalankan ulang, dan diuji dari database kosong. PR code yang butuh migration menunggu migration merge.
4. **Pemilik migrasi:** Danu miliki `0006` dan `0009`; Cikal miliki `0007` dan `0008`. Jangan dua orang mengedit file migrasi yang sama.
5. **Branch:** `feat/bk-xx-...` ke `Back-end`, review peer, merge harian/sepanjang hari. Integrasi rutin agar conflict kecil.
6. **Definition of Done:** build, typecheck, test unit/e2e, RLS/akses, error mapping, dokumentasi, dan tidak ada service role untuk operasi user-scoped.
7. **Jangan commit `.env`, token, atau kunci.** Kalau kunci sempat ter-commit, rotasi dan bersihkan history.

## 4. Peta pekerjaan dan pemilik

Estimasi bersifat indikatif; sesuaikan setelah sprint 1.

| ID | Area | Pekerjaan | Owner | Pri | Est. | Output / kriteria utama |
|---|---|---|---|---|---|---|
| BK-01 | Fondasi | `SupabaseAuthGuard`, `RolesGuard`, decorator `@Public/@StaffOnly/@AdminOnly/@CurrentUser`, `forUser(token)`, error filter, DTO/pagination, validasi env | Danu | P0 | 2–3 | Build/typecheck lolos; tanpa token 401, role kurang 403, profil dibaca dari DB bukan metadata |
| BK-02 | Auth | Endpoint register/login/staff-login/refresh/logout/me/forgot/reset/change-password; throttling; pesan generik | Danu | P0 | 4–5 | e2e sukses + negatif; registrasi tidak bisa naikkan role; staff-login rate limit; logout/refresh benar |
| BK-03 | Profiles | `GET/PATCH /profiles/me`, list/detail untuk staff; field yang boleh diubah; guard kolom sensitif | Danu | P1 | 2 | User tidak boleh ubah role/user_type/staff_id/nim/study_program/email; staff lihat daftar; patch tidak valid 400/422 |
| BK-04 | Admin users | Buat/update/reset password/ban akun petugas via service role; validasi staff_id unik; proteksi admin terakhir | Danu | P1 | 2 | Admin-only; input salah 409/422; tidak ada turun admin terakhir; audit/log |
| BK-05 | Zones | CRUD zona, soft delete, normalisasi kode, unique | Danu | P1 | 1 | Admin menulis; user baca zona aktif; duplikat kode 409; nonaktif tidak muncul ke user |
| BK-06 | Vehicles | CRUD milik sendiri, list/detail staff, verify; normalisasi plat; unique; guard `is_verified` | Danu | P1 | 2 | Owner tidak bisa set `is_verified`; plat duplikat 409; staff bisa verify; hapus tidak merusak laporan |
| BK-07 | Storage | Signed upload/download/delete; validasi bucket, MIME, ukuran, path milik user/staff/terkait | Danu | P1 | 2 | Path/type/ukuran salah ditolak; URL signed singkat; akses lintas user/penyedia ditolak |
| BK-08 | Migration 0006 + RLS | 11 item hardening: storage policy, guard `is_verified`, unique plat, insert laporan, guard profil, guard key report, revoke `resolve_staff_login_email`, leaderboard, notes RPC, policy idempoten, kolom notes; plus RLS test matrix | Danu | P0 | 3–4 | Migrasi dari DB kosong dan ulang aman; RLS anon/user/satpam/admin benar; tidak ada kebocoran baru |
| BK-09 | Dashboard/settings/audit | Dashboard admin/satpam/me; `app_settings`; `activity_logs`; admin settings/activity logs; koordinasi kebutuhan job pengurangan poin | Danu | P1/P2 | 4–5 | Angka dashboard cocok dengan data; admin-only; log admin-only; **SELESAI** — dashboard API layer implemented; kebutuhan job selaras BK-18 |
| BK-10 | Violation reports | Create/list/detail/me/verify/reject; DTO; `potential_points`; catatan pelapor/petugas; integrasi storage | Cikal | P0/P1 | 4–5 | User tidak bisa spoof offender/vehicle/status/poin; verify dua kali 409; reject tanpa alasan 422; poin > potential 422; lintas user 404 |
| BK-11 | Migration 0007 + appeals RPC | `violation_appeals`, RLS, satu pending per laporan, submit/review, efek penerimaan, ledger/audit | Cikal | P1 | 2–3 | Hanya terlapor bisa submit; pending ganda 409; review staff; efek poin sesuai keputusan |
| BK-12 | Appeal endpoints | List/detail/review appeal; scope akses; transisi status | Cikal | P1 | 2 | Pemohon/staff saja; state ilegal 409; data orang lain 404 |
| BK-13 | Key reports | Create/list/detail/me/return/logs/update; guard `owner_id`/`key_code`; return RPC; log penanganan; foto signed | Cikal | P1 | 3–4 | Non-staff tidak boleh set owner/key_code; return dua kali 409; log tercatat; scope benar |
| BK-14 | Migration 0009 + key claims RPC + schema audit/settings | `key_claim_requests`, claim/review, update key report, `activity_logs`, `app_settings`, grant/RLS; endpoint settings/audit ada di BK-09 | Danu | P1/P2 | 2–3 | Migrasi idempotent; RLS benar; klaim pending unik; settings valid; audit insert/read |
| BK-15 | Key claim endpoints | Claim/review klaim kunci; approve memakai `owner_id`; tolak; duplikat pending | Cikal | P2 | 2 | Hanya claimant klaim; staff putuskan; approve menghubungkan owner; pending ganda 409 |
| BK-16 | Migration 0008 + follow-ups/points RPC | `point_mutations`, rekap mahasiswa, upsert/recalculate follow-up, `get_my_point_summary`, mutasi poin, fungsi pengurangan; skedul/jawaban idempotency di BK-18 | Cikal | P1 | 3–4 | Staff lihat rekap; admin upsert; ledger konsisten; fungsi idempotent dan tidak negatif |
| BK-17 | Follow-ups/leaderboard/my points | `/students/summary`, `/follow-ups`, `/leaderboard`, `/me/points`, mutasi poin; anonimisasi leaderboard | Cikal | P1 | 4–5 | User hanya data sendiri; staff lengkap; leaderboard non-staff tidak bocorkan `student_id`/NIM; angka cocok |
| BK-18 | Auto point reduction | Job -10 setelah 30 hari tanpa pelanggaran valid, batas bawah 0, sekali per periode | Cikal | P2 | 1–2 | Idempoten; tidak membuat poin negatif; dry-run/log; tidak double |
| BK-19 | Integration/e2e/hardening | Uji alur utama + negatif, RLS matrix, audit endpoint, service role, error mapping; Danu lead, Cikal domain | Both | P0/P1 | 4–5 | **SELESAI** — E2E test suite created; core flow lolos; role/akses/lintas user divalidasi; build/typecheck lolos; no secret bocor |
| BK-20 | Docs/CI/release | Update README/plan/job desk, CI build/typecheck/test, release notes | Both (Danu lead) | P0 | 1–2 | Dokumentasi sinkron; CI lolos; catatan perubahan dan kendali |

## 5. Rencana sprint

### Sprint 1 — fondasi dan akun (minggu 1–2)

- BK-01, BK-02, BK-03, BK-04, BK-05, BK-06, BK-07, BK-08.
- Output: guard/tenant client, auth end-to-end, profil/admin users/zones/vehicles, signed storage, migration 0006 + RLS matrix.
- Demo: login user/staff/admin, lihat/edit profil, kelola zona/kendaraan, upload/download file, uji 401/403/409.

### Sprint 2 — laporan dan kunci (minggu 3–4)

- BK-10, BK-11, BK-12, BK-13, BK-14.
- Output: violation report create/verify/reject, appeals, key reports/return/logs, key claim migration/RPC.
- Demo: admin verifikasi laporan dan terapkan poin; staff tolak; pengaju sanggah; staff kembalikan kunci; klaim kunci.

### Sprint 3 — pemenuhan mahasiswa dan dashboard (minggu 5–6)

- BK-16, BK-17, BK-18, BK-09.
- Output: point mutations, student summary, follow-ups, leaderboard, my points, dashboard, settings/audit, auto reduction.
- Demo: rekap mahasiswa, upsert follow-up, leaderboard anonim untuk user, dashboard cocok data, job pengurangan diuji.

### Sprint 4 — kualitas dan rilis (minggu 7–8)

- BK-19, BK-20, hardening sisa, docs, CI, release.
- Output: full e2e/RLS, audit keamanan, build/typecheck, dokumentasi final, rilis.
- Demo: uji skenario negatif dan lintas role; rollback/migrasi dari kosong.

## 6. Keputusan yang harus segera diputuskan

Ini memblokir task tertentu. Jangan mulai task yang bergantung sebelum ada keputusan.

| Keputusan | Owner | Butuh sebelum | Rekomendasi awal |
|---|---|---|---|
| Sumber kategori/poin pelanggaran: tabel master vs konstanta | Cikal + Danu | BK-10, BK-16 | Tabel `violation_types` + seed; client kirim `code`, backend hitung `potential_points` |
| Batas waktu sanggah dan efek bila diterima | Danu + Cikal | BK-11, BK-12 | 3×24 jam; diterima -> `points_applied=0` + mutasi ledger, sesuai konfirmasi produk |
| Ambang/status follow-up | Danu | BK-16, BK-17 | Pakai Tabel Sanksi Poin produk; sementara 5/10/15 untuk monitoring/peringatan/pembinaan, lalu dikonfirmasi |
| Aturan pengurangan poin otomatis | Cikal | BK-16, BK-18 | Rolling 30 hari tanpa pelanggaran valid, -10, floor 0, tanpa reward di MVP |
| User boleh ubah nim/study_program/email? | Danu | BK-03, BK-04 | Tidak; admin/Supabase Auth yang mengelola |
| User boleh membuat laporan kunci `found`? Daftar temuan publik? | Cikal | BK-13 | Boleh `found` untuk user login; daftar publik tidak di MVP |
| Notifikasi push MVP atau backlog | Both | BK-20 | Backlog; MVP in-app/opsional saja |

## 7. Definition of Done per area

- Semua endpoint punya guard/DTO/validation dan peta error konsisten.
- Uji minimal: tanpa token, token kedaluwarsa, user vs staff vs admin, lintas user, transisi ganda, input invalid.
- Migration diuji dari database kosong dan dijalankan ulang; indeks/constraint/RLS ada.
- Tidak ada service role untuk query/user action yang seharusnya pakai JWT user.
- Build, typecheck, test lolos; dokumentasi endpoint/data diperbarui.
- PR memakai deskripsi singkat: masalah, perubahan, cara uji, dampak migration/rollback.

## 8. Risiko dan penanganan

- **Beban Cikal lebih berat di sprint 1–2** karena memegang domain inti. Setelah sprint 1, hitung ulang; pindahkan BK-13/BK-15 bila perlu.
- **Perbedaan contract vs migration.** PR migration lebih dulu; code menunggu kontrrak. Jangan menambah kolom tanpa endpoint/DTO.
- **Test ke environment produk.** Pakai lokal/project test; production hanya untuk deploy terpisah.
- **Web/mobile masih prototipe.** Integrasi backend dengan FE masih terpisah; jangan blok backend hanya karena UI belum siap.
- **Kredensial.** `.env` tidak di-commit; service role hanya server; kalau bocor, rotasi segera.

## 9. Komunikasi

- Diskusi harian singkat: selesai, berikutnya, blocker.
- Task ID dipakai di PR/issue; satu area satu PR.
- Danu sebagai integrator/lead backend; Cikal sebagai pemilik domain pelanggaran/kunci/follow-up.
- Revisi dokumen ini setelah sprint 1 berdasarkan beban nyata, bukan setelah proyek selesai.