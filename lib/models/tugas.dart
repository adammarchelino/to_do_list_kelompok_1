import 'status_tugas.dart';

/// Satu baris tabel `tugas`. Aturan tenggat ada di `aturan_tenggat.dart`.
class Tugas {
  const Tugas({
    this.id,
    required this.mataKuliahId,
    required this.judul,
    this.catatan,
    required this.tenggat,
    required this.status,
    required this.dibuatPada,
    required this.diubahPada,
  });

  final int? id;
  final int mataKuliahId;
  final String judul;
  final String? catatan;
  final DateTime tenggat;
  final StatusTugas status;
  final DateTime dibuatPada;
  final DateTime diubahPada;

  bool get selesai => status == StatusTugas.selesai;

  Tugas copyWith({
    int? id,
    int? mataKuliahId,
    String? judul,
    String? catatan,
    DateTime? tenggat,
    StatusTugas? status,
    DateTime? dibuatPada,
    DateTime? diubahPada,
  }) {
    return Tugas(
      id: id ?? this.id,
      mataKuliahId: mataKuliahId ?? this.mataKuliahId,
      judul: judul ?? this.judul,
      catatan: catatan ?? this.catatan,
      tenggat: tenggat ?? this.tenggat,
      status: status ?? this.status,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
    );
  }

  factory Tugas.dariBaris(Map<String, Object?> baris) {
    return Tugas(
      id: baris['id'] as int?,
      mataKuliahId: baris['mata_kuliah_id'] as int,
      judul: baris['judul'] as String,
      catatan: baris['catatan'] as String?,
      tenggat: DateTime.parse(baris['tenggat'] as String),
      status: StatusTugas.dariNilai(baris['status'] as String),
      dibuatPada: DateTime.parse(baris['dibuat_pada'] as String),
      diubahPada: DateTime.parse(baris['diubah_pada'] as String),
    );
  }

  Map<String, Object?> keBaris() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'mata_kuliah_id': mataKuliahId,
      'judul': judul,
      'catatan': catatan,
      'tenggat': tenggat.toIso8601String(),
      'status': status.nilai,
      'dibuat_pada': dibuatPada.toIso8601String(),
      'diubah_pada': diubahPada.toIso8601String(),
    };
  }
}
