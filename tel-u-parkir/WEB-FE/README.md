# Tel-U Parkir

Tel-U Parkir adalah prototipe aplikasi web untuk membantu operasional parkir Telkom University Purwokerto. Aplikasi menyediakan portal terpisah untuk Admin dan Satpam untuk mengelola laporan pelanggaran, verifikasi, serta kehilangan dan penemuan kunci.

> **Status:** Frontend menggunakan data contoh dan penyimpanan lokal. Login belum terhubung ke autentikasi server dan aplikasi belum menggunakan backend untuk menyimpan data.

## Daftar Isi

- [Anggota Tim](#anggota-tim)
- [Teknologi](#teknologi)
- [Fitur Utama](#fitur-utama)
- [Menjalankan Aplikasi](#menjalankan-aplikasi)
- [Dokumentasi Tampilan](#dokumentasi-tampilan-screenshot)
- [Catatan Prototipe](#catatan-prototipe)
- [Panduan Integrasi FE-BE](#panduan-integrasi-fe-be)

## Anggota Tim

| Nama | NIM |
| --- | --- |
| Riyan Hidayat Taufik | 103122400050 |
| Haryanto Wifakul Azmi | 103122400037 |
| Danu Warisman | 103122400041 |
| Cikal Chrestella Cora | 103122400051 |

## Teknologi

- React 19
- Vite 8
- React Router DOM 7
- Tailwind CSS 4
- Lucide React
- React Context API untuk state profil Satpam
- `localStorage` untuk data laporan dan pengelolaan kunci pada prototipe
- ESLint

## Fitur Utama

- Portal login dengan pilihan peran Admin atau Satpam.
- Alur lupa kata sandi dan pembuatan kata sandi baru untuk Satpam (simulasi frontend).
- Dashboard dan navigasi terpisah untuk Admin dan Satpam.
- Pencarian, filter, antrean, dan verifikasi laporan pelanggaran.
- Pengelolaan data pelanggaran dan poin mahasiswa.
- Pencatatan kehilangan dan penemuan kunci, termasuk verifikasi pengambilan.
- Profil Satpam, riwayat laporan, dan pengaturan Admin.
- Tampilan responsif untuk berbagai ukuran layar.

## Persyaratan

- Node.js 20.19+ atau 22.12+
- npm

## Menjalankan Aplikasi

Dari direktori root repository, jalankan:

```bash
cd WEB-FE
npm ci
npm run dev
```

Buka alamat yang ditampilkan Vite di terminal (biasanya `http://localhost:5173`). Halaman awal aplikasi tersedia di `/satpam/login`; rute `/` juga mengarah ke halaman tersebut.

Perintah lain yang tersedia:

| Perintah | Kegunaan |
| --- | --- |
| `npm run lint` | Menjalankan ESLint |
| `npm run build` | Membuat build produksi di `dist/` |
| `npm run preview` | Menjalankan preview build produksi |

## Dokumentasi Tampilan (Screenshot)

Screenshot berikut diambil dari tampilan desktop. Buka tiap bagian untuk melihat screenshot.

<details>
<summary>Login Satpam</summary>

<p><img src="docs/screenshots/login-satpam.png" alt="Halaman login Satpam" width="800"></p>

</details>

<details>
<summary>Dashboard Admin</summary>

<p><img src="docs/screenshots/dashboard-admin.png" alt="Dashboard Admin" width="800"></p>

</details>

<details>
<summary>Dashboard Satpam</summary>

<p><img src="docs/screenshots/dashboard-satpam.png" alt="Dashboard Satpam" width="800"></p>

</details>

## Catatan Prototipe

Data laporan dan pengelolaan kunci menggunakan data contoh serta `localStorage`. Sebagian state profil dikelola di frontend. Autentikasi, penyimpanan database, API backend, dan pengiriman laporan ke server belum diaktifkan; aplikasi ini belum ditujukan untuk penggunaan produksi.

## Panduan Integrasi FE-BE

Bagian ini merangkum bagian frontend yang akan memakai backend. **Endpoint di bawah adalah contoh usulan, bukan API yang sudah tersedia.** Sepakati nama endpoint dan format datanya bersama sebelum integrasi.

### Peta modul frontend

**Autentikasi dan akun**

- Rute: `/satpam/login`, `/satpam/lupa-kata-sandi`, `/satpam/buat-kata-sandi`
- Halaman: [`LoginPage.jsx`](src/pages/LoginPage.jsx), [`LupaKataSandiSatpam.jsx`](src/pages/LupaKataSandiSatpam.jsx), [`BuatKataSandiSatpam.jsx`](src/pages/BuatKataSandiSatpam.jsx)
- Kebutuhan BE: login, role Admin/Satpam, sesi/token, dan reset password.

**Laporan dan verifikasi**

- Rute: `/admin/dashboard`, `/admin/verifikasi`, `/satpam/dashboard`, `/satpam/verifikasi`
- Halaman: [`AdminDashboard.jsx`](src/pages/AdminDashboard.jsx), [`AdminAntreanVerifikasi.jsx`](src/pages/AdminAntreanVerifikasi.jsx), [`DashboardSatpam.jsx`](src/pages/DashboardSatpam.jsx), [`AntreanLaporanSatpam.jsx`](src/pages/AntreanLaporanSatpam.jsx), [`AdminDetailVerifikasi.jsx`](src/pages/AdminDetailVerifikasi.jsx), [`VerifikasiLaporan.jsx`](src/pages/VerifikasiLaporan.jsx), dan [`TolakLaporanSatpam.jsx`](src/pages/TolakLaporanSatpam.jsx)
- Kebutuhan BE: daftar dan detail laporan, filter/pencarian, keputusan verifikasi, penolakan, serta perubahan poin.

**Pelanggaran mahasiswa**

- Rute: `/admin/pelanggaran`
- Halaman: [`AdminPelanggaran.jsx`](src/pages/AdminPelanggaran.jsx)
- Kebutuhan BE: data mahasiswa, riwayat/poin pelanggaran, dan status tindak lanjut.

**Kehilangan dan penemuan kunci**

- Rute: `/satpam/kehilangan`, `/satpam/kehilangan/buat-laporan`, `/admin/kehilangan`
- Halaman: [`KehilanganSatpam.jsx`](src/pages/KehilanganSatpam.jsx), [`BuatLaporanKunciSatpam.jsx`](src/pages/BuatLaporanKunciSatpam.jsx), [`AdminKehilangan.jsx`](src/pages/AdminKehilangan.jsx)
- Kebutuhan BE: pembuatan laporan, foto, pencocokan pemilik, verifikasi identitas, dan serah terima.

**Profil**

- Rute: `/satpam/profil`, `/admin/pengaturan`
- Halaman: [`ProfilSatpam.jsx`](src/pages/ProfilSatpam.jsx), [`AdminProfilPengaturan.jsx`](src/pages/AdminProfilPengaturan.jsx)
- Kebutuhan BE: membaca dan memperbarui profil, pos, shift, serta preferensi.

Routing diatur di [`App.jsx`](src/App.jsx). Layout dan navigasi bersama berada di [`src/layouts/`](src/layouts/) dan [`src/components/`](src/components/).

### Data dan status yang digunakan

- Data laporan berada di [`reportData.js`](src/data/reportData.js). Field utamanya: `id`, `plate`, `violation`, `category`, `location`, `reportDate`, `reportTime`, `reportedBy`, `evidencePhoto`, `owner`, `nim`, `vehicle`, `status`, `potentialPoints`, dan `pointsApplied`.
- Status laporan: `pending`, `valid`, dan `rejected`.
- Data kunci berada di [`keyManagementData.js`](src/data/keyManagementData.js). Status kunci: `found`, `lost`, dan `returned`.
- Data pelanggaran dan riwayat berada di [`violationManagementData.js`](src/data/violationManagementData.js) dan [`reportHistoryData.js`](src/data/reportHistoryData.js).
- Profil dan preferensi Satpam dikelola oleh [`SatpamProfileProvider.jsx`](src/SatpamProfileProvider.jsx); saat ini state kembali ke nilai awal setelah halaman dimuat ulang.

Untuk saat ini, data laporan dan kunci menggunakan `localStorage`:

| Data | Key | Helper |
| --- | --- | --- |
| Laporan | `tel-u-parkir.reports` | `loadReports()`, `updateStoredReport()` |
| Kunci | `tel-u-parkir.key-management` | `loadKeyItems()`, `saveKeyItems()` |

### Contoh API untuk disepakati

Endpoint berikut hanya contoh pemetaan kebutuhan frontend:

- **Akun:** `POST /api/auth/login`, `GET /api/auth/me`, `POST /api/auth/password-reset`
- **Laporan:** `GET /api/reports?status=&q=&date=&page=`, `GET /api/reports/{id}`, `POST /api/reports`
- **Verifikasi:** `PATCH /api/reports/{id}/review`, `PATCH /api/reports/{id}/rejection`
- **Pelanggaran:** `GET /api/students/{nim}/violations`, `PATCH /api/students/{nim}/follow-up`
- **Kunci:** `GET /api/keys`, `POST /api/keys`, `PATCH /api/keys/{id}`, `POST /api/keys/{id}/handover`
- **Profil:** `GET /api/officers/me`, `PATCH /api/officers/me`

Pastikan response menyediakan status yang konsisten, pesan error yang jelas, dan metadata pagination untuk daftar yang menggunakannya. Untuk upload bukti, sepakati apakah API menerima `multipart/form-data` atau URL/file identifier dari layanan penyimpanan.

### Checklist integrasi

1. Sepakati skema field, tipe data, status, zona waktu, pagination, dan format error.
2. Terapkan autentikasi serta otorisasi di backend; menyembunyikan menu di frontend bukan pembatasan akses.
3. Ganti data contoh pada `src/data/` dengan API. Pertahankan format data UI atau lakukan pemetaan response di satu lapisan service.
4. Simpan foto di layanan backend dan validasi ulang file di server.
5. Setelah aksi verifikasi, penolakan, tindak lanjut, atau serah terima, perbarui data server dan muat ulang ringkasan/antrean/riwayat yang terkait.

Client Supabase tersedia di [`supabaseClient.js`](src/lib/supabaseClient.js), tetapi halaman belum menggunakannya untuk autentikasi atau penyimpanan data aktif.
