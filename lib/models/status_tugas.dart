/// Status tugas: hanya dua nilai, sesuai lembar tugas.
enum StatusTugas {
  belum('belum'),
  selesai('selesai');

  const StatusTugas(this.nilai);

  /// Nilai yang disimpan di kolom `tugas.status`.
  final String nilai;

  static StatusTugas dariNilai(String nilai) {
    return StatusTugas.values.firstWhere(
      (status) => status.nilai == nilai,
      orElse: () => StatusTugas.belum,
    );
  }

  String get label => this == StatusTugas.belum ? 'Belum selesai' : 'Selesai';
}
