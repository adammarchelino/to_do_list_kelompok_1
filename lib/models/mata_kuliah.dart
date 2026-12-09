/// Satu baris tabel `mata_kuliah`.
class MataKuliah {
  const MataKuliah({
    this.id,
    required this.nama,
    this.kode,
    required this.dibuatPada,
  });

  final int? id;
  final String nama;
  final String? kode;
  final DateTime dibuatPada;

  MataKuliah copyWith({int? id, String? nama, String? kode, DateTime? dibuatPada}) {
    return MataKuliah(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kode: kode ?? this.kode,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }

  factory MataKuliah.dariBaris(Map<String, Object?> baris) {
    return MataKuliah(
      id: baris['id'] as int?,
      nama: baris['nama'] as String,
      kode: baris['kode'] as String?,
      dibuatPada: DateTime.parse(baris['dibuat_pada'] as String),
    );
  }

  Map<String, Object?> keBaris() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'nama': nama,
      'kode': kode,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }
}
