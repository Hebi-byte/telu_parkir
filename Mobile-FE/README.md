# Tel-U Parkir

Aplikasi mobile Flutter untuk membantu mahasiswa Telkom University mengakses layanan parkir kampus. Versi saat ini berisi **prototype UI interaktif** untuk alur mahasiswa; data dan sebagian aksi masih berupa data lokal/demo.

## Status implementasi

- Splash screen dengan dua aset pembuka.
- Login mahasiswa dengan validasi email sederhana dan kata sandi minimal 6 karakter.
- Navigasi utama menggunakan 5 menu: Dashboard, Leaderboard, Report, Kehilangan, dan Profile.
- Dashboard berisi ringkasan mahasiswa, poin pelanggaran, kendaraan, riwayat pelanggaran, leaderboard, dan informasi kunci.
- Report berisi form demo untuk melaporkan parkir liar.
- Kehilangan berisi pencarian/filter informasi kunci ditemukan dan kunci hilang, detail item, serta form laporan kehilangan.
- Profile berisi data profil, kendaraan, riwayat poin, preferensi notifikasi, dan menu layanan.
- Belum ada backend, autentikasi sungguhan, database, upload foto, push notification, atau integrasi kamera.

> Jangan menganggap data yang terlihat di layar sebagai data produksi. Nama, NIM, plat nomor, poin, tanggal, dan daftar laporan saat ini ditulis langsung di source code sebagai fixture/demo.

## Persyaratan

- Flutter SDK yang mendukung Dart SDK `^3.13.3`.
- Android Studio atau emulator/perangkat Android untuk target Android.
- Chrome untuk menjalankan target web.
- Dependensi Flutter dari `pubspec.yaml`.

## Menjalankan aplikasi

Dari folder proyek:

```bash
flutter pub get
flutter run
```

Untuk memilih device:

```bash
flutter devices
flutter run -d <device-id>
```

Contoh target yang umum:

```bash
flutter run -d chrome
flutter run -d emulator-5554
```

Validasi source code:

```bash
flutter analyze
flutter test
```

Proyek belum memiliki test otomatis sendiri. `flutter test` tetap dijalankan untuk memastikan tidak ada test bawaan yang gagal.

## Struktur proyek

```text
lib/
├── main.dart                         # Entry point, tema, dan splash screen
├── components/
│   ├── app_header.dart               # Header bersama di halaman utama
│   ├── bottom_nav.dart               # Navigasi bawah 5 menu
│   └── dashboard_card.dart            # Card, heading, pill, dan konstanta warna
└── section/
    ├── Login.dart                     # Form login prototype
    ├── main_navigation.dart           # IndexedStack dan routing antar-menu
    └── Mahasiswa/
        ├── dashboard_mahasiswa_section.dart
        ├── leaderboard_section.dart
        ├── report_section.dart
        ├── lost_key_section.dart
        └── profile_section.dart

assets/login/                          # Aset splash screen
android/                               # Konfigurasi target Android
web/                                   # Konfigurasi target Web
pubspec.yaml                           # SDK, dependency, dan daftar asset
analysis_options.yaml                  # Aturan lint Dart/Flutter
```

## Alur aplikasi

1. `main()` menjalankan `TelUParkirApp`.
2. `AppOpening` menampilkan `buka_app_1.png`, lalu `buka_app_2.png`.
3. Setelah sekitar 3,4 detik, aplikasi berpindah ke `LoginScreen`.
4. Tombol **Masuk** hanya menjalankan validasi lokal lalu mengganti halaman ke `MainNavigation`. Belum ada request login ke server.
5. `MainNavigation` menyimpan `selectedIndex` dan menampilkan halaman dengan `IndexedStack`, sehingga state tiap menu tetap dipertahankan selama aplikasi berjalan.
6. Dashboard dapat mengubah menu aktif melalui callback `onNavigate`.

## Panduan pengembangan

### Menambah atau mengubah halaman

- Letakkan halaman mahasiswa baru di `lib/section/Mahasiswa/`.
- Tambahkan import dan widget halaman tersebut ke daftar `children` di `lib/section/main_navigation.dart`.
- Jika halaman harus menjadi menu bawah, tambahkan item di `AppBottomNav.items` dan pastikan index-nya konsisten dengan `MainNavigation`.
- Gunakan `AppHeader`, `WhiteCard`, `SectionHeading`, dan `SmallPill` agar tampilan tetap konsisten.

### Mengubah data demo

Data demo biasanya berada di dalam file halaman masing-masing, misalnya:

- Dashboard: teks profil, kendaraan, poin, dan pelanggaran di `dashboard_mahasiswa_section.dart`.
- Leaderboard: daftar peringkat di method `_rankingRows()`.
- Report: nilai awal controller, opsi pelanggaran, dan lokasi di `report_section.dart`.
- Kehilangan: daftar `foundItems` dan `lostItems` di `lost_key_section.dart`.
- Profile: data profil, kendaraan, dan riwayat poin di `profile_section.dart`.

Saat backend mulai dibuat, pindahkan data tersebut ke model/repository/API. Jangan menambahkan request HTTP langsung ke widget jika bisa dihindari; widget sebaiknya hanya mengelola state tampilan dan memanggil service.

### Menambahkan backend/authentikasi

Urutan pekerjaan yang disarankan:

1. Tentukan kontrak API dan model data: user, vehicle, violation/report, leaderboard, serta lost/found item.
2. Tambahkan layer service/repository untuk request API.
3. Ganti validasi login lokal di `_LoginScreenState._login()` dengan proses autentikasi dan penyimpanan token yang aman.
4. Tambahkan state loading, error, retry, dan empty state pada setiap halaman.
5. Ganti fixture lokal secara bertahap; jangan menghapus fallback demo sebelum API sudah tersedia dan diuji.
6. Tambahkan test untuk validator, parsing model, service, dan alur submit laporan.

### Menambahkan kamera atau upload foto

`ReportSection` saat ini menampilkan gambar parkir yang digambar dengan `_ParkingPainter`; itu bukan foto dari kamera. Jika fitur nyata ditambahkan:

- gunakan package kamera/image picker yang disetujui proyek;
- minta permission Android/iOS;
- kompres dan validasi ukuran/format file;
- tampilkan progress upload dan error yang dapat dicoba ulang;
- jangan menyimpan atau mencetak token maupun data pribadi di log.

## Konvensi kode

- Gunakan `dart format` sebelum commit.
- Jalankan `flutter analyze` setelah perubahan.
- Gunakan `const` jika widget/nilai memang immutable.
- Dispose setiap `TextEditingController` yang dibuat oleh `State`.
- Hindari memasukkan kredensial, token, data pribadi, atau URL rahasia ke source code.
- Pertahankan label dan data anonim pada leaderboard; NIM pengguna lain tidak boleh ditampilkan penuh.
- Untuk aksi yang belum tersedia, gunakan pesan yang jelas dan tandai sebagai TODO ketika mulai diimplementasikan.

## Catatan penting untuk pengembang berikutnya

- Nama file `Login.dart` menggunakan huruf kapital, sedangkan file lain umumnya lowercase. Pertahankan import yang ada atau lakukan rename secara menyeluruh agar tidak menimbulkan masalah pada sistem file case-sensitive.
- `SimplePage` dan beberapa callback pesan di `main.dart`/halaman lain masih merupakan placeholder.
- Tombol **Ingat saya**, **Daftar**, **Lupa kata sandi**, edit/tambah kendaraan, klaim kunci, notifikasi, dan sebagian tombol layanan belum melakukan operasi nyata.
- Terdapat data profil yang tidak konsisten antarhalaman (misalnya nama/NIM dan plat nomor). Ini perlu disatukan melalui satu sumber data saat model backend dibuat.
- `pubspec.yaml` saat ini hanya mendeklarasikan Flutter, `flutter_test`, dan `flutter_lints`; jangan menambahkan dependency baru sebelum kebutuhan dan platform target jelas.

## Checklist sebelum commit

```text
[ ] flutter pub get
[ ] dart format lib
[ ] flutter analyze
[ ] flutter test
[ ] Uji login valid dan invalid
[ ] Uji perpindahan kelima menu
[ ] Uji filter/search pada menu Kehilangan
[ ] Uji validasi form Report dan form laporan kehilangan
[ ] Pastikan tidak ada token, password, atau data pribadi baru di repository
```

## Lisensi dan kepemilikan

Informasi lisensi belum didefinisikan di repository ini. Tambahkan lisensi dan pemilik proyek sebelum aplikasi didistribusikan di luar kebutuhan internal/akademik.
