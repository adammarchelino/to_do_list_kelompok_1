import 'aturan_tenggat.dart' as aturan;
import 'tugas.dart';

/// Hitungan untuk tampilan ringkasan. Dihitung dari daftar yang sedang tampil.
class RingkasanTugas {
  const RingkasanTugas({
    required this.belumSelesai,
    required this.lewatTenggat,
    required this.selesai,
  });

  static const RingkasanTugas kosong = RingkasanTugas(
    belumSelesai: 0,
    lewatTenggat: 0,
    selesai: 0,
  );

  final int belumSelesai;
  final int lewatTenggat;
  final int selesai;

  factory RingkasanTugas.dari(List<Tugas> daftar, DateTime sekarang) {
    var belum = 0;
    var lewat = 0;
    var selesai = 0;

    for (final tugas in daftar) {
      if (tugas.selesai) {
        selesai++;
        continue;
      }
      belum++;
      if (aturan.lewatTenggat(tugas, sekarang)) {
        lewat++;
      }
    }

    return RingkasanTugas(
      belumSelesai: belum,
      lewatTenggat: lewat,
      selesai: selesai,
    );
  }
}
