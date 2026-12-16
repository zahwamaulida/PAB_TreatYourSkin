# TreatYourSkin

Aplikasi pelacak rutinitas *skin cycling* 4 malam, dibuat dengan Flutter dan Firebase sebagai proyek akhir mata kuliah Pemrograman Aplikasi.

## Fitur

- **Daftar dan masuk** dengan email dan kata sandi.
- **Jadwal skin cycling**: eksfoliasi, retinol, lalu dua malam pemulihan.
- **Rutinitas pagi dan malam** dengan tombol selesai masing-masing.
- **Produk yang kupunya**: pengguna mencentang produk yang sudah dimiliki, lalu langkah yang produknya belum ada ditandai "Belum punya" (jadwal tidak berubah).
- **Rekomendasi produk** sesuai target kulit dan budget, lengkap dengan detail cara pakai.
- **Cek bentrok** bahan aktif.
- **Punyaku**: catat skincare milik sendiri beserta foto dan tanggal kedaluwarsanya.
- **Wishlist**: simpan produk incaran, lalu pindahkan ke Punyaku saat sudah dibeli.
- **Foto**: profil, produk Punyaku, wishlist, dan kondisi kulit saat cuti darurat.
- **Pengingat**: rutinitas harian (jam dapat diatur), kedaluwarsa (H-30, H-7, hari H), dan wishlist tiap Minggu.
- **Cuti darurat** untuk menjeda bahan aktif saat kulit bermasalah.

## Teknologi

- Flutter dan Dart
- Firebase Authentication
- Cloud Firestore
- flutter_local_notifications
- image_picker

## Cara Menjalankan

1. Pastikan Flutter sudah terpasang.
2. Unduh paket: `flutter pub get`
3. Jalankan di HP Android (aktifkan USB debugging): `flutter run`

Notifikasi hanya berjalan di Android, tidak di web.

## Pengaturan Firebase

1. Aktifkan **Authentication (Email/Password)** dan **Cloud Firestore**.
2. Salin isi `firestore.rules` ke **Firestore > Rules**, lalu **Publish**.
3. Pada proyek Firebase baru, data produk diisi otomatis saat aplikasi pertama dipakai. Karena itu, izinkan penulisan `products` dan `conflicts` untuk pengguna yang sudah masuk, lalu ubah kembali menjadi `if false`.

Foto disimpan dalam bentuk teks (base64) di Firestore setelah diperkecil, sehingga tidak memerlukan Firebase Storage.

## Struktur Data Firestore

| Koleksi | Isi |
|---|---|
| `users/{uid}` | profil, target kulit, budget, jadwal, tanggal selesai, produk yang dimiliki |
| `users/{uid}/myProducts` | produk milik pengguna dan tanggal kedaluwarsa |
| `users/{uid}/wishlist` | produk incaran |
| `users/{uid}/reports` | laporan cuti darurat |
| `products` | daftar produk untuk rekomendasi |
| `conflicts` | aturan bahan aktif yang bentrok |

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
