import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_list_kelompok_1/models/aturan_tenggat.dart';
import 'package:to_do_list_kelompok_1/models/status_tugas.dart';
import 'package:to_do_list_kelompok_1/models/tugas.dart';

void main() {
  // Helper untuk membuat objek Tugas dummy dengan mudah saat pengujian
  Tugas buatTugas({required DateTime tenggat, required StatusTugas status}) {
    final waktuReferensi = DateTime(2026, 12, 10, 8, 0);
    return Tugas(
      id: 1,
      mataKuliahId: 101,
      judul: 'Laporan Praktikum Flutter',
      catatan: 'Kumpulkan format PDF',
      tenggat: tenggat,
      status: status,
      dibuatPada: waktuReferensi,
      diubahPada: waktuReferensi,
    );
  }

  group('Pengujian Aturan Bisnis: Penandaan Tugas Lewat Tenggat', () {
    final sekarang = DateTime(2026, 12, 12, 14, 30); // 12 Des 2026, 14:30

    test('1. Tugas tenggat kemarin dan status belum -> HARUS ditandai lewat tenggat (true)', () {
      final tugas = buatTugas(
        tenggat: DateTime(2026, 12, 11, 23, 59),
        status: StatusTugas.belum,
      );

      expect(lewatTenggat(tugas, sekarang), isTrue);
    });

    test('2. Tugas tenggat kemarin tetapi status sudah selesai -> TIDAK lewat tenggat (false)', () {
      final tugas = buatTugas(
        tenggat: DateTime(2026, 12, 11, 23, 59),
        status: StatusTugas.selesai,
      );

      expect(lewatTenggat(tugas, sekarang), isFalse);
    });

    test('3. Tugas tenggat hari ini (meski jam sudah lewat) dan status belum -> TIDAK lewat tenggat (false)', () {
      // Aturan produk: perbandingan hanya per tanggal, bukan jam
      final tugas = buatTugas(
        tenggat: DateTime(
          2026,
          12,
          12,
          8,
          0,
        ), // Jam 08:00 pagi di hari yang sama
        status: StatusTugas.belum,
      );

      expect(lewatTenggat(tugas, sekarang), isFalse);
    });

    test(
      '4. Tugas tenggat besok dan status belum -> TIDAK lewat tenggat (false)',
      () {
        final tugas = buatTugas(
          tenggat: DateTime(2026, 12, 13, 10, 0),
          status: StatusTugas.belum,
        );

        expect(lewatTenggat(tugas, sekarang), isFalse);
      },
    );

    test('5. Parsing StatusTugas.dariNilai kembali ke default belum jika nilai tidak dikenal', () {
      expect(StatusTugas.dariNilai('selesai'), StatusTugas.selesai);
      expect(StatusTugas.dariNilai('belum'), StatusTugas.belum);
      expect(StatusTugas.dariNilai('tidak_valid'), StatusTugas.belum);
    });
  });
}
