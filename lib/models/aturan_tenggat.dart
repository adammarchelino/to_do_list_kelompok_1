import 'status_tugas.dart';
import 'tugas.dart';

/// Aturan produk: tugas ditandai lewat tenggat hanya bila tenggatnya
/// sebelum hari ini dan statusnya masih `belum`.
///
/// Tanda ini dihitung saat tampil dan tidak disimpan di tabel.
bool lewatTenggat(Tugas tugas, DateTime sekarang) {
  if (tugas.status == StatusTugas.selesai) {
    return false;
  }
  return _tanggalSaja(tugas.tenggat).isBefore(_tanggalSaja(sekarang));
}

/// Buang jam, menit, dan detik supaya perbandingan hanya per tanggal.
DateTime _tanggalSaja(DateTime waktu) {
  return DateTime(waktu.year, waktu.month, waktu.day);
}
