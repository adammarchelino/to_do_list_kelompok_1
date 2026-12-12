# Pengelola Tugas Kuliah

Aplikasi Flutter offline untuk mencatat mata kuliah dan tugas beserta tenggatnya.
UAS Pemrograman Perangkat Bergerak, Politeknik Negeri Banyuwangi.

| Item | Isi |
| --- | --- |
| Nama produk | tugasin |
| Pilihan produk | B. Pengelola Tugas Kuliah |
| Kelas | TRPL 2C |
| Kelompok | Kelompok 1 |
| Repositori | https://github.com/adammarchelino/to_do_list_kelompok_1 |
| Penyimpanan | SQLite lewat `sqflite`, berkas lokal |
| Jaringan | Tidak ada. Semua fitur jalan di mode pesawat |

Aplikasi tidak memakai API, backend, login daring, atau sinkronisasi. Data disimpan di perangkat.

## Anggota

| Nama | NIM | Area kerja |
| --- | --- | --- |
| Adam Marchelino | 362558302044 | `lib/main.dart`, `lib/app/`, `lib/viewmodels/`, README, `docs/`, konfigurasi repo |
| Wildan Daffa Akmal Putra | 362558302098 | `lib/data/`, `test/persistensi_test.dart` |
| Rizky Tri Anggara | 362558302096 | `lib/ui/` |
| Muhammad Hasbiallah Habibi | 362558302135 | `lib/models/`, `test/aturan_bisnis_test.dart`, uji manual |

Rincian peran dan jadwal ada di [`docs/pembagian-tugas-flutter.md`](docs/pembagian-tugas-flutter.md).

## Prasyarat

- Flutter 3.47.9 atau lebih baru, Dart 3.13.7.
- Untuk Android: Android SDK dan perangkat atau emulator.
- Untuk web: Chrome. `sqflite` tidak jalan di web, jadi proyek memakai `sqflite_common_ffi_web` dan menyimpan data di IndexedDB browser.

## Cara menjalankan

```bash
flutter pub get
flutter run -d chrome        # web
flutter run -d <id-perangkat>  # Android, lihat flutter devices
```

Untuk Android, `flutter run` tanpa pilihan perangkat juga bisa dipakai bila hanya ada satu perangkat.

Berkas `web/sqlite3.wasm` dan `web/sqflite_sw.js` wajib ada untuk web. Bila hilang, buat ulang dengan:

```bash
dart run sqflite_common_ffi_web:setup
```

## Tes

```bash
flutter test
```

Dua berkas tes wajib:

| Berkas | Yang diuji | Pemilik |
| --- | --- | --- |
| `test/aturan_bisnis_test.dart` | Aturan lewat tenggat | Hasbi |
| `test/persistensi_test.dart` | Data tetap ada setelah database ditutup dan dibuka lagi; hapus mata kuliah yang masih punya tugas ditolak | Wildan |

## Arsitektur

MVVM berlapis. Arah ketergantungan satu arah: View ke ViewModel, ViewModel ke Repository, Repository ke database. Tidak ada lapisan yang memanggil balik ke atas.

| Lapisan | Folder | Isi | Pemilik |
| --- | --- | --- | --- |
| View | `lib/ui/` | Layar, widget, form, tampilan state | Tri |
| ViewModel | `lib/viewmodels/` | `ChangeNotifier`, state memuat, kosong, berhasil, gagal, aksi pengguna | Adam |
| Model | `lib/models/` | `MataKuliah`, `Tugas`, `StatusTugas`, aturan tenggat | Hasbi |
| Repository | `lib/data/repository/` | CRUD dan pemetaan model ke baris tabel | Wildan |
| Database | `lib/data/local/` | Buka `sqflite`, DDL, migrasi, query | Wildan |

### Alur satu aksi: tombol Simpan sampai daftar diperbarui

```mermaid
flowchart TD
    A[Pengguna menekan Simpan di form] --> B[View memanggil TugasViewModel.simpan]
    B --> C[ViewModel memvalidasi input]
    C -->|tidak valid| D[ViewModel set pesan, form menampilkan pesan]
    C -->|valid| E[ViewModel set status memuat]
    E --> F[ViewModel memanggil TugasRepository]
    F --> G[Repository menulis ke tabel tugas lewat sqflite]
    G --> H[ViewModel memuat ulang daftar dan ringkasan]
    H --> I[ViewModel notifyListeners]
    I --> J[View membangun ulang daftar dan ringkasan]
```

Penjelasan lebih panjang ada di [`docs/arsitektur.md`](docs/arsitektur.md).

### State ViewModel

`TugasViewModel.status` berisi satu dari lima nilai: `awal`, `memuat`, `berhasil`, `kosong`, `gagal`. View hanya membaca `status`, `pesan`, `daftar`, `daftarMataKuliah`, dan `ringkasan`, lalu memanggil aksi `muat`, `muatUlang`, `setFilter`, `simpan`, `hapus`, `hapusMataKuliah`.

### Aturan lapisan

- Query SQL hanya di `lib/data/`. Widget tidak menulis SQL.
- Aturan tenggat dan status hanya di `lib/models/`.
- ViewModel tidak tahu nama tabel dan kolom.
- View tidak memanggil repository.

## Skema SQLite

Dua tabel berelasi, `mata_kuliah` dan `tugas`, dengan `ON DELETE RESTRICT` pada foreign key.
Bagian ini diisi Wildan, pemilik `lib/data/local/app_database.dart`.

## Aturan bisnis

Bagian ini diisi Hasbi, pemilik `lib/models/`.
Ringkasnya: status tugas hanya `belum` atau `selesai`; tanda lewat tenggat dihitung saat tampil, tidak disimpan di tabel.

## Uji manual

Tabel delapan skenario ada di bagian 9.2 `docs/pembagian-tugas-flutter.md`.
Setiap baris wajib berstatus `lulus` atau `gagal` sebelum pengumpulan. Bagian ini diisi Hasbi.

## Struktur folder

```text
lib/
  main.dart                     titik masuk, pilih databaseFactory untuk web
  app/app.dart                  Provider, tema, layar awal
  models/                       entitas dan aturan tenggat
  data/local/                   buka SQLite, DDL, migrasi
  data/repository/              CRUD tugas dan mata kuliah
  viewmodels/                   state dan aksi pengguna
  ui/                           layar dan widget
test/                           tes otomatis
docs/                           rencana kerja, arsitektur, skrip video, daftar anggota
web/                            index.html, sqlite3.wasm, sqflite_sw.js
android/                        konfigurasi Android
```

## Kondisi fitur

Sudah ada: kerangka MVVM, model, database SQLite dua tabel, repository CRUD, ViewModel dengan lima state, layar daftar tugas beserta ringkasan dan kartu tugas, form tambah dan ubah tugas dan mata kuliah, layar mata kuliah, filter dan pencarian, dialog konfirmasi hapus, data contoh otomatis bila tabel kosong, dukungan web.

Belum ada: dua berkas tes (`test/aturan_bisnis_test.dart`, `test/persistensi_test.dart`) dan uji manual. Milik Hasbi dan Wildan.

## Dokumen

| Berkas | Isi |
| --- | --- |
| [`docs/pembagian-tugas-flutter.md`](docs/pembagian-tugas-flutter.md) | Rencana kerja, pembagian pemilik, rubrik, jadwal |
| [`docs/arsitektur.md`](docs/arsitektur.md) | Lapisan, alur data, aturan ketergantungan |
| [`docs/daftar-anggota.md`](docs/daftar-anggota.md) | Berkas pengumpulan daftar anggota |
| [`docs/skrip-video.md`](docs/skrip-video.md) | Skrip video 4 sampai 6 menit |
