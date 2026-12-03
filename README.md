# Lokalin — Etalase UMKM Lokal

Aplikasi Android (Flutter) untuk mendaftarkan dan menemukan UMKM di sekitar, misalnya batik, kuliner, kopi, kerajinan, fashion, hasil tani, dan jasa. Contoh datanya mengambil wilayah Banyuwangi.

## Fitur

- **Beranda**: kategori usaha, pilihan minggu ini, dan UMKM yang baru bergabung.
- **Jelajahi**: cari berdasarkan nama usaha, produk, atau kecamatan. Bisa difilter per kategori dan lokasi, lalu diurutkan berdasarkan rating, terbaru, harga termurah, atau nama.
- **Profil UMKM**: sampul bermotif sesuai kategori (misalnya kawung untuk batik dan anyaman untuk kerajinan), katalog produk beserta harga, jam buka, alamat, dan tautan ke peta.
- **Hubungi lewat WhatsApp**: pesan ke penjual sudah terisi otomatis, termasuk nama produk dan harganya.
- **Daftarkan UMKM**: formulir 4 langkah (profil usaha, lokasi & kontak, katalog produk, tinjau). Setiap langkah divalidasi.
- **Usahaku**: memantau status verifikasi, mengubah data, atau menghapus usaha.
- **Disimpan**: daftar UMKM favorit.

Semua data tersimpan di perangkat (SharedPreferences), jadi belum memakai server. Karena itu, verifikasi pendaftaran masih disimulasikan. UMKM contoh di dalam aplikasi bersifat fiktif dan nomor kontaknya tidak aktif.

## Teknologi

Flutter, Dart, Material 3, `shared_preferences`, `url_launcher`, `intl`.

## Menjalankan

```bash
flutter pub get
flutter run           # Android
flutter test          # uji pencarian & alur pendaftaran
flutter build apk --release
```
