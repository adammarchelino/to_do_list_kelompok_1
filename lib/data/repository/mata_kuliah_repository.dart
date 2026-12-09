import '../../models/mata_kuliah.dart';
import '../local/app_database.dart';

/// Nama mata kuliah sudah dipakai. Kolom `nama` bersifat unik.
class NamaMataKuliahGanda implements Exception {
  const NamaMataKuliahGanda(this.nama);

  final String nama;

  @override
  String toString() => 'Nama mata kuliah "$nama" sudah dipakai.';
}

/// Semua query tabel `mata_kuliah` ada di sini.
class MataKuliahRepository {
  MataKuliahRepository({AppDatabase? database})
      : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<MataKuliah>> daftar() async {
    final db = await _database.database;
    final baris = await db.query('mata_kuliah', orderBy: 'nama ASC');
    return baris.map(MataKuliah.dariBaris).toList();
  }

  Future<int> tambah(MataKuliah mataKuliah) async {
    final db = await _database.database;
    try {
      final baris = mataKuliah.keBaris()..remove('id');
      return await db.insert('mata_kuliah', baris);
    } on Object catch (galat) {
      if (_ganda(galat)) {
        throw NamaMataKuliahGanda(mataKuliah.nama);
      }
      rethrow;
    }
  }

  Future<void> ubah(MataKuliah mataKuliah) async {
    final id = mataKuliah.id;
    if (id == null) {
      throw ArgumentError('Mata kuliah tanpa id tidak bisa diubah.');
    }

    final db = await _database.database;
    try {
      await db.update(
        'mata_kuliah',
        mataKuliah.keBaris()..remove('id'),
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    } on Object catch (galat) {
      if (_ganda(galat)) {
        throw NamaMataKuliahGanda(mataKuliah.nama);
      }
      rethrow;
    }
  }

  Future<int> hitungTugas(int mataKuliahId) async {
    final db = await _database.database;
    final hasil = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM tugas WHERE mata_kuliah_id = ?',
      <Object?>[mataKuliahId],
    );
    return (hasil.first['jumlah'] as int?) ?? 0;
  }

  /// Hapus mata kuliah. Bila [hapusTugasIkut] benar, tugas dihapus lebih dulu
  /// dalam satu transaksi. Bila salah, foreign key menolak hapus.
  Future<void> hapus(int id, {bool hapusTugasIkut = false}) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      if (hapusTugasIkut) {
        await txn.delete(
          'tugas',
          where: 'mata_kuliah_id = ?',
          whereArgs: <Object?>[id],
        );
      }
      await txn.delete(
        'mata_kuliah',
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
    });
  }

  bool _ganda(Object galat) {
    return galat.toString().contains('UNIQUE constraint failed');
  }
}
