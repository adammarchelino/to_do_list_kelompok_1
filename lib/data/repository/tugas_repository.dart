import '../../models/status_tugas.dart';
import '../../models/tugas.dart';
import '../local/app_database.dart';

/// Semua query tabel `tugas` ada di sini. Aturan tenggat bukan urusan lapisan ini.
class TugasRepository {
  TugasRepository({AppDatabase? database})
      : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<List<Tugas>> daftar({
    int? mataKuliahId,
    StatusTugas? status,
    String kataKunci = '',
  }) async {
    final db = await _database.database;
    final kondisi = <String>[];
    final argumen = <Object?>[];

    if (mataKuliahId != null) {
      kondisi.add('mata_kuliah_id = ?');
      argumen.add(mataKuliahId);
    }
    if (status != null) {
      kondisi.add('status = ?');
      argumen.add(status.nilai);
    }
    final cari = kataKunci.trim();
    if (cari.isNotEmpty) {
      kondisi.add('judul LIKE ?');
      argumen.add('%$cari%');
    }

    final baris = await db.query(
      'tugas',
      where: kondisi.isEmpty ? null : kondisi.join(' AND '),
      whereArgs: argumen.isEmpty ? null : argumen,
      orderBy: 'tenggat ASC, id ASC',
    );

    return baris.map(Tugas.dariBaris).toList();
  }

  Future<int> tambah(Tugas tugas) async {
    final db = await _database.database;
    final baris = tugas.keBaris()..remove('id');
    return db.insert('tugas', baris);
  }

  Future<void> ubah(Tugas tugas) async {
    final id = tugas.id;
    if (id == null) {
      throw ArgumentError('Tugas tanpa id tidak bisa diubah.');
    }

    final db = await _database.database;
    await db.update(
      'tugas',
      tugas.keBaris()..remove('id'),
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> hapus(int id) async {
    final db = await _database.database;
    await db.delete('tugas', where: 'id = ?', whereArgs: <Object?>[id]);
  }
}
