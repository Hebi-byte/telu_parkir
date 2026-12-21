# Dokumentasi Teknis Front End Tel-U Parkir

Dokumen ini menjelaskan implementasi front end **Tel-U Parkir** untuk keperluan presentasi dan penilaian dosen. Dokumen membahas tujuan sistem, pembagian peran, alur fitur, struktur kode, variabel utama, fungsi, penyimpanan data, dan batasan implementasi saat ini.

Dokumen operasional/instalasi tetap tersedia pada [README.md](README.md).

## 1. Gambaran Sistem

Tel-U Parkir merupakan prototipe aplikasi web pengelolaan parkir kampus. Sistem membagi pengguna menjadi dua peran utama:

1. **Admin** — mengawasi proses operasional, memverifikasi laporan pelanggaran, mengelola pelanggaran mahasiswa, dan mengelola proses kunci hilang/temuan.
2. **Satpam** — melihat dashboard operasional, memeriksa laporan parkir, membuat laporan kehilangan atau penemuan kunci, dan mengelola profil akun.

Setiap pengguna berinteraksi melalui antarmuka berbasis React. Pada tahap prototipe ini, seluruh data menggunakan data contoh atau browser `localStorage`. Belum ada koneksi database atau API autentikasi nyata.

## 2. Teknologi dan Perannya

| Teknologi | Peran |
| --- | --- |
| React 19 | Membuat komponen antarmuka dan mengelola state |
| Vite 8 | Server pengembangan dan proses build |
| React Router DOM 7 | Pengaturan navigasi dan parameter rute |
| Tailwind CSS 4 | Styling responsif melalui utility class |
| Lucide React | Penyedia ikon |
| Context API | Penyimpanan profil Satpam lintas komponen |
| Browser `localStorage` | Penyimpanan sementara laporan dan data kunci |
| ESLint | Pemeriksaan kualitas kode |

## 3. Pembagian Peran Pengguna

### 3.1 Admin

Admin memiliki portal dengan sidebar khusus dan akses ke modul berikut:

| Modul | Tujuan |
| --- | --- |
| Dashboard Admin | Menampilkan ringkasan laporan, laporan menunggu verifikasi, dan aktivitas terbaru |
| Manajemen Pelanggaran | Melihat peringkat poin mahasiswa, mencari mahasiswa, dan mencatat tindak lanjut |
| Antrean Verifikasi | Melihat, mencari, memfilter, menyetujui, atau menolak laporan pelanggaran |
| Detail Verifikasi | Memeriksa bukti foto, mengklasifikasikan pelanggaran, menambahkan catatan, dan menentukan status |
| Kehilangan dan Penemuan Kunci | Mencatat kunci ditemukan, mencocokkan pemilik, memverifikasi pengambilan, dan mencatat pengembalian |
| Profil dan Pengaturan | Mengelola informasi operasional, zona parkir, notifikasi, kata sandi, dan keluar akun |

Alur utama Admin:

```text
Login sebagai Admin
  -> Dashboard Admin
  -> Antrean Verifikasi
  -> Pilih laporan
  -> Periksa bukti dan data kendaraan
  -> Setujui atau tolak laporan
  -> Status tersimpan pada localStorage
```

### 3.2 Satpam

Satpam memiliki sidebar khusus dan akses ke modul berikut:

| Modul | Tujuan |
| --- | --- |
| Login | Memilih peran Satpam atau Admin dan memasukkan identitas |
| Pemulihan Kata Sandi | Memvalidasi ID Satpam lalu membuka formulir kata sandi baru |
| Dashboard Satpam | Melihat laporan hari ini, jumlah terverifikasi, dan daftar laporan |
| Antrean Verifikasi | Melihat dan memfilter laporan berdasarkan status |
| Verifikasi Laporan | Memeriksa bukti, memilih kategori pelanggaran, mencatat pemeriksaan, dan memverifikasi |
| Kehilangan Kunci | Membuka pilihan pembuatan laporan kehilangan atau penemuan kunci |
| Riwayat Laporan | Melihat laporan lama berdasarkan status, tanggal, dan jenis pelanggaran |
| Profil Satpam | Mengubah data profil, pos, shift, notifikasi, dan membuka pengaturan akun |

Alur utama Satpam:

```text
Login sebagai Satpam
  -> Dashboard
  -> Pilih laporan pada antrean
  -> Periksa bukti dan data kendaraan
  -> Lengkapi pemeriksaan
  -> Setujui atau tolak laporan
  -> Lihat hasil pada riwayat
```

Alur pemulihan kata sandi:

```text
Login
  -> Lupa Kata Sandi
  -> Masukkan ID Satpam
  -> Buat Kata Sandi Baru
  -> Validasi kata sandi
  -> Tampilkan halaman berhasil
```

## 4. Routing dan Navigasi

Konfigurasi routing berada pada `src/App.jsx`.

### 4.1 Komponen Routing

- `ComingSoonPage()` menampilkan halaman sementara untuk rute yang belum tersedia.
- `App()` menginisialisasi `BrowserRouter`, `SatpamProfileProvider`, dan daftar `Routes`.

### 4.2 Rute Utama

| Rute | Komponen |
| --- | --- |
| `/satpam/login` | `LoginPage` |
| `/satpam/lupa-kata-sandi` | `LupaKataSandiSatpam` |
| `/satpam/buat-kata-sandi` | `BuatKataSandiSatpam` |
| `/satpam/kata-sandi-berhasil` | `KataSandiBerhasilSatpam` |
| `/satpam/dashboard` | `DashboardSatpam` |
| `/satpam/verifikasi` | `AntreanLaporanSatpam` |
| `/satpam/verifikasi/:reportId` | `VerifikasiLaporan` |
| `/satpam/verifikasi/:reportId/tolak` | `TolakLaporanSatpam` |
| `/satpam/kehilangan` | `KehilanganSatpam` |
| `/satpam/kehilangan/buat-laporan` | `BuatLaporanKunciSatpam` |
| `/satpam/profil` | `ProfilSatpam` |
| `/satpam/riwayat` | `RiwayatLaporanSatpam` |
| `/admin/dashboard` | `AdminDashboard` |
| `/admin/pelanggaran` | `AdminPelanggaran` |
| `/admin/verifikasi` | `AdminAntreanVerifikasi` |
| `/admin/verifikasi/:reportId` | `AdminDetailVerifikasi` |
| `/admin/verifikasi/:reportId/tolak` | `TolakLaporanSatpam` |
| `/admin/kehilangan` | `AdminKehilangan` |
| `/admin/pengaturan` | `AdminProfilPengaturan` |

Rute `/` diarahkan ke `/satpam/login`. Rute yang tidak dikenal juga diarahkan ke halaman login.

## 5. Struktur Folder

```text
src/
├── App.jsx                    # Routing utama
├── main.jsx                   # Entry point React
├── index.css                  # Variabel dan style global
├── SatpamProfileContext.js    # Context profil Satpam
├── SatpamProfileProvider.jsx  # Penyedia state profil Satpam
├── components/                # Komponen reusable
├── layouts/                   # Layout sidebar untuk Admin dan Satpam
├── pages/                     # Komponen halaman berdasarkan fitur
└── data/                      # Data mock dan fungsi localStorage
```

## 6. Komponen Bersama

### 6.1 Layout

- `SatpamLayout` menentukan judul halaman, breadcrumb, sidebar, topbar, konten, dan footer untuk seluruh halaman Satpam.
- `AdminLayout` menjalankan fungsi yang sama untuk halaman Admin.
- Variabel `mobileOpen` mengatur apakah sidebar terbuka pada layar kecil.
- `useLocation()` membaca URL aktif untuk menentukan judul halaman dan breadcrumb.

### 6.2 Sidebar dan Topbar

- `Sidebar` berisi navigasi portal Satpam.
- `AdminSidebar` berisi navigasi portal Admin.
- `Topbar` menampilkan judul, breadcrumb, notifikasi, dan menu profil Satpam.
- `AdminTopbar` menyediakan fungsi serupa untuk Admin, termasuk konfirmasi logout.

### 6.3 Komponen UI

- `StatusBadge` menampilkan status dengan warna dan ikon berbeda.
- `Footer` menampilkan informasi footer.
- `AuthBrandPanel` menampilkan panel visual pada halaman autentikasi.

## 7. Variabel dan State Penting

### 7.1 State pada Login

Pada `LoginPage.jsx`:

| Variabel | Fungsi |
| --- | --- |
| `role` | Menentukan peran `satpam` atau `admin` |
| `identity` | Menyimpan ID pengguna dari input |
| `password` | Menyimpan kata sandi |
| `remember` | Menyimpan pilihan Ingat Saya |
| `showPassword` | Mengubah input menjadi teks atau password |
| `message` | Menampilkan pesan bahwa backend belum diaktifkan |
| `roleContent` | Menyediakan teks yang berubah sesuai peran |

Fungsi `selectRole()` mengganti peran dan membersihkan pesan. Fungsi `handleSubmit()` menangani submit form tetapi belum melakukan autentikasi nyata.

### 7.2 State pada Pemulihan Kata Sandi

Pada `LupaKataSandiSatpam.jsx`:

- `identity` menyimpan ID Satpam.
- `feedback` menyimpan pesan validasi.
- `handleSubmit()` memastikan ID tidak kosong lalu membuka halaman pembuatan kata sandi.

Pada `BuatKataSandiSatpam.jsx`:

| Variabel | Fungsi |
| --- | --- |
| `identity` | ID Satpam yang diteruskan lewat `location.state` |
| `password` | Kata sandi baru |
| `confirmation` | Konfirmasi kata sandi |
| `showPassword` | Mengontrol visibilitas kata sandi |
| `showConfirmation` | Mengontrol visibilitas konfirmasi |
| `feedback` | Menyimpan pesan kesalahan |

`handleSubmit()` melakukan validasi:

1. Semua data wajib terisi.
2. Kata sandi minimal 8 karakter.
3. Kata sandi mengandung huruf.
4. Kata sandi mengandung angka.
5. Kata sandi sama dengan konfirmasi.

### 7.3 State pada Dashboard Satpam

Pada `DashboardSatpam.jsx`:

| Variabel | Fungsi |
| --- | --- |
| `reports` | Daftar laporan gabungan antara data awal dan status yang tersimpan |
| `dateFilter` | Memilih hari ini, kemarin, atau seluruh tanggal |
| `statusFilter` | Memfilter status laporan |
| `search` | Pencarian plat, NIM, atau ID |
| `filters` | Filter jenis pelanggaran dan prioritas |
| `draftFilters` | Penyimpanan filter sementara pada modal |
| `selectedReport` | Menyimpan laporan yang dipilih untuk detail |
| `currentPage` | Nomor halaman daftar |

Fungsi `openFilters()`, `applyFilters()`, dan `resetFilters()` mengatur modal filter.

### 7.4 State pada Verifikasi Laporan

Pada `VerifikasiLaporan.jsx`:

| Variabel | Fungsi |
| --- | --- |
| `reportId` | ID laporan dari parameter URL |
| `isAdmin` | Menentukan apakah verifikasi dilakukan dari portal Admin |
| `report` | Objek laporan yang sedang diperiksa |
| `selectedCategoryId` | Jenis pelanggaran yang dipilih |
| `checks` | Status pemeriksaan foto, plat, lokasi, dan duplikasi |
| `officerNotes` | Catatan petugas |
| `decision` | Keputusan hasil verifikasi |
| `confirmationOpen` | Mengontrol modal konfirmasi |
| `toast` | Pesan singkat setelah tindakan berhasil |

Fungsi `toggleCheck()` mengubah status checklist. Fungsi `confirmVerification()` menyimpan status `valid`, kategori pelanggaran, dan poin ke `localStorage`.

### 7.5 State pada Pengelolaan Kunci

Pada `AdminKehilangan.jsx`:

| Variabel | Fungsi |
| --- | --- |
| `items` | Daftar kunci ditemukan, hilang, atau dikembalikan |
| `search` | Pencarian kunci, pemilik, lokasi, atau ID |
| `statusTab` | Memilih semua, ditemukan, hilang, atau dikembalikan |
| `locationFilter` | Memfilter lokasi parkiran |
| `foundForm` | Data kunci yang baru ditemukan |
| `pickupItem` | Kunci yang diproses pengambilannya |
| `pickupChecks` | Checklist identitas dan bukti pengambilan |
| `pickupForm` | Nama penerima, jenis identitas, nomor identitas, dan catatan |
| `matchItem` | Laporan kunci hilang yang akan dicocokkan |

Fungsi penting meliputi:

- `saveFoundKey()` menambahkan kunci ditemukan.
- `openPickup()` membuka proses verifikasi pengambilan.
- `completeHandover()` mengubah status kunci menjadi `returned`.
- `directOwnerToPost()` mencocokkan laporan hilang dengan kunci ditemukan.
- `persistItems()` menyimpan perubahan ke `localStorage`.

### 7.6 State pada Manajemen Pelanggaran

Pada `AdminPelanggaran.jsx`:

| Variabel | Fungsi |
| --- | --- |
| `semester` | Semester yang ditampilkan |
| `search` | Pencarian nama atau NIM |
| `activeTab` | Memilih ranking atau tindak lanjut |
| `sortOrder` | Urutan berdasarkan poin atau nama |
| `selectedStudent` | Mahasiswa yang sedang dibuka |
| `followUpStatusesByNim` | Status tindak lanjut per mahasiswa |
| `feedback` | Pesan hasil aksi |

Fungsi `saveFollowUp()` menyimpan status pembinaan atau pemantauan. Fungsi `rankedStudents` menghitung urutan mahasiswa berdasarkan total poin.

### 7.7 Context Profil Satpam

`SatpamProfileProvider.jsx` menyediakan:

| Variabel | Nilai Awal | Fungsi |
| --- | --- | --- |
| `profile` | Nama, email, telepon, pos, dan shift | Menyimpan profil aktif Satpam |
| `setProfile` | Fungsi React | Mengubah profil |
| `notificationsEnabled` | `true` | Mengatur notifikasi |
| `setNotificationsEnabled` | Fungsi React | Mengubah status notifikasi |

State Context tidak disimpan permanen. Ketika browser di-refresh, data akan kembali ke nilai awal.

## 8. Data Mock

### 8.1 `reportData.js`

File ini menjadi sumber utama data laporan.

- `createReport()` membuat objek laporan dari parameter `details`.
- `pendingReports` berisi laporan menunggu verifikasi.
- `verifiedReports` berisi laporan yang disetujui.
- `rejectedReports` berisi laporan yang ditolak.
- `initialReports` menggabungkan ketiganya.
- `loadReports()` membaca data dari `localStorage`.
- `ensureStoredReport()` menambah laporan jika ID belum ada.
- `updateStoredReport()` memperbarui satu laporan berdasarkan ID.

Data laporan disimpan pada key:

```text
tel-u-parkir.reports
```

Contoh field laporan:

```text
id, plate, violation, category, location, zone,
reportDate, reportTime, reportedBy, reporterNote,
officerNote, evidencePhoto, owner, nim, vehicle,
vehicleColor, status, potentialPoints, pointsApplied
```

Status laporan menggunakan nilai:

- `pending` — menunggu verifikasi
- `valid` — disetujui
- `rejected` — ditolak

### 8.2 `keyManagementData.js`

File ini menyimpan data kunci dalam tiga kelompok:

- `foundKeys` — kunci yang ditemukan
- `lostKeys` — kunci yang dilaporkan hilang
- `returnedKeys` — kunci yang telah dikembalikan

Fungsi tersedia:

- `loadKeyItems()` membaca data kunci.
- `saveKeyItems()` menyimpan seluruh daftar kunci.

Data kunci disimpan pada key:

```text
tel-u-parkir.key-management
```

### 8.3 Data pelanggaran dan riwayat

File lain pada `src/data/` menyediakan data tambahan:

- `violationManagementData.js` — data mahasiswa, semester, poin, dan status tindak lanjut.
- `reportHistoryData.js` — data riwayat laporan.

## 9. Fungsi Utama per Fitur

### 9.1 Login dan pemulihan akun

| Fungsi | Kegunaan |
| --- | --- |
| `selectRole()` | Memilih Admin atau Satpam |
| `handleSubmit()` | Memproses submit login atau reset kata sandi |
| `clearFeedback()` | Menghapus pesan validasi |
| `handleSubmit()` pada `BuatKataSandiSatpam` | Memvalidasi dan menyimpan kata sandi pada simulasi |

### 9.2 Verifikasi pelanggaran

| Fungsi | Kegunaan |
| --- | --- |
| `loadReports()` | Membaca laporan dari data awal atau localStorage |
| `updateStoredReport()` | Mengubah status dan poin laporan |
| `toggleCheck()` | Mengubah status checklist bukti |
| `confirmVerification()` | Menyetujui laporan |
| `confirmRejection()` | Menolak laporan beserta alasan |

### 9.3 Dashboard dan filter

| Fungsi | Kegunaan |
| --- | --- |
| `openFilters()` | Menyalin filter aktif ke draft filter |
| `applyFilters()` | Menerapkan filter |
| `resetFilters()` | Mengosongkan seluruh filter |
| `useMemo()` | Menghitung daftar, jumlah, ranking, atau pagination secara efisien |

### 9.4 Laporan kunci

| Fungsi | Kegunaan |
| --- | --- |
| `handlePhotoChange()` | Memvalidasi dan membuat preview foto |
| `removePhoto()` | Menghapus foto serta object URL |
| `handleSubmit()` | Memvalidasi form laporan kunci |
| `confirmSubmission()` | Menyimpan laporan dalam state simulasi |
| `saveFoundKey()` | Menambah kunci ditemukan |
| `completeHandover()` | Menandai kunci telah dikembalikan |

## 10. Validasi dan Keamanan Front End

Validasi yang tersedia saat ini:

- Login membedakan teks UI untuk Admin dan Satpam.
- Pemulihan kata sandi memerlukan ID Satpam.
- Kata sandi baru harus minimal 8 karakter dan memuat huruf serta angka.
- Foto laporan kunci harus JPG atau PNG.
- Ukuran foto maksimal 5 MB.
- Nomor WhatsApp harus berisi 8–15 digit.
- Penolakan laporan memerlukan alasan dan penjelasan.
- Pengambilan kunci memerlukan checklist verifikasi identitas.

Catatan penting:

- Validasi belum menjadi pengganti autentikasi backend.
- ID dan kata sandi belum dicek ke database.
- `localStorage` dapat diubah oleh pengguna dan bukan penyimpanan aman.
- Tidak ada JWT, session server, role guard, enkripsi, atau kontrol akses backend.
- Sistem belum seharusnya digunakan sebagai aplikasi produksi.

## 11. Penyimpanan dan Siklus Data

Alur penyimpanan laporan saat ini:

```text
Data awal pada reportData.js
  -> Dibaca oleh loadReports()
  -> Disimpan ke localStorage
  -> Diubah melalui updateStoredReport()
  -> Dibaca ulang oleh halaman dashboard dan verifikasi
```

Alur penyimpanan kunci:

```text
Data awal pada keyManagementData.js
  -> Dibaca oleh loadKeyItems()
  -> Diubah melalui state React
  -> Disimpan oleh saveKeyItems()
  -> Dibaca ulang pada halaman Admin Kehilangan
```

## 12. Styling dan Responsivitas

- `src/index.css` mendefinisikan variabel warna global.
- Tailwind CSS digunakan langsung pada atribut `className` komponen.
- Prefix `sm:`, `md:`, `lg:`, dan `xl:` digunakan untuk breakpoint responsif.
- Grid layout berubah berdasarkan ukuran layar.
- Sidebar mobile dikontrol oleh tombol topbar.
- Modal menggunakan `fixed`, `z-index`, dan penutup ketika area luar diklik.

## 13. Batasan Implementasi Saat Ini

Fitur yang masih bersifat prototipe:

- Login tidak melakukan autentikasi ke server.
- Pemulihan kata sandi tidak mengirim permintaan reset ke backend.
- Pembuatan kata sandi tidak disimpan sebagai akun permanen.
- Pembuatan laporan kunci hanya menampilkan pesan simulasi.
- Beberapa dashboard menggunakan angka dan aktivitas statis.
- Data pelanggaran dan kunci dapat di-reset melalui penghapusan `localStorage`.
- Belum ada upload foto ke server.
- Belum ada integrasi kamera atau pemindai gerbang.
- Belum ada pengiriman notifikasi atau WhatsApp.

## 14. Contoh Alur Pengujian untuk Presentasi

### Skenario Admin

1. Buka `/admin/dashboard`.
2. Buka **Antrean Verifikasi**.
3. Pilih laporan `RPT-8824`.
4. Pilih klasifikasi pelanggaran.
5. Centang pemeriksaan bukti.
6. Klik setujui.
7. Buka halaman antrean kembali dan pastikan status laporan berubah.

### Skenario Satpam

1. Buka `/satpam/login`.
2. Pilih role Satpam.
3. Buka dashboard dan pilih laporan.
4. Centang bukti dan verifikasi laporan.
5. Buka riwayat untuk melihat perubahan status.

### Skenario Pemulihan Kata Sandi

1. Buka halaman lupa kata sandi.
2. Kosongkan ID, lalu periksa pesan validasi.
3. Masukkan ID Satpam.
4. Masukkan kata sandi yang tidak memenuhi syarat.
5. Masukkan kata sandi yang valid dan konfirmasi yang sama.
6. Periksa halaman keberhasilan.

### Skenario Kehilangan Kunci

1. Buka `/satpam/kehilangan`.
2. Klik buat laporan kunci.
3. Pilih jenis kehilangan atau penemuan.
4. Isi detail wajib.
5. Unggah foto JPG/PNG berukuran maksimal 5 MB.
6. Konfirmasi pengiriman.
7. Periksa pesan laporan dicatat dalam simulasi.

## 15. Kesimpulan

Front end Tel-U Parkir telah memiliki pembagian yang jelas antara portal Admin dan Satpam. Implementasi mencakup routing, dashboard, pencarian, filter, pagination, verifikasi laporan, pengelolaan pelanggaran, pengelolaan kunci, pemulihan kata sandi, serta penyimpanan sementara menggunakan `localStorage`.

Komponen diorganisasikan dalam folder `pages`, `components`, `layouts`, dan `data`. State dikelola menggunakan React Hook dan Context API. Pada tahap berikutnya, sistem dapat dikembangkan dengan backend autentikasi, database, API REST, upload file, notifikasi, dan kontrol hak akses berbasis role.
