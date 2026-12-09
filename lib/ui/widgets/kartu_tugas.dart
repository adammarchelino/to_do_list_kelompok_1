import 'package:flutter/material.dart';

import '../../models/aturan_tenggat.dart';
import '../../models/tugas.dart';

/// Satu kartu tugas di daftar. Tanda lewat tenggat hanya tampilan.
class KartuTugas extends StatelessWidget {
  const KartuTugas({super.key, required this.tugas});

  final Tugas tugas;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final telat = lewatTenggat(tugas, DateTime.now());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        title: Text(
          tugas.judul,
          style: tugas.selesai
              ? tema.textTheme.titleMedium?.copyWith(
                  decoration: TextDecoration.lineThrough,
                )
              : tema.textTheme.titleMedium,
        ),
        subtitle: Text('Tenggat: ${_tanggal(tugas.tenggat)}'),
        trailing: Wrap(
          spacing: 6,
          children: <Widget>[
            if (telat)
              const Chip(
                label: Text('Lewat tenggat'),
                visualDensity: VisualDensity.compact,
              ),
            Chip(
              label: Text(tugas.status.label),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  String _tanggal(DateTime waktu) {
    final hari = waktu.day.toString().padLeft(2, '0');
    final bulan = waktu.month.toString().padLeft(2, '0');
    return '$hari-$bulan-${waktu.year}';
  }
}
