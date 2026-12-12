import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mata_kuliah.dart';
import '../viewmodels/tugas_viewmodel.dart';
import 'form_mata_kuliah_screen.dart';
import 'widgets/dialog_hapus.dart';
import 'widgets/tampilan_tenggat.dart';

class DaftarMataKuliahScreen extends StatefulWidget {
  const DaftarMataKuliahScreen({super.key});

  @override
  State<DaftarMataKuliahScreen> createState() => _DaftarMataKuliahScreenState();
}

class _DaftarMataKuliahScreenState extends State<DaftarMataKuliahScreen> {
  bool _sibuk = false;

  Future<void> _form([MataKuliah? mataKuliah]) async {
    final hasil = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => FormMataKuliahScreen(mataKuliah: mataKuliah)));
    if (!mounted || hasil != true) return;
    tampilkanPesan(context, 'Mata kuliah berhasil disimpan.');
  }

  Future<void> _hapus(MataKuliah mataKuliah) async {
    final id = mataKuliah.id;
    if (id == null || _sibuk) return;
    final vm = context.read<TugasViewModel>();
    setState(() => _sibuk = true);
    try {
      final setuju = await konfirmasiHapus(context,
        judul: 'Hapus mata kuliah?', pesan: 'Hapus "${mataKuliah.nama}"? Data tidak dapat dikembalikan.');
      if (!mounted || !setuju) return;
      var berhasil = await vm.hapusMataKuliah(id);
      if (!mounted) return;
      // Kontrak VM saat ini membedakan konflik relasi melalui pesan ini.
      if (!berhasil && (vm.pesan?.startsWith('Mata kuliah ini masih punya ') ?? false)) {
        final ikut = await konfirmasiHapus(context,
          judul: 'Hapus semua tugas juga?',
          pesan: '${vm.pesan}\nSemua tugas pada mata kuliah ini akan ikut dihapus secara permanen.',
          label: 'Hapus semua');
        if (!mounted || !ikut) return;
        berhasil = await vm.hapusMataKuliah(id, hapusTugasIkut: true);
        if (!mounted) return;
      }
      if (berhasil && vm.filterMataKuliahId == id) {
        vm.setFilter(mataKuliahId: null, statusTugas: vm.filterStatus, cari: vm.kataKunci);
        await vm.muatUlang();
        if (!mounted) return;
      }
      tampilkanPesan(context, berhasil ? 'Mata kuliah berhasil dihapus.' : vm.pesan ?? 'Mata kuliah gagal dihapus.');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TugasViewModel>();
    final memuat = vm.status == StatusMuat.awal || vm.status == StatusMuat.memuat;
    final nonaktif = _sibuk || memuat;
    return temaTenggat(context, PopScope(
      canPop: !_sibuk,
      child: Scaffold(
        appBar: AppBar(title: const Text('Mata Kuliah'), actions: [IconButton(onPressed: nonaktif ? null : vm.muatUlang, tooltip: 'Muat ulang', icon: const Icon(Icons.refresh_rounded))]),
        floatingActionButton: FloatingActionButton.extended(onPressed: nonaktif || vm.status == StatusMuat.gagal ? null : () => _form(), icon: const Icon(Icons.add_rounded), label: const Text('Tambah mata kuliah')),
        body: DaftarResponsif(children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF16483B), Color(0xFF287457)]), borderRadius: BorderRadius.circular(24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.auto_stories_rounded, color: Color(0xFFD4F0DE), size: 30),
              const SizedBox(height: 12),
              const Text('Ruang kuliahmu', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('Kelompokkan tugas berdasarkan mata kuliah.', style: TextStyle(color: Color(0xFFD4F0DE))),
              const SizedBox(height: 16),
              Text('${vm.daftarMataKuliah.length} mata kuliah terdaftar', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ]),
          ),
          const SizedBox(height: 24),
          const Text('Daftar mata kuliah', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (nonaktif) const LinearProgressIndicator(),
          if (vm.status == StatusMuat.gagal)
            KeadaanKosong(ikon: Icons.error_outline, judul: 'Data gagal dimuat', pesan: vm.pesan ?? 'Silakan coba lagi.', aksi: TextButton(onPressed: nonaktif ? null : vm.muatUlang, child: const Text('Coba lagi')))
          else if (!memuat && vm.daftarMataKuliah.isEmpty)
            KeadaanKosong(ikon: Icons.menu_book_outlined, judul: 'Belum ada mata kuliah', pesan: 'Tambahkan mata kuliah untuk mulai mengatur tugas.', aksi: TextButton(onPressed: nonaktif ? null : () => _form(), child: const Text('Tambah mata kuliah')))
          else
            for (final m in vm.daftarMataKuliah)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: _KartuMataKuliah(mataKuliah: m, onUbah: nonaktif || m.id == null ? null : () => _form(m), onHapus: nonaktif || m.id == null ? null : () => _hapus(m))),
        ]),
      ),
    ));
  }
}

class _KartuMataKuliah extends StatelessWidget {
  const _KartuMataKuliah({required this.mataKuliah, this.onUbah, this.onHapus});
  final MataKuliah mataKuliah;
  final VoidCallback? onUbah;
  final VoidCallback? onHapus;
  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return PanelTenggat(child: Row(children: [
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: warna.primaryContainer, borderRadius: BorderRadius.circular(14)), child: Icon(Icons.menu_book_rounded, color: warna.onPrimaryContainer)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(mataKuliah.nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(mataKuliah.kode?.trim().isNotEmpty == true ? mataKuliah.kode! : 'Tanpa kode', style: TextStyle(color: warna.onSurfaceVariant, fontSize: 12)),
      ])),
      PopupMenuButton<String>(tooltip: 'Opsi mata kuliah', enabled: onUbah != null || onHapus != null,
        onSelected: (v) { if (v == 'ubah') { onUbah?.call(); } else if (v == 'hapus') { onHapus?.call(); } },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'ubah', enabled: onUbah != null, child: const ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.edit_outlined), title: Text('Ubah mata kuliah'))),
          PopupMenuItem(value: 'hapus', enabled: onHapus != null, child: ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: Icon(Icons.delete_outline, color: warna.error), title: Text('Hapus mata kuliah', style: TextStyle(color: warna.error)))),
        ],
      ),
    ]));
  }
}
