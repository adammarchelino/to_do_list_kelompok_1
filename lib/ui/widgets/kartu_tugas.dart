import 'package:flutter/material.dart';
import '../../models/aturan_tenggat.dart';
import '../../models/tugas.dart';
import 'tanggal.dart';
import 'tampilan_tenggat.dart';

/// Tanda lewat tenggat tetap dihitung oleh Model.
class KartuTugas extends StatelessWidget {
  const KartuTugas({super.key, required this.tugas, this.namaMataKuliah = '', this.onUbah, this.onHapus});
  final Tugas tugas;
  final String namaMataKuliah;
  final VoidCallback? onUbah;
  final VoidCallback? onHapus;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final telat = lewatTenggat(tugas, DateTime.now());
    final warna = tema.colorScheme;
    final aksen = telat ? const Color(0xFFAA3538) : tugas.selesai ? const Color(0xFF216348) : const Color(0xFF875318);
    final latar = telat ? const Color(0xFFFFE6E4) : tugas.selesai ? const Color(0xFFDDF1E4) : const Color(0xFFFFF0D4);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PanelTenggat(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(13)), child: Icon(tugas.selesai ? Icons.task_alt_rounded : Icons.assignment_outlined, color: aksen, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (namaMataKuliah.isNotEmpty) Text(namaMataKuliah, style: TextStyle(color: warna.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(tugas.judul, style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, decoration: tugas.selesai ? TextDecoration.lineThrough : null)),
          ])),
          PopupMenuButton<String>(
            tooltip: 'Opsi tugas',
            enabled: onUbah != null || onHapus != null,
            onSelected: (v) { if (v == 'ubah') { onUbah?.call(); } else if (v == 'hapus') { onHapus?.call(); } },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'ubah', enabled: onUbah != null, child: const ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.edit_outlined), title: Text('Ubah tugas'))),
              PopupMenuItem(value: 'hapus', enabled: onHapus != null, child: ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.delete_outline, color: warna.error), title: Text('Hapus tugas', style: TextStyle(color: warna.error)))),
            ],
          ),
        ]),
        if (tugas.catatan?.trim().isNotEmpty ?? false) ...[
          const SizedBox(height: 12),
          Text(tugas.catatan!, style: TextStyle(color: warna.onSurfaceVariant)),
        ],
        const SizedBox(height: 12),
        Divider(height: 1, color: warna.outlineVariant),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.calendar_today_outlined, size: 15, color: warna.onSurfaceVariant),
            const SizedBox(width: 6),
            Text('Tenggat: ${formatTanggal(tugas.tenggat)}', style: TextStyle(fontSize: 12, color: warna.onSurfaceVariant, fontWeight: FontWeight.w600)),
          ]),
          _LabelStatus(label: tugas.status.label, ikon: tugas.selesai ? Icons.check_circle_outline : Icons.schedule_rounded, warna: tugas.selesai ? const Color(0xFF216348) : const Color(0xFF875318), latar: tugas.selesai ? const Color(0xFFDDF1E4) : const Color(0xFFFFF0D4)),
          if (telat) const _LabelStatus(label: 'Lewat tenggat', ikon: Icons.warning_amber_rounded, warna: Color(0xFFAA3538), latar: Color(0xFFFFE6E4)),
        ]),
      ])),
    );
  }
}

class _LabelStatus extends StatelessWidget {
  const _LabelStatus({required this.label, required this.ikon, required this.warna, required this.latar});
  final String label;
  final IconData ikon;
  final Color warna;
  final Color latar;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(30)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(ikon, color: warna, size: 14), const SizedBox(width: 4), Text(label, style: TextStyle(color: warna, fontSize: 11, fontWeight: FontWeight.w700))]),
  );
}
