# Arsitektur Aplikasi

Berkas ini menjelaskan pembagian lapisan dan alur data. Pemilik: Adam.

## 1. Lapisan dan ketergantungan

| Lapisan | Folder | Tanggung jawab | Pemilik |
| --- | --- | --- | --- |
| View | `lib/ui/` | Menggambar layar dari state ViewModel, meneruskan aksi pengguna | Tri |
| ViewModel | `lib/viewmodels/` | Menyimpan state tampilan, memvalidasi input, memanggil repository, memberi tahu View | Adam |
| Model | `lib/models/` | Entitas, status, aturan tenggat, ringkasan | Hasbi |
| Repository | `lib/data/repository/` | Query CRUD dan pemetaan model ke baris tabel | Wildan |
| Database | `lib/data/local/` | Membuka `sqflite`, DDL, migrasi, `PRAGMA foreign_keys` | Wildan |

Arah ketergantungan:

```mermaid
flowchart LR
    UI[View: lib/ui] --> VM[ViewModel: lib/viewmodels]
    VM --> REPO[Repository: lib/data/repository]
    REPO --> DB[(SQLite: lib/data/local)]
    UI -.membaca.-> MODEL[Model: lib/models]
    VM -.membaca.-> MODEL
    REPO -.memetakan.-> MODEL
```

Lapisan bawah tidak pernah memanggil lapisan atas. Repository tidak tahu ada ViewModel. ViewModel tidak tahu ada widget.

## 2. Berkas per lapisan

| Berkas | Isi |
| --- | --- |
| `lib/main.dart` | Memilih `databaseFactoryFfiWeb` bila `kIsWeb`, menjalankan seeder data contoh bila tabel kosong, lalu `runApp` |
| `lib/app/app.dart` | `ChangeNotifierProvider<TugasViewModel>`, tema, `MaterialApp`, layar awal |
| `lib/models/status_tugas.dart` | Enum `StatusTugas.belum`, `selesai`, dengan `nilai`, `dariNilai`, `label` |
| `lib/models/mata_kuliah.dart` | Model `MataKuliah`, `dariBaris`, `keBaris` |
| `lib/models/tugas.dart` | Model `Tugas`, `dariBaris`, `keBaris` |
| `lib/models/aturan_tenggat.dart` | `bool lewatTenggat(Tugas, DateTime)`, hanya untuk status `belum` |
| `lib/models/ringkasan_tugas.dart` | `RingkasanTugas.dari(daftar, sekarang)` |
| `lib/data/local/app_database.dart` | `openDatabase`, DDL dua tabel, index, `tutup()` |
| `lib/data/data_contoh.dart` | Seeder data contoh, hanya mengisi tabel bila kosong (milik Wildan) |
| `lib/data/repository/tugas_repository.dart` | `daftar({mataKuliahId, status, kataKunci})`, `tambah`, `ubah`, `hapus` |
| `lib/data/repository/mata_kuliah_repository.dart` | `daftar`, `tambah`, `ubah`, `hitungTugas`, `hapus` |
| `lib/viewmodels/tugas_viewmodel.dart` | State dan aksi fitur utama |
| `lib/ui/daftar_tugas_screen.dart` | Layar daftar, ringkasan, pesan kosong dan galat |
| `lib/ui/daftar_mata_kuliah_screen.dart` | Layar daftar mata kuliah |
| `lib/ui/form_tugas_screen.dart` | Form tambah dan ubah tugas |
| `lib/ui/form_mata_kuliah_screen.dart` | Form tambah dan ubah mata kuliah |
| `lib/ui/widgets/kartu_tugas.dart` | Satu kartu tugas beserta tanda lewat tenggat |
| `lib/ui/widgets/filter_tugas.dart` | Filter mata kuliah dan status |
| `lib/ui/widgets/dialog_hapus.dart` | Dialog konfirmasi hapus |
| `lib/ui/widgets/tampilan_tenggat.dart` | Tampilan tanda lewat tenggat |

## 3. State ViewModel

`StatusMuat` punya lima nilai. View memilih tampilan dengan `switch` atas nilai itu.

| Nilai | Kapan | Yang tampil |
| --- | --- | --- |
| `awal` | Sebelum `muat()` dipanggil | Indikator memuat |
| `memuat` | Saat query atau simpan berjalan | Indikator memuat |
| `berhasil` | Daftar berisi data | Ringkasan dan daftar tugas |
| `kosong` | Query selesai tanpa hasil | Pesan "Belum ada tugas." |
| `gagal` | Query atau simpan melempar galat | Pesan galat dari `pesan` |

Urutan satu aksi simpan:

1. View memanggil `simpan` dengan isi form.
2. ViewModel memangkas judul. Bila kosong, `pesan` diisi dan `simpan` mengembalikan `false`.
3. ViewModel set `status = memuat`, memanggil `_tugas.tambah` atau `_tugas.ubah`.
4. ViewModel memanggil `muat()` sehingga daftar dan ringkasan dihitung ulang, lalu `notifyListeners()`.
5. View membangun ulang daftar.

Hapus mata kuliah yang masih punya tugas mengembalikan `false` dan mengisi `pesan` dengan jumlah tugas. Penghapusan hanya jalan bila `hapusTugasIkut` bernilai `true`, dan repository menghapus dalam satu transaksi.

## 4. Aturan yang dijaga saat review

- Query SQL hanya di `lib/data/`. Tidak ada SQL di `lib/ui/` atau `lib/viewmodels/`.
- Aturan tenggat hanya di `lib/models/aturan_tenggat.dart`. Jangan menulis ulang logika tanggal di View atau Repository.
- ViewModel tidak menyebut nama tabel atau kolom.
- View tidak membuat repository sendiri.
- Tidak ada paket jaringan di `pubspec.yaml`. Review menolak `http`, `dio`, dan sejenisnya.

## 5. Dukungan web

`sqflite` hanya untuk Android dan iOS. Bila `kIsWeb` benar, `lib/main.dart` memasang `databaseFactoryFfiWeb` dari `sqflite_common_ffi_web`. Data disimpan di IndexedDB browser, tetap di perangkat, tanpa jaringan.

Dua berkas pendukung wajib ada di `web/`: `sqlite3.wasm` dan `sqflite_sw.js`. Buat ulang dengan `dart run sqflite_common_ffi_web:setup`.
