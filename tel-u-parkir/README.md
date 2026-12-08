# Tel-U Parkir - Front End Web

Tel-U Parkir adalah aplikasi web responsif untuk pengelolaan layanan parkir kampus Telkom University Purwokerto. Front end ini menyediakan portal login, alur pemulihan kata sandi, serta modul operasional untuk peran **Admin** dan **Satpam**.

> Status saat ini: implementasi UI/front end dengan data mock dan state lokal. Autentikasi, penyimpanan database, serta pemanggilan API backend belum diaktifkan.

## Teknologi

- React 19
- Vite 8
- React Router DOM 7
- Tailwind CSS 4
- Lucide React
- ESLint

## Fitur

### Portal autentikasi

- Login pilihan peran Admin atau Satpam
- Tampilkan/sembunyikan kata sandi
- Pemulihan kata sandi Satpam
- Pembuatan dan konfirmasi kata sandi baru
- Validasi minimal 8 karakter dengan kombinasi huruf dan angka
- Halaman konfirmasi kata sandi berhasil diperbarui

### Portal Admin

- Dashboard admin
- Manajemen pelanggaran
- Antrean verifikasi laporan
- Detail dan penolakan laporan
- Pengelolaan kehilangan dan penemuan kunci
- Profil dan pengaturan admin

### Portal Satpam

- Dashboard satpam
- Antrean dan verifikasi laporan
- Penolakan laporan
- Kehilangan dan penemuan kunci
- Pembuatan laporan kunci
- Profil satpam
- Riwayat laporan

## Persyaratan

- Node.js 20.19+ atau 22.12+
- npm

Versi Node.js yang lebih lama mungkin tidak kompatibel dengan Vite 8.

## Instalasi

Masuk ke direktori proyek frontend:

```bash
cd tel-u-parkir
npm install
```

Untuk instalasi reproduktif berdasarkan `package-lock.json`:

```bash
npm ci
```

## Menjalankan Aplikasi

```bash
npm run dev
```

Secara default, Vite membuka aplikasi di alamat yang ditampilkan pada terminal, biasanya:

- `http://localhost:5173`

### Rute awal

Buka URL berikut untuk masuk melalui portal login:

- `http://localhost:5173/satpam/login`

Rute `/` akan otomatis diarahkan ke halaman login Satpam.

## Skrip npm

| Perintah | Fungsi |
| --- | --- |
| `npm run dev` | Menjalankan server pengembangan Vite |
| `npm run build` | Membuat bundle produksi ke direktori `dist` |
| `npm run preview` | Menjalankan hasil build produksi secara lokal |
| `npm run lint` | Menjalankan pemeriksaan ESLint |

## Rute Utama

| Rute | Halaman |
| --- | --- |
| `/satpam/login` | Login Admin/Satpam |
| `/satpam/lupa-kata-sandi` | Pemulihan kata sandi |
| `/satpam/buat-kata-sandi` | Pembuatan kata sandi baru |
| `/satpam/kata-sandi-berhasil` | Konfirmasi kata sandi berhasil |
| `/satpam/dashboard` | Dashboard Satpam |
| `/satpam/verifikasi` | Antrean laporan Satpam |
| `/satpam/verifikasi/:reportId` | Detail/verifikasi laporan |
| `/satpam/kehilangan` | Kehilangan kunci |
| `/satpam/kehilangan/buat-laporan` | Buat laporan kunci |
| `/satpam/profil` | Profil Satpam |
| `/satpam/riwayat` | Riwayat laporan |
| `/admin/dashboard` | Dashboard Admin |
| `/admin/pelanggaran` | Manajemen pelanggaran |
| `/admin/verifikasi` | Antrean verifikasi Admin |
| `/admin/verifikasi/:reportId` | Detail laporan Admin |
| `/admin/kehilangan` | Pengelolaan kehilangan kunci |
| `/admin/pengaturan` | Profil dan pengaturan Admin |

Rute yang tidak dikenali akan diarahkan ke `/satpam/login`.

## Struktur Direktori

```text
tel-u-parkir/
├── public/                 # Aset publik
├── src/
│   ├── assets/             # Gambar dan aset React
│   ├── components/         # Komponen bersama dan komponen UI
│   ├── data/               # Data mock untuk dashboard dan laporan
│   ├── layouts/            # Layout Admin dan Satpam
│   ├── pages/              # Halaman berdasarkan rute aplikasi
│   ├── App.jsx             # Konfigurasi router
│   ├── main.jsx            # Entry point React
│   ├── index.css           # Style global dan tema Tailwind
│   └── SatpamProfile*.jsx  # State profil Satpam
├── index.html
├── package.json
├── vite.config.js
└── README.md
```

## Styling

- Tailwind CSS 4 diintegrasikan melalui plugin Vite.
- Style global berada di `src/index.css`.
- Komponen menggunakan utility class Tailwind secara langsung di JSX.
- Warna utama, latar, border, dan font disimpan sebagai custom property CSS di `src/index.css`.
- Ikon menggunakan paket `lucide-react`.

Warna utama yang digunakan pada UI:

```css
--color-primary-red: #BE1E2D;
--color-dark-red: #A51020;
--color-page-bg: #FAF8F7;
--color-text-main: #242424;
--color-text-muted: #8A7774;
```

## Data dan Integrasi

Saat ini sebagian besar data bersumber dari:

- `src/data/keyManagementData.js`
- `src/data/reportData.js`
- `src/data/reportHistoryData.js`
- `src/data/violationManagementData.js`

Data profil Satpam dikelola oleh `SatpamProfileProvider` melalui React Context. Data tersebut hanya bertahan selama sesi aplikasi dan akan kembali ke nilai awal ketika halaman di-refresh.

Untuk integrasi backend selanjutnya, pertimbangkan:

- Menambahkan client HTTP, misalnya Fetch API atau Axios
- Menyimpan konfigurasi API pada environment variable Vite
- Menambahkan autentikasi dan penyimpanan token
- Mengganti data mock pada `src/data` dan state lokal dengan respons API
- Menambahkan route guard untuk membatasi akses berdasarkan peran

Contoh naming environment variable Vite:

```env
VITE_API_BASE_URL=https://api.example.com
```

Environment variable hanya dapat diakses pada client melalui prefix `VITE_` dan tidak boleh digunakan untuk menyimpan secret rahasia.

## Build Produksi

```bash
npm run lint
npm run build
npm run preview
```

Build produksi akan dibuat pada direktori `dist/`. Pastikan server hosting mendukung fallback ke `index.html` untuk React Router saat memproses rute langsung.

## Konvensi Pengembangan

- Gunakan komponen React berbasis function dan hooks
- Letakkan halaman pada `src/pages`
- Letakkan komponen reusable pada `src/components`
- Letakkan layout bersama pada `src/layouts`
- Tambahkan rute baru melalui `src/App.jsx`
- Gunakan Tailwind untuk layout dan utility styling
- Gunakan state lokal untuk prototipe dan Context untuk state lintas komponen
- Hindari menambahkan secret atau kredensial ke source code
- Jalankan lint dan build sebelum membuat pull request
