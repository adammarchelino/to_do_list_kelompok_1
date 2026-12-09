import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Satu pintu untuk membuka SQLite. DDL dan migrasi hanya di berkas ini.
class AppDatabase {
  AppDatabase({this.namaBasisData = 'tenggat.db'});

  /// Dipakai aplikasi. Tes boleh membuat instance sendiri.
  static final AppDatabase instance = AppDatabase();

  static const int versi = 1;

  final String namaBasisData;

  Database? _database;

  Future<Database> get database async {
    return _database ??= await _buka();
  }

  Future<Database> _buka() async {
    // Di web, nama berkas langsung dipakai. Tidak ada folder basis data.
    final String lokasi;
    if (kIsWeb) {
      lokasi = namaBasisData;
    } else {
      final folder = await getDatabasesPath();
      lokasi = path.join(folder, namaBasisData);
    }

    return openDatabase(
      lokasi,
      version: versi,
      onConfigure: (db) async {
        // Wajib aktif supaya ON DELETE RESTRICT berjalan.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _buatTabel(db);
      },
    );
  }

  Future<void> _buatTabel(Database db) async {
    await db.execute('''
      CREATE TABLE mata_kuliah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL UNIQUE,
        kode TEXT,
        dibuat_pada TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tugas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mata_kuliah_id INTEGER NOT NULL,
        judul TEXT NOT NULL,
        catatan TEXT,
        tenggat TEXT NOT NULL,
        status TEXT NOT NULL CHECK (status IN ('belum', 'selesai')),
        dibuat_pada TEXT NOT NULL,
        diubah_pada TEXT NOT NULL,
        FOREIGN KEY (mata_kuliah_id) REFERENCES mata_kuliah (id) ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_tugas_mata_kuliah ON tugas (mata_kuliah_id)
    ''');
  }

  /// Tutup koneksi. Dipakai tes persistensi sebelum membuka ulang.
  Future<void> tutup() async {
    await _database?.close();
    _database = null;
  }
}
