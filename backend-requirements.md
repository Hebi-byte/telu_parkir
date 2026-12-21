# Dokumen Persyaratan Backend Tel-U Parkir

Dokumen ini merangkum ruang lingkup backend untuk 10 area yang dipilih tim, ditambah ketentuan teknis, data, aturan bisnis, batas keamanan, dan kriteria penerimaan. Fokusnya adalah backend API dan perubahan database; tidak ada desain ulang antarmuka web/mobile.

- Dokumen: persyaratan fungsional backend
- Status: draft untuk dipakai sebagai acuan pengerjaan
- Branch kerja: `Back-end`
- Terakhir diperbarui: 2026-12-21
- Rujukan teknis: `nestjs-plan.md`, `plan.md`, `README.md`, migrasi `supabase/migrations/202612010001` sampai `202612010005`

---

## 1. Tujuan dan Ruang Lingkup

Tujuan backend adalah menjadi satu-satunya sumber data dan aturan bisnis untuk:

- Web Admin
- Web Satpam
- Aplikasi mobile mahasiswa (tidak ada halaman admin atau satpam di mobile)

Backend memakai NestJS (TypeScript) dengan Supabase sebagai layanan database, autentikasi, penyimpanan file, dan implementasi RLS/RPC. NestJS tidak menggantikan RLS; ia memanggil Supabase dengan token milik pengguna sehingga aturan keamanan di database tetap berlaku.

Ruang lingkup mencakup:

1. Autentikasi dan otorisasi: login, logout, lupa/reset kata sandi, JWT, pembatasan akses Admin dan Satpam.
2. Manajemen pengguna: profil Admin dan Satpam, perubahan data, kata sandi, pengaturan akun.
3. Dashboard: ringkasan data, statistik, aktivitas, dan informasi operasional untuk Admin dan Satpam.
4. Manajemen laporan pelanggaran: tampilkan, cari, filter, kelola laporan beserta kendaraan, pelapor, lokasi, tanggal, dan bukti foto.
5. Verifikasi laporan: antrean, pemeriksaan bukti, setuju/tolak, alasan penolakan, dan catatan verifikasi.
6. Manajemen pelanggaran mahasiswa: data mahasiswa, riwayat, poin, peringkat, dan status tindak lanjut.
7. Manajemen kehilangan/penemuan kunci: laporan, status, pencarian kecocokan, dan serah terima.
8. Riwayat laporan berdasarkan status, tanggal, dan informasi lain.
9. Manajemen file: unggahan dan penyimpanan foto bukti pelanggaran serta foto laporan kunci.
10. Pengaturan sistem: zona parkir, notifikasi, dan catatan aktivitas sistem.

Di luar cakupan yang harus diprioritaskan sekarang:

- Desain ulang UI, redesen halaman, dan preferensi desain.
- Integrasi pembayaran, hardware parkir, atau sistem lain di luar Supabase.
- Fitur yang belum disebutkan, kecuali menjadi prasyarat untuk fitur di atas.
- Pengembangan aplikasi mobile/web; backend hanya memberikan kontrak dan data.

Keputusan platform (2026-12-21):
- Admin dan Satpam hanya berjalan di web. Tidak ada halaman admin atau satpam di mobile untuk saat ini.
- Mobile hanya untuk mahasiswa. Login mobile hanya menyiapkan alur mahasiswa.
- Admin yang menyetujui poin, menetapkan tindak lanjut, dan mengelola pengaturan hanya di web. Mobile tidak punya alur approve poin.
- Mobile harus menerima hasil keputusan admin dari backend. Data poin/status di mobile tidak boleh diubah atau disetujui client.
- Backend tetap satu-satunya sumber data untuk web admin, web satpam, dan mobile mahasiswa.
- Jika nanti admin/satpam butuh mobile, buat alur aplikasi atau role terpisah, bukan menambahkan halaman admin ke aplikasi mahasiswa.

Kepatuhan akhir bagi setiap area: API terlindungi, validasi di batas sistem, transisi status yang aman, audit yang dapat dilacak, dan ada test yang membuktikan perilakunya.

---

## 2. Peta Lingkup 10 Area

1. Autentikasi dan otorisasi → modul auth, profil, guard akses.
2. Manajemen pengguna → modul profiles, admin-users, pengaturan akun.
3. Dashboard → modul dashboard, query agregat, log aktivitas.
4. Laporan pelanggaran → modul violation-reports, storage.
5. Verifikasi → modul violation-reports, RPC atomik.
6. Pelanggaran mahasiswa → modul follow-ups, leaderboard, data poin.
7. Kunci hilang/temuan → modul key-reports, log penanganan, klaim.
8. Riwayat laporan → modul violation-reports, key-reports, data poin.
9. Manajemen file → modul storage, bucket Supabase.
10. Pengaturan sistem → modul zones, settings, activity logs, notifications.

Beberapa area saling bergantung: verifikasi menghasilkan data poin dan riwayat; manajemen mahasiswa membaca hasil verifikasi; dashboard merangkum ketiganya; file menjadi bagian dari laporan; dan audit/log melacak perubahan yang terjadi di ketiga area itu.

---

## 3. Model Pengguna dan Aturan Akses

### 3.1 Model role dan tipe pengguna

Di database:

- `profiles.role` bernilai `user` atau `admin`.
- `profiles.user_type` bernilai `mahasiswa`, `dosen`, `staf`, atau `satpam`.
- “Staff” adalah `role = admin` ATAU `user_type = satpam`. Ini sama dengan fungsi `public.is_staff()`.
- “Admin” adalah `role = admin`.
- Satpam adalah tipe pengguna dengan akses operasional, bukan role terpisah.

Konsekuensi praktis: semua logika baru harus memakai model ini. Jangan lagi memeriksa `role IN ('satpam','admin')` karena itu sisa model lama.

### 3.2 Matriks akses umum

| Area | Pengguna login biasa | Staff (admin atau satpam) | Admin |
|---|---|---|---|
| Autentikasi | login, refresh, logout, reset | sama | sama |
| Profil sendiri | baca/ubah field yang diizinkan | baca/ubah profil sendiri | baca/ubah semua profil |
| Kelola akun staff | tidak | tidak | ya |
| Dashboard operasional | ringkasan milik diri | dashboard Satpam | dashboard Admin |
| Laporan pelanggaran | laporan miliknya dan laporan pada dirinya | semua laporan | semua laporan |
| Verifikasi/tolak laporan | tidak | ya | ya |
| Rekap mahasiswa dan follow-up | hanya datanya sendiri | datanya untuk operasi | semua + kelola follow-up |
| Laporan kunci | laporan miliknya | semua laporan | semua laporan |
| Serah terima kunci | tidak | ya | ya |
| Klaim kunci | klaim miliknya | lihat dan putuskan klaim | lihat dan putuskan klaim |
| Riwayat | riwayat miliknya | semua riwayat | semua riwayat |
| File bukti | miliknya dan pihak terkait | semua file terkait operasi | semua |
| Zona parkir | baca zona aktif | baca semua | kelola |
| Pengaturan sistem | tidak | baca bila perlu | kelola |
| Log aktivitas | tidak | lihat bila perlu | lihat dan kelola |

### 3.3 Cakupan platform dan peran frontend

Untuk saat ini:
- Web Admin dan Web Satpam adalah portal admin/petugas. Admin dan Satpam tidak punya halaman di aplikasi mobile.
- Mobile hanya untuk mahasiswa. Halaman login mobile hanya mahasiswa; pilihan Admin/Satpam tidak boleh tampil sebagai pilihan login yang berfungsi.
- Admin menyetujui poin dan tindak lanjut di web. Satpam memverifikasi laporan dan serah terima kunci di web. Mobile hanya membaca data mahasiswa.
- Alur approve/reject laporan dan update poin harus berjalan di backend, lalu hasilnya dipakai mobile dan web. Jangan ada komentar “sudah approve” di client yang tidak memanggil server.
- Jika nanti admin/satpam membutuhkan mobile, buka pemisahan aplikasi atau role-based flow; jangan menyisipkan halaman admin ke aplikasi mahasiswa.

Aturan umum:

- Semua endpoint non-publik wajib memakai guard autentikasi dan guard otorisasi di NestJS.
- Query tetap memakai client anon + JWT user sehingga RLS menegaskan batas data. Service role hanya untuk operasi admin/sistem yang memang perlu melewati RLS, dan harus dipastikan di sisi backend.
- Jangan pernah mengambil keputusan role dari `user_metadata` atau dari request body.
- Perubahan data sensitif (role, user_type, staff_id, status, poin, serah terima) harus lewat endpoint yang memiliki izin dan sebaiknya tercatat.

---

## 4. Ketentuan Teknis Umum

### 4.1 API

- Prefix global `/api`.
- Format JSON; autentikasi dengan `Authorization: Bearer <access_token>`.
- Respons sukses dengan bentuk seragam, misalnya `success`, `data`, dan `meta` bila paginasi.
- Respons error dengan `success`, `error.code`, dan `error.message`; detail tambahan hanya untuk validasi dan tanpa bocoran internal.
- Kode HTTP: 400 validasi, 401 bukan token, 403 role, 404 tidak ditemukan atau di luar akses, 409 konflik/transisi ilegal, 422 aturan domain, 429 rate limit, 500 error internal.
- Paginasi `page` dan `limit`, batas maksimum; filter dan sorting hanya pada kolom yang diizinkan.
- Timestamp UTC ISO-8601; semester format `YYYY-ganjil` atau `YYYY-genap`.
- Plat kendaraan dinormalkan: trim, uppercase, dan pembandingan tanpa spasi.
- Idempotensi pada operasi berstatus: percobaan ulang laporan yang sudah diproses harus menghasilkan 409, bukan data ganda.
- Validasi DTO dengan `class-validator`; request yang mengandung field terlarang harus ditolak, bukan diabaikan diam-diam.
- CORS memakai allowlist dari konfigurasi; jangan memakai `origin: true` di produksi.
- Logging tanpa password, token, kunci layanan, atau isi file; sertakan request ID.

### 4.2 Autentikasi dan JWT

- Autentikasi disediakan Supabase Auth; password dihasapi Supabase, bukan disimpan NestJS.
- Access token JWT bertanggung jawab atas identitas dan scope sesi; refresh token dipakai untuk memperbarui.
- Guard memverifikasi token, mengambil profil, menolak 401 bila token tidak valid/kedaluwarsa, dan menolak 403 bila role tidak cukup.
- Logout harus membatalkan/mengakhiri sesi yang diminta; client juga wajib membuang token lokal.
- Lupa/reset kata sandi memakai alur resmi Supabase; selalu balas sukses generik pada permintaan reset untuk mencegah enumerasi email.
- Ganti kata sandi saat login harus memverifikasi password lama/re-autentikasi.
- Rate limit pada login, staff-login, dan forgot-password; pesan gagal generik.
- Akun diblokir/dinonaktifkan harus ditolak dengan pesan yang aman dan konsisten.
- Token harus dipastikan milik pengguna yang sedang request; jangan memakai token satu request untuk request lain.

### 4.3 Basis data dan integritas

- RLS aktif pada seluruh tabel yang berisi data pengguna.
- Status laporan dan serah terima berubah hanya lewat RPC atomik dengan `FOR UPDATE`, bukan UPDATE langsung dari aplikasi.
- Poin hanya berlaku pada laporan yang sudah valid dan dengan `points_applied`; laporan pending/ditolak tidak menambah poin.
- Satu laporan hanya diproses sekali; percobaan kedua mendapat 409.
- Kode laporan dan kode kunci dihasilkan oleh database, bukan client.
- Penghapusan data historis dihindari; gunakan status/nonaktifkan bila perlu.
- Constraint unik wajib: plat kendaraan dalam bentuk normalisasi, kode laporan, kode kunci, dan satu follow-up per mahasiswa/semester.
- Kolom dan tabel baru harus punya RLS, indeks yang mendukung filter utama, dan aturan akses admin/staff/user.

### 4.4 Audit, notifikasi, dan file

- Aktivitas penting dicatat: login/login gagal yang relevan, perubahan akun/role, verifikasi/penolakan laporan, follow-up, serah terima kunci, klaim, perubahan pengaturan, dan akses pengaturan log.
- Log tidak boleh mudah diubah atau dihapus oleh pengguna biasa; akses dibatasi admin.
- Notifikasi dipicu oleh event penting; channel dan preferensi harus jelas. Notifikasi tidak menggantikan audit log.
- File disimpan di Supabase Storage, bukan di database. Bukti dan foto kunci berada di bucket private; avatar boleh publik dengan batasan.
- Baca file memakai signed URL singkat setelah izin dicek. Upload validasi tipe, ukuran, dan path.
- Retensi dan penghapusan file harus kebijakan, dan file terisolasi/orphan dibersihkan.

### 4.5 Kesiapan dan pengujian

- Setiap perubahan harus lolos `npm run build` dan `npm run typecheck`.
- Ada test unit untuk service/DTO dan test e2e untuk endpoint.
- Ada test SQL/RLS untuk peran anon, user, satpam, dan admin.
- Test mencakup jalur sukses, jalur gagal, akses lintas pengguna, transisi status ganda, dan data tidak valid.
- Dokumen endpoint dan batasan diperbarui saat fitur selesai.

---

## 5. Area 1: Autentikasi dan Otorisasi

Tujuan: memastikan hanya pengguna sah yang mengakses data dan tindakan, dengan peran yang tepat.

Kebutuhan fungsional:

1. REGISTER-01: registrasi dengan email, password, nama lengkap, dan data pendukung (nim/program studi/telepon bila dipakai). Profil baru dibuat otomatis dengan role `user` dan `user_type = mahasiswa`; metadata registrasi tidak boleh mengubah role atau tipe pengguna.
2. LOGIN-01: login email/password mengembalikan sesi/token dan data profil. Gagal login memakai pesan generik; tidak menyarankan apakah email atau password yang salah.
3. LOGIN-02: login staff berdasarkan `staff_id` dan password. NestJS mencari email profil staff lewat service role, lalu melakukan login Supabase. Staff_id dibandingkan tanpa memperdulikan huruf besar/kecil; duplikat staff_id harus dicegah di database.
4. REFRESH-01: refresh token menghasilkan access token baru; token refresh invalid/kedaluwarsa ditolak.
5. LOGOUT-01: logout membatalkan sesi/menghapus token sesi; setelah itu request lama tidak boleh diterima.
6. FORGOT-01: lupa kata sandi mengirim tautan reset ke email; respons generik dan dibatasi rate.
7. RESET-01: reset kata sandi memakai token recovery dan kata sandi baru yang memenuhi kebijakan kekuatan kata sandi. Token sekali pakai/kedaluwarsa ditolak.
8. CHANGE-01: pengguna login mengganti kata sandi dengan memasukkan password lama; verifikasi dulu sebelum update.
9. GUARD-01: endpoint publik/protected dipetakan dengan benar. Token hilang/salah/kedaluwarsa = 401; role tidak cukup = 403; data di luar akses = 404.
10. ACCESS-01: akses staff/admin dihitung dari profil di database, bukan dari client. Staff = admin atau satpam; admin = role admin.
11. THROTTLE-01: login, staff-login, dan forgot-password punya batas permintaan; pelanggaran mendapat 429 dan tidak membocorkan informasi.
12. AUDIT-01: login berhasil/gagal dan perubahan kata sandi dicatat tanpa menyimpan password atau token.

Data:

- `auth.users` dan `profiles` dari Supabase; trigger membuat profil saat signup.
- Field profil yang relevan: nama, email, telepon, role, user_type, nim, program studi, staff_id, assigned_post, avatar_url.
- Optional: preferensi notifikasi, status/keterbatasan akun. Status blokir bisa memakai fitur Supabase Auth; jika tidak, perlu kolom tambahan.

API yang perlu dibuat:

- POST `/api/auth/register`
- POST `/api/auth/login`
- POST `/api/auth/staff-login`
- POST `/api/auth/refresh`
- POST `/api/auth/logout`
- GET `/api/auth/me`
- POST `/api/auth/forgot-password`
- POST `/api/auth/reset-password`
- POST `/api/auth/change-password`

Batasan dan kasus tepi:

- Email terdaftar tetapi belum verifikasi: keputusan produk; saran, tahan login atau minta verifikasi dengan pesan jelas.
- Staff_id tidak ditemukan: jangan beri tahu apakah ID itu ada; gunakan pesan gagal generik.
- Kata sandi lama/salah saat ganti: 401/422 sesuai konsistensi.
- Refresh token dipakai beberapa kali: tentukan rotasi dan penanganan token terpakai.
- Perubahan email/akun: apakah diizinkan? Saran: tidak di pengguna biasa; admin/Supabase Auth yang mengelola.
- Login dari perangkat bersama: logout hanya untuk sesi yang diminta.

Kriteria penerimaan:

- Tanpa token 401; token kadaluwarsa 401; user biasa 403 di endpoint admin/staff.
- Login staff berhasil dengan staff_id dan password benar, gagal dengan benar.
- Registrasi tidak bisa menaikkan role lewat metadata.
- Reset kata sandi berhasil dengan token valid dan ditolak dengan token invalid/kedaluwarsa.

Status: trigger profil, `is_staff()`, dan `resolve_staff_login_email` sudah ada; guard, endpoint auth, throttling, dan perbaikan akses fungsi resolve belum ada.

---

## 6. Area 2: Manajemen Pengguna

Tujuan: mengelola profil dan akun Admin/Satpam serta pengaturan akun pengguna tanpa membolehkan peningkatan hak sendiri.

Kebutuhan fungsional:

1. PROFIL-SAYA-01: pengguna membaca dan memperbarui profil miliknya. Field yang boleh diubah dibatasi, misalnya nama, telepon, avatar; field identitas dan peran dikunci.
2. PROFIL-SAYA-02: avatar diunggah ke bucket `avatars`; path/URL divalidasi dan hanya milik pengguna.
3. ADMIN-PROFIL-01: admin membaca daftar dan detail profil, termasuk Admin/Satpam; data pribadi ditampilkan sesuai kebutuhan operasional dan kebijakan privasi.
4. ADMIN-CREATE-01: admin membuat akun staff/admin lewat Supabase Admin API. Data minimal: email, nama, role, user_type, dan staff_id untuk staf/satpam. Password bisa dibuat/dikirim admin atau memakai alat reset.
5. ADMIN-UPDATE-01: admin mengubah nama, telepon, role, user_type, staff_id, dan assigned_post. Perubahan role/tipe/staff_id dicatat dan tidak boleh menyebabkan kehilangan admin terakhir atau demosi diri pada kasus yang dilarang.
6. ADMIN-RESET-01: admin mengirim ulang reset password atau membuat link recovery untuk akun staff.
7. ADMIN-BAN-01: admin memblokir/membuka blokir akun (jika dipilih). Akun diblokir tidak bisa login atau melakukan akses.
8. SETTINGS-01: pengaturan akun mencakup profil, kata sandi, avatar, dan preferensi notifikasi bila ada. Tidak ada pengaruh ke data lain tanpa otorisasi.
9. GUARD-01: pengguna biasa tidak boleh mengubah role, user_type, staff_id, atau email identitas. Staff tidak boleh mengelola akun lain; hanya admin.

Data:

- `profiles`: id, full_name, email, phone, role, user_type, nim, study_program, staff_id, assigned_post, avatar_url, created_at, updated_at.
- Opsional: kolom preferensi notifikasi atau status akun; hindari duplikasi dengan fitur Supabase Auth.
- Perubahan profil perlu guard trigger untuk kolom sensitif; admin tetap boleh.

API:

- GET `/api/profiles/me`
- PATCH `/api/profiles/me`
- GET `/api/profiles`
- GET `/api/profiles/:id`
- POST `/api/admin/users`
- PATCH `/api/admin/users/:id`
- POST `/api/admin/users/:id/reset-password`
- POST `/api/admin/users/:id/ban`
- POST `/api/auth/change-password`

Batasan dan kasus tepi:

- Duplikat `staff_id` atau `nim` harus 409.
- Admin yang mencoba menurunkan role terakhir admin harus ditolak.
- Perubahan role dan user_type harus konsisten; misalnya akun satpam memakai user_type satpam dan akses staff.
- Hapus akun: keputusan produk; jika diizinkan, cek data laporan/kunci yang menyangkutnya. Saran: jangan hard delete; gunakan nonaktifkan.
- Password reset diakui hanya setelah email/identitas valid; jangan kirim tautan ke alamat berbeda.
- Avatar: batas ukuran/MIME dan path milik sendiri.

Kriteria penerimaan:

- User mencoba mengubah role/staff_id sendiri → ditolak/diabaikan dengan error.
- Satpam mencoba endpoint admin → 403.
- Admin membuat akun staff dengan data valid → profil terbentuk dan akses sesuai.
- Admin mencoba mengubah akun terakhir → ditolak.

Status: tabel dan sebagian RLS sudah ada; admin user management, guard kolom, dan endpoint belum ada.

---

## 7. Area 3: Dashboard

Tujuan: memberi ringkasan dan informasi operasional yang relevan per peran, tanpa menampilkan data yang bukan wewenangnya.

Kebutuhan fungsional:

1. DASH-ADMIN-01: dashboard Admin menampilkan ringkasan laporan per status, jumlah antrean pending, jumlah mahasiswa/kendaraan, status kunci (hilang/temuan/terbalimkan), follow-up aktif, tren waktu, laporan terbaru, dan pelanggar teratas.
2. DASH-SATPAM-01: dashboard Satpam menampilkan antrean verifikasi, jumlah yang ditangani hari ini, tugas kunci, laporan terbaru, dan aktivitas operasional petugas.
3. DASH-ME-01: pengguna melihat ringkasan miliknya: poin, jumlah pelanggaran valid, peringkat, laporan aktif, laporan kunci aktif, dan status follow-up.
4. DASH-ACTIVITY-01: aktivitas terbaru memuat tindakan penting (verifikasi, penolakan, serah terima, perubahan follow-up, perubahan akun) bila log aktivitas tersedia.
5. DASH-FILTER-01: dashboard bisa difilter semester/rentang waktu sesuai definisi; angka harus konsisten dengan halaman daftar.
6. DASH-PAGINATION-01: daftar terbaru dan pelanggar teratas dibatasi jumlahnya; tidak membuka seluruh tabel.
7. DASH-PERF-01: query agregat memakai indeks yang relevan dan memiliki batas waktu; hasilnya tidak bergantung pada pengulangan data mentah besar.

Data:

- Tabel existing: profiles, vehicles, violation_reports, student_follow_ups, key_reports, key_handling_logs.
- Belum ada: activity_logs untuk aktivitas yang lengkap; app_settings untuk semester/aturan bila perlu.
- Dashboard tidak boleh mengubah data; read-only.

API:

- GET `/api/dashboard/admin`
- GET `/api/dashboard/satpam`
- GET `/api/dashboard/me`
- Optional: GET `/api/dashboard/admin/activity` atau endpoint log aktivitas terpisah.

Batasan dan kasus tepi:

- Definisikan “laporan” dan “tindak lanjut” secara eksplisit; hindari perhitungan ganda.
- Semester tanpa data harus menghasilkan angka nol, bukan error.
- Rentang waktu kosong/kedaluwarsa ditangani validasi.
- Admin/Satpam tidak boleh melihat data di luar otorisasi; aggregate tidak boleh menjadi celah RLS.
- Angka dashboard dan list harus konsisten; gunakan sumber data dan kondisi filter yang sama.

Kriteria penerimaan:

- Jumlah dashboard cocok dengan jumlah data yang dihitung langsung.
- User biasa tidak bisa memanggil dashboard admin.
- Dashboard Satpam tidak membocorkan data yang bukan operasionalnya.
- Data kosong menghasilkan respons valid, bukan 500.

Status: belum ada dashboard API; dasar data sudah ada.

---

## 8. Area 4: Manajemen Laporan Pelanggaran

Tujuan: menampung, mencari, memfilter, dan menampilkan laporan pelanggaran beserta data terkait, dengan akses dan bukti yang aman.

Kebutuhan fungsional:

1. VIO-CREATE-01: pengguna membuat laporan dengan plat kendaraan, jenis/kategori pelanggaran, lokasi/zona, deskripsi/catatan pelapor, dan bukti foto. Server mengisi pelapor, status pending, poin diterapkan 0, semester aktif, dan menghitung poin potensial berdasarkan aturan.
2. VIO-LINK-01: plat normalisasi dicocokkan dengan kendaraan. Jika ditemukan, data kendaraan dan pemilik dihubungkan; jika tidak, kendaraan/offender tetap kosong sampai petugas menganalisis. Client tidak boleh memalsukan offender_id/vehicle_id.
3. VIO-LIST-01: daftar laporan dengan pencarian dan filter status, semester, zona/lokasi, plat, pelapor/pihak terkait, rentang tanggal, dan prioritas. Paginasi dan sorting terbatas.
4. VIO-DETAIL-01: detail laporan memuat data kendaraan, pelapor, pihak terkait, lokasi, waktu, status, poin potensial/diterapkan, catatan, dan bukti. Akses hanya pelapor, pihak terkait, staff, atau admin.
5. VIO-MY-01: endpoint riwayat laporan milik pengguna, dengan pemisahan pilihan “saya laporkan” dan “saya dilaporkan”.
6. VIO-MANAGE-01: “mengelola” melalui verifikasi/penolakan; edit metadata/admin-only bila perlu. Tidak ada perubahan status langsung dari client.
7. VIO-NOTE-01: menyimpan catatan pelapor dan catatan petugas. Kolom catatan belum ada; perlu ditambahkan.
8. VIO-EVIDENCE-01: bukti direferensikan sebagai path/file; akses dibatasi dan ditampilkan lewat signed URL.

Data:

- `violation_reports`: kode, pelapor, plat, kendaraan, pihak terkait, jenis/kategori, lokasi/zona, bukti, status, poin potensial/diterapkan, prioritas, semester, penanganan, alasan penolakan, catatan.
- `vehicles`, `profiles`, bucket `violation-evidence`.
- Belum ada: kolom `reporter_note` dan `officer_note`; master kategori/poin bila dipakai.

API:

- POST `/api/violation-reports`
- GET `/api/violation-reports`
- GET `/api/violation-reports/me`
- GET `/api/violation-reports/:id`
- Optional PATCH `/api/violation-reports/:id` hanya untuk field yang diizinkan admin/staff.

Batasan dan kasus tepi:

- Plat tidak terdaftar: laporan tetap boleh dibuat; offender kosong; petugas bisa meninjau.
- Plat duplikat/kendaraan: normalisasi dan unique index pada kendaraan.
- Bukti terlalu banyak/berat: batas jumlah dan ukuran; upload gagal tidak boleh membuat laporan setengah jadi.
- Laporan tidak valid/di luar akses: 404, bukan 403, agar tidak membocorkan keberadaan.
- Laporan yang sudah diproses: tidak boleh dibuat ulang dengan efek poin ganda; verifikasi ditolak.
- Prioritas: hanya staff/admin boleh set, default false.
- Kategori/jenis: validasi terhadap daftar resmi atau konstanta backend; jangan teks bebas tanpa kendali.

Kriteria penerimaan:

- User membuat laporan dengan body berisi offender/points/priority palsu → nilai palsu tidak dipakai.
- User lain tidak bisa membaca laporan (404).
- Staff/admin bisa melihat semua dan detail lengkap.
- Bukti tidak bisa diakses publik.

Status: tabel, RLS, dan sebagian perilaku sudah ada; catatan, kategori/poin, dan beberapa pemeriksaan perlu perbaikan. Integritas insert laporan masih perlu ditambal.

---

## 9. Area 5: Verifikasi Laporan

Tujuan: memproses antrean laporan dengan keputusan yang terdokumentasi, aman terhadap konkurensi, dan berdampak pada poin/riwayat dengan benar.

Kebutuhan fungsional:

1. VER-QUEUE-01: menampilkan laporan pending untuk staff/admin, dengan filter dan detail yang cukup untuk memeriksa.
2. VER-CHECK-01: memeriksa bukti, plat, kendaraan, lokasi, dan konsistensi data. Tindakan apa pun yang memengaruhi status/poin hanya bisa staff/admin.
3. VER-APPROVE-01: setuju → status valid, poin diterapkan (0 sampai poin potensial), petugas dan waktu, catatan verifikasi. Poin diterapkan pada pihak terkait; laporan valid menjadi dasar poin/leaderboard.
4. VER-REJECT-01: tolak → status ditolak, poin diterapkan 0, alasan wajib, penjelasan/catatan, petugas dan waktu. Laporan tetap disimpan untuk audit.
5. VER-ATOMIC-01: proses satu laporan hanya sekali; dua petugas bersamaan tidak membuat dua keputusan/poin. Status sudah diproses → 409.
6. VER-ROLE-01: hanya staff/admin; user biasa 403/404.
7. VER-BOUND-01: poin diterapkan tidak boleh negatif atau melebihi potensial; alasan penolakan tidak boleh kosong.
8. VER-AUDIT-01: keputusan dan catatan tercatat; notifikasi ke terkait bila dipilih.
9. VER-RECALC-01: setelah verifikasi, hitung ulang ringkasan/poin dan status follow-up yang relevan (atau catat sebagai pekerjaan terpisah). Jangan menghitung poin dari laporan yang bukan valid.

Data:

- `violation_reports.status`, `points_applied`, `handled_by`, `handled_at`, `rejection_reason`, `rejection_explanation`.
- Kolom catatan petugas belum ada; perlu ditambahkan.
- RPC `verify_violation_report` dan `reject_violation_report` sudah ada dengan batas poin/alasan; parameter catatan petugas perlu ditambahkan/dipakai.

API:

- GET `/api/violation-reports?status=pending` (atau antrean terpisah)
- POST `/api/violation-reports/:id/verify`
- POST `/api/violation-reports/:id/reject`

Batasan dan kasus tepi:

- Laporan sudah valid/ditolak: 409.
- Petugas ganti/mati di tengah transaksi: harus aman; tidak ada poin ganda/log ganda.
- Bukti tidak lengkap: keputusan produk; saran, admin/satpam bisa menolak atau menandai butuh data tambahan.
- Poin 0: boleh? Saran: boleh untuk penilaian tanpa sanksi, tetapi tetap valid dan tercatat.
- Setelah verifikasi, laporan tidak boleh diubah status oleh client; catatan bisa diupdate bila ada proses yang jelas.

Kriteria penerimaan:

- Verify dua kali → 409; poin tidak bertambah dua kali.
- Reject tanpa alasan → ditolak.
- Verify dengan poin > potensial → ditolak.
- User biasa mencoba verify/reject → 403/404.
- Data dashboard/leaderboard cocok dengan laporan valid.

Status: RPC inti sudah ada; parameter catatan, RLS/integritas, dan endpoint harus diselesaikan.

---

## 10. Area 6: Manajemen Pelanggaran Mahasiswa

Tujuan: mengelola data mahasiswa yang terlibat pelanggaran, poin, peringkat, dan tindak lanjut dengan konsisten dan dapat diaudit.

Kebutuhan fungsional:

1. STU-LIST-01: daftar mahasiswa dengan ringkasan per semester: total poin, jumlah laporan valid, status follow-up, dan aksi tindak lanjut. Pencarian nama/NIM, filter status, sorting, dan paginasi.
2. STU-DETAIL-01: detail mahasiswa: profil, kendaraan, riwayat laporan valid, poin, peringkat, dan follow-up.
3. STU-FOLLOWUP-01: admin mengatur status follow-up (`Dalam pemantauan`, `Peringatan dikirim`, `Perlu pembinaan`, `Selesai`) dan aksi/tindakan. Upsert per mahasiswa/semester; `updated_by` dicatat.
4. STU-RECALC-01: hitung ulang follow-up berdasarkan aturan ambang poin (aturan produk). Jalankan secara eksplisit/admin atau scheduled; jangan mengubah data lintas semester tanpa batas.
5. STU-POINTS-01: poin hanya dari laporan valid; history mutasi poin bila ledger dibuat. Penurunan otomatis -10 setelah 30 hari tanpa pelanggaran bisa masuk fase berikutnya.
6. STU-LEADERBOARD-01: peringkat poin per semester; user biasa disamarkan, staff/admin lengkap. Tie-breaker: jumlah pelanggaran, lalu nama. `student_id` tidak boleh bocor ke non-staff.
7. STU-PRIVATE-01: mahasiswa hanya melihat datanya sendiri; staff/admin melihat sesuai kebutuhan operasional. Tidak ada data lain yang dieksploitasi.
8. STU-AUDIT-01: perubahan follow-up/poin manual dicatat.

Data:

- `profiles`, `vehicles`, `violation_reports`, `student_follow_ups`.
- Belum ada: `point_mutations` untuk riwayat mutasi/penurunan; `app_settings` untuk ambang/aturan; mungkin tabel kategori/poin.
- Existing: `get_semester_leaderboard` sudah ada tapi perlu perbaikan privacy dan parameter.

API:

- GET `/api/students/summary`
- GET `/api/students/:id/violations`
- GET `/api/follow-ups`
- GET `/api/follow-ups/me`
- PUT `/api/follow-ups/:studentId/:semester`
- PATCH `/api/follow-ups/:id`
- POST `/api/follow-ups/recalculate`
- GET `/api/leaderboard`
- GET `/api/me/points`
- GET `/api/me/points/mutations`

Batasan dan kasus tepi:

- Mahasiswa tanpa laporan: termasuk/di luar daftar menurut keputusan; saran, rekap hanya yang punya aktivitas atau bisa filter “semua”.
- Laporan valid tanpa poin diterapkan: tetap valid tetapi tidak menambah poin; jangan dianggap error.
- Dua verifikasi bersamaan: poin hanya sekali.
- Perubahan semester: tidak mencampur data lintas semester.
- Status follow-up enum harus valid; nilai lain ditolak.
- Peringkat: batas jumlah hasil; peringkat sebenarnya untuk mahasiswa tertentu perlu rumus (jumlah poin lebih tinggi) yang eksplisit.
- Penurunan poin: batas bawah 0; cek duplikat per periode; catat sebagai mutasi.

Kriteria penerimaan:

- Total poin mahasiswa cocok dengan jumlah laporan valid.
- User tidak bisa melihat rekap mahasiswa lain.
- Staff/admin bisa mengubah follow-up; user tidak.
- Leaderboard user anonim, staff lengkap, dan tanpa UUID bocor.
- Recalculate tidak membuat duplikat dan hanya mengubah data yang sesuai aturan.

Status: data dasar dan leaderboard sebagian ada; rekap/upsert/recalculate/ledger poin belum ada.

---

## 11. Area 7: Manajemen Kehilangan dan Penemuan Kunci

Tujuan: mencatat kunci hilang/temuan, mengelola status, mencari kecocokan, dan memproses serah terima dengan identitas serta bukti yang dapat dilacak.

Kebutuhan fungsional:

1. KEY-CREATE-01: pengguna/staff membuat laporan hilang atau temuan dengan nama/jenis kunci, deskripsi, lokasi, pos penyimpanan, data pemilik/kendaraan bila diketahui, foto, dan pelapor. Kode otomatis LST/FND; status awal sesuai jenis; `owner_id` hanya diisi bila sah (staff/admin atau proses klaim).
2. KEY-LIST-01: daftar/filter status, kriteria pencarian (nama/deskripsi/lokasi/pos/pemilik/plat), dan paginasi. Staff/admin melihat semua; user melihat laporan miliknya. Keputusan: apakah daftar kunci temuan publik.
3. KEY-DETAIL-01: detail laporan + foto + status + data serah terima/log. Akses dibatasi.
4. KEY-RETURN-01: staff/admin memproses serah terima: nama penerima, lokasi, verifikasi identitas, dan bukti terima. Status menjadi returned, waktu/petugas dicatat, dan log penanganan otomatis. Sudah ada RPC `return_key_report`.
5. KEY-CLAIM-01: user mengklaim kepemilikan kunci; admin/satpam meninjau dan menyetujui/menolak. Butuh tabel klaim dan RPC. Jika disetujui, owner_id dihubungkan.
6. KEY-UPDATE-01: staff mengubah data laporan (deskrip, lokasi, pos, foto, owner bila sah) lewat RPC/update admin; tidak ada UPDATE langsung.
7. KEY-LOG-01: log penanganan hanya staff/admin; isi aksi, pelaku, waktu.
8. KEY-MATCH-01: pencarian kecocokan bisa berbasis data yang dimasukkan; hindari menampilkan data pribadi pemilik ke umum. Kalau ada klaim, gunakan alur klaim, bukan menebak owner_id.

Data:

- `key_reports`: kode, status, nama kunci, deskripsi, lokasi, pos, pelapor, owner, nama/NIM pemilik, kendaraan/plat, foto, penerima, lokasi serah terima, waktu, petugas, verifikasi identitas, bukti terima.
- `key_handling_logs`.
- Belum ada: tabel `key_claim_requests` dan RPC klaim.
- Bucket `lost-keys` untuk foto.

API:

- POST `/api/key-reports`
- GET `/api/key-reports`
- GET `/api/key-reports/me`
- GET `/api/key-reports/:id`
- POST `/api/key-reports/:id/return`
- GET `/api/key-reports/:id/logs`
- PATCH `/api/key-reports/:id` (staff)
- POST `/api/key-reports/:id/claim`
- PATCH/POST `/api/key-claims/:id/review` (staff)

Batasan dan kasus tepi:

- Serah terima dua kali → 409; kode kunci unik.
- Penerima kosong/lokasi kosong → validasi ditolak.
- Identitas terverifikasi dan bukti terima: field boolean; keputusan apakah wajib true untuk status returned. Saran: wajib, atau minimal catatan.
- Klaim ganda/berulang: satu pending per laporan per pengguna; duplikat ditolak.
- Klaim ditolak tidak menghapus laporan; catat status dan alasan.
- Data pemilik/NIM/plat: hanya untuk yang berhak; jangan bocorkan di daftar umum.
- Foto tidak valid/terhapus: laporan tetap hidup; tampilkan placeholder.

Kriteria penerimaan:

- Return dua kali → 409.
- User tidak bisa set owner_id/return langsung.
- Staff return menghasilkan log dan status benar.
- Klaim: pending → approve/reject; approve menghubungkan owner; tidak ada duplikat pending.

Status: RPC return dan log sudah ada; klaim dan update RPC belum ada.

---

## 12. Area 8: Riwayat Laporan

Tujuan: memberi riwayat yang dapat dilacak per pengguna dan per staff, berdasarkan status, tanggal, dan informasi lain, tanpa membocorkan data.

Kebutuhan fungsional:

1. HIS-VIO-01: riwayat laporan pelanggaran milik pengguna (yang dilaporkan atau pada dirinya) dan semua untuk staff/admin.
2. HIS-KEY-01: riwayat laporan kunci milik pengguna dan semua untuk staff/admin.
3. HIS-FILTER-01: filter status, rentang tanggal, semester/jenis, dan kode laporan; paginasi; kombinasi filter harus konsisten.
4. HIS-DETAIL-01: detail tersambung dengan data verifikasi, poin, follow-up, serah terima, log, atau klaim bila relevan.
5. HIS-IMUTABLE-01: riwayat tidak dihapus oleh pengguna; data historis tetap ada. Hapus/nonaktifkan hanya sesuai kebijakan dan di-audit.
6. HIS-EXPORT-01: ekspor data untuk admin bila dibutuhkan (format CSV/JSON); akses admin-only dan dicatat.
7. HIS-COMMON-01: bentuk respons seragam; perbedaan struktur pelanggaran/kunci ditangani dengan endpoint terpisah atau wrapper yang jelas.

Data:

- `violation_reports`, `key_reports`, `key_handling_logs`, `student_follow_ups`, `point_mutations` bila ada.
- Belum ada: endpoint riwayat gabungan dan ledger poin.

API:

- GET `/api/history/violation-reports`
- GET `/api/history/key-reports`
- Optional: GET `/api/history` gabungan.

Batasan dan kasus tepi:

- Laporan yang sudah diproses tetap tampil; status menentukan label.
- Data yang dihapus fisik tidak boleh menghilang dari riwayat; gunakan nonaktifkan.
- Filter rentang tanggal memakai waktu UTC dan batas akhir yang jelas.
- Staff tidak boleh melihat data di luar RLS; aggregate riwayat tetap terlindungi.
- Ekspor tidak memuat token/rahasia; batasi ukuran/retensi.

Kriteria penerimaan:

- User hanya melihat riwayat miliknya.
- Staff melihat seluruh riwayat sesuai RLS.
- Filter status/date menghasilkan data yang cocok dengan daftar.
- Tidak ada 500 pada data kosong.

Status: belum ada endpoint riwayat khusus; data dasarnya sudah ada.

---

## 13. Area 9: Manajemen File

Tujuan: mengelola unggahan, penyimpanan, dan akses foto bukti pelanggaran serta foto laporan kunci dengan aman.

Kebutuhan fungsional:

1. FIL-UPLOAD-01: unggah foto bukti/foto kunci. Validasi tipe JPEG/PNG/WebP, batas ukuran (mis. 5 MB per file untuk bukti/kunci, 2 MB avatar), jumlah per laporan, dan path milik pengguna.
2. FIL-STORE-01: simpan di Supabase Storage dengan path aman, misalnya folder user ID, nama unik, ekstensi valid. Simpan path/reference di database, bukan biner.
3. FIL-READ-01: akses file hanya pemilik, pihak terkait, staff, atau admin. Bucket private; berikan signed URL singkat setelah otorisasi. Avatar bisa publik dengan kebijakan.
4. FIL-DELETE-01: hapus file bila relevan dan sesuai otorisasi; laporan/log tetap konsisten. Jangan mengizinkan pengguna membaca/menghapus file orang lain.
5. FIL-REPLACE-01: ganti foto bila fitur mengizinkan; lama dihapus setelah referensi baru tersimpan.
6. FIL-CLEANUP-01: bersihkan file terisolasi/orphan dan file yang tidak terujung; pantau kuota.
7. FIL-SECURITY-01: cegah path traversal, ekstensi/isi tidak cocok, nama file berbahaya, dan akses tak sah. Pertimbangkan pembersihan EXIF/privasi dan pemindaian malware bila dibutuhkan.
8. FIL-METADATA-01: metadata laporan (jumlah/urutan foto) sinkron dengan file; upload gagal tidak membuat laporan setengah jadi.

Data:

- `violation_reports.evidence_photos` (array path/reference), `key_reports.photo_url`, dan kolom photo pada klaim bila ada.
- Bucket `violation-evidence`, `lost-keys`, `avatars`.
- Policy storage perlu diperketat: sekarang evidence/lost-keys masih terbaca semua user authenticated.

API:

- POST `/api/storage/signed-upload`
- POST `/api/storage/signed-download`
- DELETE `/api/storage/object`
- Alternatif: upload langsung dari client dengan JWT user; NestJS hanya memvalidasi dan memberi signed URL baca.

Batasan dan kasus tepi:

- Tipe/ukuran salah → 400/413, tidak ada file tersimpan.
- Path lintas folder → ditolak.
- Signed URL kedaluwarsa → client minta ulang; jangan dibuat permanen.
- File dihapus tapi path tersisa → tampilkan placeholder; bersihkan.
- Laporan dihapus/nonaktifkan → keputusan retensi file.

Kriteria penerimaan:

- Upload valid berhasil dan referensi tersimpan.
- Upload invalid ditolak.
- User lain tidak bisa membaca/mengunduh file (signed URL tidak diberikan atau ditolak).
- File terhapus tidak bisa diakses setelah berlakunya.

Status: bucket dan upload policy ada; pembaca storage terlalu luas dan signed URL/authorization belum ada.

---

## 14. Area 10: Pengaturan Sistem

Tujuan: mengelola master data zona, notifikasi, catatan aktivitas, dan aturan sistem secara terkendali dan auditable.

Kebutuhan fungsional:

1. SET-ZONES-01: Admin melihat/membuat/mengubah/menonaktifkan zona parkir. Data: kode unik, nama, pos, aktif. Nonaktifkan, bukan hard delete, bila laporan lama merujuk zona. Validasi format kode dan nama.
2. SET-NOTIF-01: mengelola aturan notifikasi: event (verifikasi/penolakan, serah terima, klaim, follow-up, pengingat), channel (in-app, email, push), dan preferensi pengguna. Implementasi pesan/kirim baru; token perangkat dan status pengiriman perlu disiapkan.
3. SET-NOTIF-SELF-01: pengguna membaca/mengatur preferensi notifikasi miliknya; staff/admin bisa mengelola template/kebijakan bila diizinkan.
4. SET-LOG-01: catatan aktivitas: siapa, kapan, tindakan, entitas/ID, hasil, metadata ringan. Admin membaca; log tidak diubah/dihapus oleh pengguna biasa; retensi diatur.
5. SET-LOG-EXPORT-01: ekspor log untuk audit/admin, dicatat dan dibatasi.
6. SET-APP-01: pengaturan aplikasi: semester aktif, jumlah/interval pengurangan poin, batas waktu sanggah, ambang follow-up, dan kebijakan terkait. Admin mengubah; perubahan dicatat.
7. SET-ACCESS-01: hanya Admin mengubah zona/settings/log template; staff hanya baca bila perlu. Pengguna tidak mengubah pengaturan sistem.

Data:

- `parking_zones` sudah ada.
- Belum ada: `activity_logs`, `app_settings`, `notifications`, `device_tokens` (dan tabel status pengiriman bila perlu).
- Notifikasi bisa dimulai dari in-app dulu; email/push/WhatsApp nanti.

API:

- GET/POST/PATCH/DELETE `/api/zones` sesuai pola yang ada
- GET/PATCH `/api/admin/settings`
- GET `/api/admin/activity-logs`
- POST `/api/notifications/device-token`
- GET `/api/notifications`
- POST `/api/notifications/:id/read`

Batasan dan kasus tepi:

- Zona dipakai laporan: nonaktifkan, jangan hapus.
- Pengaturan berubah saat data lama: pastikan transisi dan audit; misalnya ambang baru tidak mengubah histori otomatis.
- Log: tidak boleh menyimpan data sensitif berlebihan; ikut kebijakan retensi.
- Notifikasi gagal kirim: status gagal/diulang; jangan dianggap sukses.
- Keadaan tanpa data: respons valid, bukan error.

Kriteria penerimaan:

- Admin mengubah zona/settings berhasil dan tercatat; user/Satpam tidak.
- Zona nonaktif tidak muncul untuk user, tapi data lama tetap ada.
- Log terlihat hanya admin/staff sesuai kebijakan.
- Notifikasi tersedia untuk pengguna yang berhak; preferensi dihormati.

Status: zona ada (seed) dan sebagian CRUD RLS; settings/log/notifikasi belum ada.

---

## 15. Perubahan Database yang Perlu Dibuat

Nomor migrasi lanjut setelah `202612010005`. Semua harus idempoten dan diuji dari database kosong.

Prioritas tinggi (P0):

1. Kolom `violation_reports.reporter_note` dan `violation_reports.officer_note` (batas panjang).
2. Perbaikan policy storage: baca `violation-evidence` dan `lost-keys` hanya untuk pemilik folder/staff; akses pihak terkait lewat signed URL backend.
3. Guard `vehicles.is_verified`: hanya staff/admin yang boleh mengubah.
4. Unique index plat kendaraan normalisasi (case/space-insensitive) setelah duplikat dibersihkan.
5. Perkuatan insert laporan: non-staff tidak boleh mengirim offender_id/vehicle_id/priority/potential_points yang dipakai; status/points diatur server; poin potensial dari aturan kategori.
6. Guard profil: nim/study_program/email (dan kolom sensitif lain) hanya admin; putuskan field yang boleh user ubah.
7. Guard insert key report: non-staff tidak boleh set owner_id/key_code; kode selalu database.
8. Cabut akses `resolve_staff_login_email` dari anon/authenticated; hanya service role; backend throttle.
9. Leaderboard: sembunyikan `student_id`/data identitas untuk non-staff; null-safe NIM.
10. Tambahkan parameter catatan petugas pada RPC verify/reject atau RPC baru; hapus signature lama bila perlu agar tidak ambigu.

Prioritas sedang (P1):

11. Tabel `violation_appeals` + RLS + RPC submit/review; efek penerimaan sanggah harus didefinisikan.
12. Tabel `key_claim_requests` + RPC claim/review; approval menghubungkan owner.
13. Tabel `point_mutations` (ledger) + RPC rekap mutasi; job/ fungsi pengurangan -10 per 30 hari tanpa pelanggaran, cek duplikat periode, batas bawah 0.
14. RPC rekap mahasiswa + upsert follow-up + recalculate; `get_my_point_summary`.
15. Tabel `activity_logs`, `app_settings`, `notifications`, `device_tokens` (notifikasi bisa bertahap).
16. RPC dashboard admin/satpam/aggregate, atau kueri service role yang terpisah dan terotorizasi.

Prioritas rendah/backlog:

17. Master `violation_types`/kategori/poin bila admin perlu mengelola.
18. Notifikasi push/email otomatis dan preferensi yang lebih lengkap.
19. Ekspor data, retensi, pemindaian malware, dan kebijakan penghapus file.

Setiap tabel/kolom baru perlu: RLS, indeks untuk filter utama, constraint, dan dokumentasi akses. Jangan menambah kolom yang tidak dipakai.

---

## 16. Kriteria Penerimaan Umum

Sebuah fitur dianggap selesai bila:

1. Semua skenario sukses dan gagal utama teruji pada backend, bukan hanya UI.
2. Guard dan RLS dites untuk anon, user, satpam, dan admin.
3. Tidak ada endpoint yang memakai service role untuk operasi yang seharusnya user-scoped.
4. Transisi status yang sama tidak menghasilkan data/poin/log ganda.
5. Error konsisten, tidak membocorkan struktur database atau kredensial.
6. Validasi batas input, file, dan filter diterapkan.
7. Build dan typecheck lolos; test unit/e2e/RLS lolos.
8. Dokumentasi endpoint dan data diperbarui.

Skenario penting yang harus ada:

- Login tanpa token, token kadaluwarsa, role kurang.
- User mencoba akses data orang lain.
- User memalsukan status/poin/offender/owner_id.
- Verifikasi ganda, serah terima ganda, klaim ganda.
- File salah tipe/ukuran/path salah.
- Dashboard dan rekap dihitung ulang cocok dengan data.
- Admin terakhir tidak bisa turun; data tidak hilang saat perubahan status.

---

## 17. Urutan Pengerjaan yang Disarankan

Fase 1 — prasyarat:

1. Auth/guard/role, endpoint login/logout/refresh/reset, throttling.
2. Perbaikan database P0 dan signed storage.
3. Manajemen file dan pengujian akses file.

Catatan platform: alur approve/reject laporan dan update poin di web admin adalah titik ujung utama backend. Mobile hanya mahasiswa dan harus memakai data hasil backend; jangan membuat alur approval poin di mobile.

Fase 2 — inti operasional:

4. Buat/detail laporan pelanggaran, filter, dan akses.
5. Verifikasi/tolak laporan dengan catatan dan poin.
6. Kunci hilang/temuan, serah terima, dan log.
7. Rekap mahasiswa dan follow-up sederhana.

Fase 3 — pendalaman:

8. Klaim kunci dan sanggah.
9. Ledger poin, pengurangan otomatis, riwayat mutasi.
10. Dashboard dan aktivitas.
11. Manajemen akun staff, pengaturan sistem, dan notifikasi (mulai in-app).

Fase 4 — kualitas:

12. Test RLS/e2e menyeluruh, audit keamanan, dokumentasi, dan CI.

Zona parkir bisa diselesaikan lebih awal karena murah dan mendukung validasi laporan.

---

## 18. Keputusan yang Masih Perlu Dikonfirmasi

1. Registrasi/login melalui Nest atau langsung Supabase? Saran: lewat Nest untuk staff login, throttling, dan konsistensi.
2. Sumber kategori/poin pelanggaran: tabel master atau konstanta backend?
3. Ambang poin dan aturan tiap status follow-up.
4. Batas waktu sanggah dan efek bila sanggah diterima (poin nol? status berubah? koreksi?).
5. Apakah user boleh melapor kunci temuan dan apakah daftar temuan publik.
6. Aturan pengurangan poin -10: rolling 30 hari atau bulan kalender; batas bawah 0; apakah reward terpisah.
7. Apakah nim/study_program/email boleh diubah pengguna biasa.
8. Notifikasi masuk MVP atau backlog; channel dan preferensi.
9. Riwayat mencakup keduanya (pelanggaran dan kunci) atau terpisah.
10. Retensi data/log/file dan kebijakan akun yang sudah tidak aktif.

---

## 19. Rujukan

- `nestjs-plan.md`: arsitektur NestJS, endpoint, migrasi database, dan checklist teknis.
- `plan.md`: rencana eksekusi dan RPC database.
- `README.md`: setup dan env.
- `supabase/migrations/202612010001_initial_schema.sql` sampai `202612010005_role_model_policy.sql`: skema, RLS, dan RPC yang sudah ada.
- `supabase/seed.sql`: data zona awal.
