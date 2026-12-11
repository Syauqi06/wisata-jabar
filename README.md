# Jelajah Jabar

Aplikasi Flutter mobile-first untuk katalog destinasi wisata alam Jawa Barat.
Seluruh data destinasi dan kategori dibaca dan dikelola melalui MockAPI.

## Siapkan MockAPI

Buat satu project MockAPI dengan tepat dua resource berikut:

1. `kategori`, field: `nama_kategori` (String), `deskripsi` (String).
2. `destinasi`, field: `nama` (String), `lokasi` (String), `deskripsi` (String),
   `gambar` (String), `harga_tiket` (Number), `kategoriId` (String).

MockAPI menyediakan field `id` secara otomatis. Resource `kategori` berisi
Pegunungan, Air Terjun, Pantai, Danau, dan Kawah & Geopark.
Salin nilai `id` dari setiap kategori ke field `kategoriId` pada destinasi yang
sesuai. Aplikasi memakai endpoint `/kategori` dan `/destinasi` relatif terhadap
base URL project `https://6b1ba96911ecea21e8b754fb.mockapi.io/api/v1`.

## Jalankan

```shell
flutter pub get
flutter run -d chrome
```

## Pindah ke perangkat baru

Clone repository, pasang Flutter SDK, lalu jalankan `flutter doctor` dan
`flutter pub get`. Untuk menjalankan versi web, gunakan `flutter run -d chrome`.
Untuk Android, siapkan Android SDK dan lisensinya, lalu gunakan `flutter run`.
Gradle wrapper Android disimpan di repository; cache, hasil build, dan
`android/local.properties` tetap diabaikan karena dibuat ulang sesuai perangkat.

URL MockAPI sudah diatur sebagai default dan telah diisi data contoh: 5 kategori
serta 10 destinasi wisata alam Jawa Barat. Tambahkan atau kelola data melalui
tab Kategori dan tombol Tambah wisata. Untuk menggunakan project lain, berikan
`--dart-define=MOCKAPI_BASE_URL=https://<project-id>.mockapi.io/api/v1`.
Pastikan resource dapat diakses dari browser (CORS) dan field sudah dibuat
sesuai daftar di atas.
