import 'package:flutter/material.dart';
import '../../models/mata_kuliah.dart';
import '../../models/status_tugas.dart';
import 'tampilan_tenggat.dart';

class FilterTugas extends StatelessWidget {
  const FilterTugas({super.key, required this.mataKuliah, required this.mataKuliahId, required this.status, required this.pencarian, required this.aktif, required this.onMataKuliah, required this.onStatus, required this.onCari, required this.onReset});
  final List<MataKuliah> mataKuliah;
  final int? mataKuliahId;
  final StatusTugas? status;
  final TextEditingController pencarian;
  final bool aktif;
  final ValueChanged<int?> onMataKuliah;
  final ValueChanged<StatusTugas?> onStatus;
  final VoidCallback onCari;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final id = mataKuliah.any((m) => m.id == mataKuliahId) ? mataKuliahId : null;
    return PanelTenggat(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const Expanded(child: Text('Cari & filter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
        TextButton(onPressed: aktif ? onReset : null, child: const Text('Reset filter')),
      ]),
      const SizedBox(height: 8),
      TextField(
        controller: pencarian, enabled: aktif,
        textInputAction: TextInputAction.search,
        onSubmitted: aktif ? (_) => onCari() : null,
        decoration: InputDecoration(
          hintText: 'Cari judul tugas...', prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: IconButton(onPressed: aktif ? onCari : null, icon: const Icon(Icons.arrow_forward_rounded), tooltip: 'Cari'),
        ),
      ),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (context, ukuran) {
        final bidangMataKuliah = InputDecorator(
          decoration: const InputDecoration(labelText: 'Mata kuliah', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
          child: DropdownButtonHideUnderline(child: DropdownButton<int>(
            value: id ?? 0, isExpanded: true,
            items: [const DropdownMenuItem(value: 0, child: Text('Semua mata kuliah', overflow: TextOverflow.ellipsis)), for (final m in mataKuliah) if (m.id != null) DropdownMenuItem(value: m.id!, child: Text(m.nama, overflow: TextOverflow.ellipsis))],
            onChanged: aktif ? (v) => onMataKuliah(v == 0 ? null : v) : null,
          )),
        );
        final bidangStatus = InputDecorator(
          decoration: const InputDecoration(labelText: 'Status', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
          child: DropdownButtonHideUnderline(child: DropdownButton<String>(
            value: status?.nilai ?? 'semua', isExpanded: true,
            items: [const DropdownMenuItem(value: 'semua', child: Text('Semua status')), for (final s in StatusTugas.values) DropdownMenuItem(value: s.nilai, child: Text(s.label, overflow: TextOverflow.ellipsis))],
            onChanged: aktif ? (v) => onStatus(v == null || v == 'semua' ? null : StatusTugas.dariNilai(v)) : null,
          )),
        );
        return ukuran.maxWidth < 320 || MediaQuery.textScalerOf(context).scale(12) > 16
          ? Column(children: [bidangMataKuliah, const SizedBox(height: 10), bidangStatus])
          : Row(children: [Expanded(child: bidangMataKuliah), const SizedBox(width: 10), Expanded(child: bidangStatus)]);
      }),
    ]));
  }
}
