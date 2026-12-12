# Pembagian Tugas Proyek Flutter: Pengelola Tugas Kuliah

Dokumen kerja kelompok. Acuan wajib: lembar tugas **Tugas Kelompok Proyek Aplikasi Flutter Offline** (Pemrograman Perangkat Bergerak, Politeknik Negeri Banyuwangi).

| Item | Isi |
| --- | --- |
| Nama produk | `[NAMA PRODUK]` (usulan: Tenggat) |
| Pilihan produk | **B. Pengelola Tugas Kuliah** |
| Kelas | TRPL 2C |
| Repositori | https://github.com/adammarchelino/to_do_list_kelompok_1 |
| Status dokumen | Draf kerja. Nama produk dan NIM diisi sebelum kumpul |

---

## 1. Produk dalam satu paragraf

Aplikasi untuk mahasiswa yang ingin memantau tenggat tugas kuliah. Pengguna mengelola mata kuliah dan tugas. Setiap tugas punya tenggat dan status. Aplikasi menampilkan tugas per mata kuliah atau per status, dan menandai tugas yang sudah lewat tenggat tetapi belum selesai.

Seluruh fitur berjalan tanpa jaringan. Data disimpan di SQLite pada perangkat. Tidak ada API, backend, login daring, dan sinkronisasi cloud, sesuai ketentuan teknis nomor 4 pada lembar tugas.

---

## 2. Anggota dan peran

| Nama | NIM | Peran | Kontribusi spesifik |
| --- | --- | --- | --- |
| Adam | `[NIM]` | Ketua, arsitektur, integrasi | Inisialisasi repo, kerangka MVVM, setup Provider, ViewModel, review dan merge PR, diagram arsitektur, README, video, pengumpulan berkas |
| Wildan | `[NIM]` | Lapisan data | Skema SQLite dua tabel berelasi, foreign key dan integritas hapus, repository CRUD, query filter, data contoh, tes persistensi |
| Tri | `[NIM]` | Antarmuka | Layar daftar tugas, layar mata kuliah, form tambah dan ubah, pencarian, filter, validasi, konfirmasi hapus, state kosong dan galat, navigasi |
| Hasbi | `[NIM]` | Aturan bisnis dan mutu | Model domain, aturan tenggat dan status, tes aturan bisnis, catatan uji manual, skenario demo, pendampingan QA |

Pembagian ini mengikuti rubrik: setiap aspek penilaian punya satu penanggung jawab, bukan dibagi rata tanpa pemilik.

---

## 3. Kebutuhan lembar tugas dan pemiliknya

| No | Kebutuhan (kutipan lembar tugas) | Pemilik | Bukti |
| --- | --- | --- | --- |
| 1 | Arsitektur MVVM berlapis: View, ViewModel, Repository, akses SQLite | Adam | Struktur folder, diagram alur satu aksi |
| 2 | Provider atau Riverpod untuk state fitur utama | Adam | `lib/viewmodels/`, state memuat, kosong, berhasil, gagal |
| 3 | SQLite melalui `sqflite` atau Drift, minimal dua tabel berelasi, primary key dan foreign key, integritas relasi saat data induk dihapus | Wildan | `lib/data/`, DDL, tes persistensi |
| 4 | CRUD pada data utama dan pengelolaan data induk | Wildan (data), Tri (layar) | Daftar fitur CRUD dan tangkapan layar |
| 5 | Data tetap ada setelah aplikasi ditutup paksa dan dibuka kembali | Wildan | Bukti uji manual nomor 4 |
| 6 | Offline penuh, tanpa API, backend, login daring, sinkronisasi | Adam | Rekaman mode pesawat |
| 7 | Tampilan daftar, form tambah dan ubah, tampilan ringkasan | Tri | Tiga layar utama |
| 8 | Pencarian atau filter yang relevan | Tri | Filter per mata kuliah dan per status |
| 9 | Validasi input, pesan kesalahan, konfirmasi hapus | Tri | Daftar pesan validasi |
| 10 | Minimal dua tes otomatis dengan `flutter test` | Wildan, Hasbi | `test/` dan keluaran tes |
| 11 | Catatan hasil uji manual | Hasbi | Bagian 9 dokumen ini |
| 12 | Daftar anggota, video 4 sampai 6 menit, repositori dan README | Adam | Tiga berkas pengumpulan |

---

## 4. Fitur wajib pilihan B

| Fitur | Aturan | Layar | Pemilik |
| --- | --- | --- | --- |
| Kelola mata kuliah | Tambah, ubah, hapus. Nama mata kuliah wajib diisi dan unik | Daftar mata kuliah, form mata kuliah | Tri (layar), Wildan (data) |
| Kelola tugas | Tugas punya judul, catatan, tenggat, status, dan mata kuliah induk | Daftar tugas, form tugas | Tri, Wildan |
| Status tugas | Dua nilai: `belum` dan `selesai` | Form dan kartu tugas | Hasbi |
| Tampil per mata kuliah | Daftar dikelompokkan atau difilter per mata kuliah | Daftar tugas | Tri |
| Tampil per status | Filter status belum, selesai, atau semua | Daftar tugas | Tri |
| Tanda lewat tenggat | Tugas dengan `tenggat` sebelum hari ini dan status `belum` diberi tanda | Kartu tugas, ringkasan | Hasbi |
| Ringkasan | Jumlah tugas belum selesai, jumlah lewat tenggat, jumlah selesai | Layar utama | Tri (tampilan), Hasbi (hitungan) |

Aturan data yang wajib dijaga:

- Judul tugas tidak boleh kosong.
- Tenggat wajib diisi dan berupa tanggal yang valid.
- Status hanya boleh `belum` atau `selesai`.
- Mata kuliah yang masih dipakai tugas tidak boleh dihapus tanpa persetujuan pengguna.
- Tanda lewat tenggat dihitung saat tampil, tidak disimpan di tabel.

---

## 5. Arsitektur MVVM

| Lapisan | Folder | Isi | Pemilik |
| --- | --- | --- | --- |
| View | `lib/ui/` | Layar, widget, form, tampilan state | Tri |
| ViewModel | `lib/viewmodels/` | `ChangeNotifier`, state memuat, kosong, berhasil, gagal, aksi pengguna | Adam |
| Model | `lib/models/` | `MataKuliah`, `Tugas`, aturan tenggat | Hasbi |
| Repository | `lib/data/repository/` | Kontrak CRUD, pemetaan model ke baris tabel | Wildan |
| Database | `lib/data/local/` | `sqflite` open, DDL, migrasi, query | Wildan |

Alur satu aksi, dari tombol Simpan sampai daftar diperbarui:

```mermaid
flowchart TD
    A[Pengguna menekan Simpan di form] --> B[View memanggil TugasViewModel.simpan]
    B --> C[ViewModel memvalidasi input]
    C -->|tidak valid| D[ViewModel set state gagal, pesan tampil di form]
    C -->|valid| E[ViewModel set state memuat]
    E --> F[ViewModel memanggil TugasRepository.simpan]
    F --> G[Repository menulis ke tabel tugas lewat sqflite]
    G --> H[Repository mengembalikan id baru]
    H --> I[ViewModel memuat ulang daftar tugas]
    I --> J[ViewModel notifyListeners]
    J --> K[View membangun ulang daftar dan ringkasan]
```

Aturan lapisan:

- Query hanya ada di `lib/data/`. Widget tidak pernah menulis SQL.
- Aturan tenggat dan status hanya ada di `lib/models/`. Repository tidak memutuskan status.
- ViewModel tidak tahu nama tabel dan kolom.
- View tidak memanggil repository.

---

## 6. Skema SQLite

### Tabel `mata_kuliah`

| Kolom | Tipe | Aturan |
| --- | --- | --- |
| `id` | INTEGER | Primary key, autoincrement |
| `nama` | TEXT | Wajib, tidak kosong, unik |
| `kode` | TEXT | Opsional, misalnya `IF101` |
| `dibuat_pada` | TEXT | Waktu ISO-8601 |

### Tabel `tugas`

| Kolom | Tipe | Aturan |
| --- | --- | --- |
| `id` | INTEGER | Primary key, autoincrement |
| `mata_kuliah_id` | INTEGER | Foreign key ke `mata_kuliah.id`, `ON DELETE RESTRICT` |
| `judul` | TEXT | Wajib, tidak kosong |
| `catatan` | TEXT | Opsional |
| `tenggat` | TEXT | Wajib, ISO-8601 date |
| `status` | TEXT | `belum` atau `selesai` |
| `dibuat_pada` | TEXT | Waktu ISO-8601 |
| `diubah_pada` | TEXT | Waktu ISO-8601 |

Relasi: satu mata kuliah punya banyak tugas. Satu tugas milik satu mata kuliah.

Integritas hapus:

1. Pengguna menekan hapus mata kuliah.
2. Repository menghitung jumlah tugas pada mata kuliah itu.
3. Jika ada tugas, aplikasi menolak hapus dan menawarkan pilihan: hapus semua tugas, atau batalkan.
4. Jika pengguna setuju, transaksi menghapus tugas lebih dulu, lalu mata kuliah.
5. Jika pengguna menolak, tidak ada data yang berubah.

`ON DELETE RESTRICT` dipasang sebagai pengaman terakhir, sehingga hapus langsung di database tetap gagal saat masih ada anak.

---

## 7. Kontrak antarlapisan

Ini titik temu. Setiap orang hanya memakai hasil orang lain lewat sini.

| Dari | Yang disediakan | Dipakai oleh |
| --- | --- | --- |
| Hasbi | Kelas `MataKuliah`, `Tugas`, `StatusTugas`; fungsi `bool lewatTenggat(Tugas tugas, DateTime sekarang)` | Wildan, Adam, Tri |
| Wildan | `MataKuliahRepository`: `daftar()`, `tambah()`, `ubah()`, `hapus(id)`, `hitungTugas(id)`. `TugasRepository`: `daftar({mataKuliahId, status, kataKunci})`, `tambah()`, `ubah()`, `hapus()`, `ringkasan()` | Adam |
| Adam | `TugasViewModel` dengan state `memuat`, `kosong`, `berhasil`, `gagal`; aksi `simpan`, `hapus`, `setFilter`, `muatUlang` | Tri |
| Tri | Widget dan layar yang hanya membaca state ViewModel | Pengguna |

Perubahan kontrak harus disetujui pemilik dan dicatat di PR.

---

## 8. Batasan per orang

| Orang | Boleh | Tidak boleh |
| --- | --- | --- |
| Adam | Kerangka app, `main.dart`, routing, ViewModel, README, `docs/`, konfigurasi repo | Menulis query SQL, menulis aturan tenggat, mengubah layar milik Tri |
| Wildan | Semua di `lib/data/`, tes persistensi, data contoh | Menyentuh widget, mengubah kontrak tanpa persetujuan, menulis aturan bisnis di repository |
| Tri | Semua di `lib/ui/`, teks validasi, konfirmasi hapus | Memanggil repository atau `sqflite`, menyimpan state sendiri di luar ViewModel |
| Hasbi | `lib/models/`, tes aturan bisnis, catatan uji manual | Menyentuh SQL, mengubah layar, merge PR sendiri |

Aturan keras:

- Satu area satu pemilik. Commit di area orang lain harus lewat pemiliknya.
- Tidak ada merge tanpa satu reviewer. Adam me-review semua PR.
- Setiap PR menyebut nomor kebutuhan dari bagian 3.

---

## 9. Pengujian

### 9.1 Dua tes otomatis wajib

| No | Berkas | Yang diuji | Jenis (lembar tugas) | Pemilik |
| --- | --- | --- | --- | --- |
| 1 | `test/aturan_bisnis_test.dart` | Tugas lewat tenggat hanya ditandai saat status `belum`; tugas selesai tidak ditandai; tenggat hari ini tidak dianggap lewat | Aturan bisnis produk | Hasbi |
| 2 | `test/persistensi_test.dart` | Tambah tugas, buka ulang database, tugas masih ada; hapus mata kuliah yang punya tugas ditolak | Perubahan state dan penyimpanan | Wildan |

Perintah: `flutter test`.

### 9.2 Catatan uji manual

Diisi Hasbi saat pengujian. Status diisi `lulus` atau `gagal`, bukan dikosongkan.

| No | Skenario | Langkah | Hasil yang diharapkan | Pelaksana | Status |
| --- | --- | --- | --- | --- | --- |
| 1 | Tambah data | Tambah mata kuliah, lalu tambah tugas | Data muncul di daftar, ringkasan ikut berubah | `[DIISI]` | `[DIISI]` |
| 2 | Lihat dan filter | Saring per mata kuliah, lalu per status | Daftar hanya berisi data yang cocok | `[DIISI]` | `[DIISI]` |
| 3 | Ubah data | Ubah judul dan tenggat tugas | Daftar menampilkan nilai baru | `[DIISI]` | `[DIISI]` |
| 4 | Hapus data | Hapus tugas, lalu hapus mata kuliah kosong | Data hilang, ringkasan berubah, konfirmasi muncul | `[DIISI]` | `[DIISI]` |
| 5 | Integritas relasi | Hapus mata kuliah yang masih punya tugas | Aplikasi menolak atau meminta konfirmasi | `[DIISI]` | `[DIISI]` |
| 6 | Persistensi | Tutup paksa aplikasi, buka lagi | Data tetap ada | `[DIISI]` | `[DIISI]` |
| 7 | Mode pesawat | Aktifkan mode pesawat, ulangi skenario 1 dan 6 | Semua fitur tetap jalan | `[DIISI]` | `[DIISI]` |
| 8 | Validasi | Simpan form kosong dan tenggat tidak valid | Pesan kesalahan tampil, data tidak tersimpan | `[DIISI]` | `[DIISI]` |

---

## 10. Berkas pengumpulan

| No | Berkas | Isi | Pemilik | Batas |
| --- | --- | --- | --- | --- |
| 1 | Daftar anggota (Markdown atau PDF), berkas `docs/daftar-anggota.md` | Nama produk, pilihan B, kelas, nama lengkap, NIM, kontribusi spesifik | Adam | Sebelum rekam video |
| 2 | Video 4 sampai 6 menit, skrip `docs/skrip-video.md` | Masalah pengguna, mode pesawat, CRUD, aturan lewat tenggat, persistensi setelah tutup paksa, diagram arsitektur, penjelasan perubahan state | Adam (skrip dan edit), semua tampil | Setelah semua fitur lulus |
| 3 | Repositori Git | `pubspec.yaml`, kode, konfigurasi platform, tes, README | Adam | Hari pengumpulan |

### Susunan video

| Bagian | Durasi | Isi | Yang bicara |
| --- | --- | --- | --- |
| 1 | 0:00 - 0:40 | Masalah: tenggat tersebar, sulit tahu tugas mana yang telat | Adam |
| 2 | 0:40 - 1:20 | Mode pesawat aktif, aplikasi dibuka | Adam |
| 3 | 1:20 - 2:40 | Tambah mata kuliah, tambah tugas, lihat daftar, filter | Tri |
| 4 | 2:40 - 3:20 | Ubah dan hapus, termasuk konfirmasi hapus mata kuliah | Tri |
| 5 | 3:20 - 4:00 | Aturan khusus: tugas lewat tenggat ditandai | Hasbi |
| 6 | 4:00 - 6:00 | Tutup paksa lalu buka lagi, diagram arsitektur, alur state setelah simpan, tes | Adam, Wildan |

Gunakan data contoh fiktif. Jangan sebut angka atau hasil tes yang belum dijalankan.

---

## 11. Isi README

| Bagian README | Pemilik |
| --- | --- |
| Cara menjalankan proyek dan `flutter test` | Adam |
| Diagram arsitektur dan alur satu aksi | Adam |
| Skema tabel dan relasi | Wildan |
| Ringkasan aturan bisnis | Hasbi |
| Hasil uji manual (tabel status) | Hasbi |
| Struktur folder dan pembagian lapisan | Adam |

---

## 12. Rubrik dan penanggung jawab

| Aspek | Poin | Penanggung jawab | Bukti |
| --- | --- | --- | --- |
| Fungsi produk: alur utama, ringkasan, aturan bisnis | 20 | Hasbi | Video bagian 3 sampai 5, `lib/models/` |
| Arsitektur: pembagian tanggung jawab, penjelasan alur data | 20 | Adam | Diagram, `lib/viewmodels/`, README |
| State management: tampilan mengikuti perubahan data, kondisi relevan | 15 | Adam, Tri | Empat state tampil, demo filter |
| SQLite dan offline: CRUD, relasi, integritas, persistensi, mode pesawat | 20 | Wildan | Tes persistensi, bukti uji manual 5 dan 6 |
| Antarmuka: navigasi, pencarian, filter, validasi, umpan balik | 10 | Tri | Bukti uji manual 1 sampai 4 dan 8 |
| Pengujian dan dokumentasi | 10 | Hasbi, Adam | `flutter test` lulus, README, catatan uji |
| Video dan daftar anggota | 5 | Adam | Tiga berkas terkumpul |

---

## 13. Urutan kerja

| Tahap | Hari | Siapa | Hasil yang bisa dilihat |
| --- | --- | --- | --- |
| 1 | 1 | Adam | Repo, `.gitignore`, `pubspec.yaml`, app kosong terbuka, branch rules |
| 2 | 1 - 2 | Hasbi | Model dan fungsi lewat tenggat |
| 3 | 2 - 3 | Wildan | Dua tabel, repository CRUD, data contoh, query filter |
| 4 | 3 - 4 | Adam | ViewModel tersambung, empat state, provider terpasang |
| 5 | 4 - 6 | Tri | Layar daftar, form, filter, validasi, konfirmasi hapus |
| 6 | 6 - 7 | Hasbi, Wildan | Dua tes otomatis lulus |
| 7 | 8 | Semua | Uji manual mode pesawat, tabel uji terisi |
| 8 | 9 | Adam | Video direkam dan diedit, README selesai, tiga berkas dikumpulkan |

Tahap 2 dan 3 berjalan bersamaan. Tri memakai data palsu sementara sampai tahap 4 selesai.

---

## 14. Aturan kerja repositori

Adam sebagai ketua memegang tiga hal: inisialisasi repo, persetujuan PR, dan rilis akhir.

| Aturan | Isi |
| --- | --- |
| Branch utama | `main`, hanya menerima merge dari PR |
| Nama branch | `feat/<area>-<ringkas>`, contoh `feat/data-skema-sqlite`, `feat/ui-daftar-tugas` |
| Semua perubahan | Lewat PR, minimal satu approver, yaitu Adam |
| Pesan commit | `feat(data): tambah repository tugas`, `fix(ui): perbaiki validasi tenggat` |
| Review | Cek lapisan: query hanya di `lib/data/`, widget tanpa SQL, aturan di `lib/models/` |
| Rilis | Tag `v1.0.0` setelah tes dan uji manual lulus |
| Berkas yang tidak boleh masuk repo | `build/`, `.dart_tool/`, `.flutter-plugins`, berkas `.env` |

Tugas ketua yang tidak didelegasi:

1. Membuat repo dan mengundang anggota.
2. Menjaga `main` tetap hijau.
3. Menjalankan `flutter test` sebelum rilis.
4. Menyusun skrip video dan mengedit hasil rekaman.
5. Mengumpulkan tiga berkas dalam satu pengumpulan.

---

## 15. Risiko dan penanganan

| Risiko | Dampak | Penanganan |
| --- | --- | --- |
| Tri memakai data palsu terlalu lama | Integrasi terlambat | Tahap 4 dijaga selesai hari ke-4 |
| Aturan tenggat ditulis dua kali di dua tempat | Hasil tes dan tampilan tidak sama | Satu fungsi di `lib/models/`, dipakai semua |
| Hapus mata kuliah menghapus tugas tanpa konfirmasi | Nilai integritas turun | `ON DELETE RESTRICT` plus dialog konfirmasi |
| Ada kode jaringan tidak sengaja masuk | Demo mode pesawat gagal | Review PR menolak `http`, `dio`, dan sejenisnya |
| Uji manual dikerjakan di akhir | Catatan kosong saat kumpul | Tabel bagian 9.2 diisi setiap kali fitur selesai |
| NIM dan tautan belum diisi | Berkas pengumpulan tidak lengkap | Diisi sebelum video direkam |
