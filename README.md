# TreatYourSkin

Aplikasi pelacak rutinitas *skin cycling* 4 malam, dibuat dengan Flutter dan Firebase sebagai proyek akhir mata kuliah Pemrograman Aplikasi.

## Fitur

- **Daftar dan masuk** dengan email dan kata sandi.
- **Jadwal skin cycling**: eksfoliasi, retinol, lalu dua malam pemulihan.
- **Rekomendasi produk** sesuai target kulit dan budget, lengkap dengan detail cara pakai.
- **Cek bentrok** bahan aktif.
- **Punyaku**: catat skincare milik sendiri beserta tanggal kedaluwarsanya.
- **Pengingat** rutinitas harian dan kedaluwarsa (H-30, H-7, dan hari H).
- **Cuti darurat** untuk menjeda bahan aktif saat kulit bermasalah.

## Teknologi

- Flutter dan Dart
- Firebase Authentication
- Cloud Firestore
- flutter_local_notifications

## Cara Menjalankan

1. Pastikan Flutter sudah terpasang.
2. Unduh paket: `flutter pub get`
3. Jalankan di HP Android (aktifkan USB debugging): `flutter run`

Notifikasi hanya berjalan di Android, tidak di web.

## Pengaturan Firebase

1. Aktifkan **Authentication (Email/Password)** dan **Cloud Firestore**.
2. Salin isi `firestore.rules` ke **Firestore > Rules**, lalu **Publish**.
3. Pada proyek Firebase baru, data produk diisi otomatis saat aplikasi pertama dipakai. Karena itu, izinkan penulisan `products` dan `conflicts` untuk pengguna yang sudah masuk, lalu ubah kembali menjadi `if false`.

## Struktur Folder

    lib/
      models/    bentuk data
      screens/   halaman aplikasi
      services/  autentikasi, database, jadwal, notifikasi, rekomendasi
      theme/     warna dan gaya
      utils/     fungsi bantu
      widgets/   komponen yang dipakai berulang

## Catatan

Aplikasi ini bukan pengganti saran dokter kulit. Harga dan produk yang ditampilkan hanya sebagai acuan.
