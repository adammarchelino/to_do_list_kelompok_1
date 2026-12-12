
import 'package:sqflite/sqflite.dart';

import '../models/mata_kuliah.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';
import 'local/app_database.dart';

class DataContohSeeder {
  DataContohSeeder({AppDatabase? database})
      : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<bool> isiJikaKosong() async {
    final db = await _database.database;

    return db.transaction((txn) async {
      final jumlahMataKuliah = Sqflite.firstIntValue(
            await txn.rawQuery('SELECT COUNT(*) FROM mata_kuliah'),
          ) ??
          0;

      final jumlahTugas = Sqflite.firstIntValue(
            await txn.rawQuery('SELECT COUNT(*) FROM tugas'),
          ) ??
          0;

      if (jumlahMataKuliah > 0 || jumlahTugas > 0) {
        return false;
      }

      final sekarang = DateTime.now();

      final daftarMataKuliah = [
        MataKuliah(
          nama: 'Basis Data',
          kode: 'BD',
          dibuatPada: sekarang,
        ),
        MataKuliah(
          nama: 'Pemrograman Web Lanjut',
          kode: 'PWL',
          dibuatPada: sekarang,
        ),
        MataKuliah(
          nama: 'Pemrograman Berorientasi Objek',
          kode: 'PBO',
          dibuatPada: sekarang,
        ),
        MataKuliah(
          nama: 'Statistika',
          kode: 'STAT',
          dibuatPada: sekarang,
        ),
      ];

      final idMataKuliah = <String, int>{};

      for (final mataKuliah in daftarMataKuliah) {
        final id = await txn.insert(
          'mata_kuliah',
          mataKuliah.keBaris()..remove('id'),
        );

        idMataKuliah[mataKuliah.nama] = id;
      }

      final daftarTugas = [
        Tugas(
          mataKuliahId: idMataKuliah['Basis Data']!,
          judul: 'Membuat ERD',
          catatan: 'Membuat diagram relasi entitas',
          tenggat: sekarang.add(const Duration(days: 3)),
          status: StatusTugas.belum,
          dibuatPada: sekarang,
          diubahPada: sekarang,
        ),
        Tugas(
          mataKuliahId:
              idMataKuliah['Pemrograman Web Lanjut']!,
          judul: 'Menyelesaikan praktikum Laravel',
          catatan: 'Menyelesaikan fitur CRUD',
          tenggat: sekarang.add(const Duration(days: 5)),
          status: StatusTugas.belum,
          dibuatPada: sekarang,
          diubahPada: sekarang,
        ),
        Tugas(
          mataKuliahId:
              idMataKuliah['Pemrograman Berorientasi Objek']!,
          judul: 'Membuat laporan praktikum',
          catatan: 'Melengkapi dokumentasi praktikum',
          tenggat: sekarang.add(const Duration(days: 7)),
          status: StatusTugas.belum,
          dibuatPada: sekarang,
          diubahPada: sekarang,
        ),
        Tugas(
          mataKuliahId: idMataKuliah['Statistika']!,
          judul: 'Latihan distribusi normal',
          catatan: 'Mengerjakan latihan soal',
          tenggat: sekarang.add(const Duration(days: 1)),
          status: StatusTugas.selesai,
          dibuatPada: sekarang,
          diubahPada: sekarang,
        ),
      ];

      for (final tugas in daftarTugas) {
        await txn.insert(
          'tugas',
          tugas.keBaris()..remove('id'),
        );
      }

      return true;
    });
  }
}
