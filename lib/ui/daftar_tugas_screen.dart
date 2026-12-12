import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ringkasan_tugas.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';
import '../viewmodels/tugas_viewmodel.dart';
import 'daftar_mata_kuliah_screen.dart';
import 'form_tugas_screen.dart';
import 'widgets/dialog_hapus.dart';
import 'widgets/filter_tugas.dart';
import 'widgets/kartu_tugas.dart';
import 'widgets/tampilan_tenggat.dart';

/// Layar utama hanya membaca state dan mengirim tindakan ke ViewModel.
class DaftarTugasScreen extends StatefulWidget {
  const DaftarTugasScreen({super.key});

  @override
  State<DaftarTugasScreen> createState() => _DaftarTugasScreenState();
}

class _DaftarTugasScreenState extends State<DaftarTugasScreen> {
  late final TextEditingController _cari;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    _cari = TextEditingController(text: context.read<TugasViewModel>().kataKunci);
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _filter(int? id, StatusTugas? status, String cari) async {
    final vm = context.read<TugasViewModel>();
    if (_sibuk || vm.status == StatusMuat.memuat) return;
    vm.setFilter(mataKuliahId: id, statusTugas: status, cari: cari.trim());
    await vm.muatUlang();
  }

  Future<void> _mataKuliah() async {
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => const DaftarMataKuliahScreen()));
  }

  Future<void> _form([Tugas? tugas]) async {
    final vm = context.read<TugasViewModel>();
    if (vm.daftarMataKuliah.isEmpty) {
      tampilkanPesan(context, 'Tambahkan mata kuliah terlebih dahulu.');
      await _mataKuliah();
      return;
    }
    final hasil = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => FormTugasScreen(tugas: tugas)));
    if (!mounted || hasil != true) return;
    tampilkanPesan(context, tugas == null ? 'Tugas berhasil ditambahkan.' : 'Tugas berhasil diubah.');
  }

  Future<void> _hapus(Tugas tugas) async {
    final id = tugas.id;
    if (id == null || _sibuk) return;
    final vm = context.read<TugasViewModel>();
    setState(() => _sibuk = true);
    try {
      final setuju = await konfirmasiHapus(context, judul: 'Hapus tugas?', pesan: 'Hapus "${tugas.judul}"? Data tidak dapat dikembalikan.');
      if (!mounted || !setuju) return;
      final berhasil = await vm.hapus(id);
      if (!mounted) return;
      tampilkanPesan(context, berhasil ? 'Tugas berhasil dihapus.' : vm.pesan ?? 'Tugas gagal dihapus.');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TugasViewModel>();
    final memuat = vm.status == StatusMuat.awal || vm.status == StatusMuat.memuat;
    final aktif = !_sibuk && !memuat;
    final siap = aktif && vm.status != StatusMuat.gagal;
    final disaring = vm.filterMataKuliahId != null || vm.filterStatus != null || vm.kataKunci.trim().isNotEmpty;
    final nama = {for (final m in vm.daftarMataKuliah) m.id: m.nama};
    return temaTenggat(context, PopScope(
      canPop: !_sibuk,
      child: Scaffold(
        appBar: AppBar(
          title: const Row(children: [
            Icon(Icons.check_circle_outline_rounded, size: 27),
            SizedBox(width: 8), Text('tenggat.'),
          ]),
          actions: [
            IconButton(onPressed: aktif ? vm.muatUlang : null, icon: const Icon(Icons.refresh_rounded), tooltip: 'Muat ulang'),
            const SizedBox(width: 8),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(onPressed: siap ? () => _form() : null, icon: const Icon(Icons.add_rounded), label: const Text('Tambah tugas')),
        body: DaftarResponsif(children: [
          const Text('RUANG BELAJAR', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 2, fontSize: 11)),
          const SizedBox(height: 6),
          Text('Tugas kuliahmu', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1)),
          const SizedBox(height: 4),
          const Text('Atur tugas, pantau tenggat, selesaikan satu per satu.'),
          const SizedBox(height: 20),
          if (!memuat && vm.status != StatusMuat.gagal) ...[
            _Ringkasan(ringkasan: vm.ringkasan),
            const SizedBox(height: 14),
          ],
          _AksesMataKuliah(jumlah: vm.daftarMataKuliah.length, onTap: aktif ? _mataKuliah : null),
          const SizedBox(height: 22),
          FilterTugas(mataKuliah: vm.daftarMataKuliah, mataKuliahId: vm.filterMataKuliahId, status: vm.filterStatus, pencarian: _cari, aktif: aktif,
            onMataKuliah: (id) => _filter(id, vm.filterStatus, _cari.text),
            onStatus: (s) => _filter(vm.filterMataKuliahId, s, _cari.text),
            onCari: () => _filter(vm.filterMataKuliahId, vm.filterStatus, _cari.text),
            onReset: () { _cari.clear(); _filter(null, null, ''); }),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(child: Text('Daftar tugas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
            if (!memuat && vm.status != StatusMuat.gagal) Text('${vm.daftar.length} tugas'),
          ]),
          const SizedBox(height: 12),
          if (memuat || _sibuk) const LinearProgressIndicator(),
          if (vm.status == StatusMuat.gagal)
            KeadaanKosong(ikon: Icons.error_outline_rounded, judul: 'Belum bisa memuat data', pesan: vm.pesan ?? 'Terjadi kesalahan.', aksi: TextButton.icon(onPressed: aktif ? vm.muatUlang : null, icon: const Icon(Icons.refresh), label: const Text('Coba lagi')))
          else if (vm.status == StatusMuat.kosong)
            KeadaanKosong(
              ikon: disaring ? Icons.search_off_rounded : Icons.task_alt_rounded,
              judul: disaring ? 'Tugas tidak ditemukan' : 'Siap mulai produktif?',
              pesan: disaring ? 'Coba kata kunci atau filter lain.' : 'Tambahkan tugas pertamamu agar tenggat tidak terlewat.',
              aksi: TextButton(onPressed: !siap ? null : disaring ? () { _cari.clear(); _filter(null, null, ''); } : () => _form(), child: Text(disaring ? 'Reset filter' : 'Tambah tugas')),
            )
          else if (vm.status == StatusMuat.berhasil)
            for (final t in vm.daftar)
              KartuTugas(tugas: t, namaMataKuliah: nama[t.mataKuliahId] ?? 'Mata kuliah tidak ditemukan', onUbah: siap && t.id != null ? () => _form(t) : null, onHapus: siap && t.id != null ? () => _hapus(t) : null),
        ]),
      ),
    ));
  }
}

class _AksesMataKuliah extends StatelessWidget {
  const _AksesMataKuliah({required this.jumlah, required this.onTap});
  final int jumlah;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Material(
      color: warna.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: warna.outlineVariant)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: warna.primaryContainer, borderRadius: BorderRadius.circular(13)), child: Icon(Icons.menu_book_rounded, color: warna.onPrimaryContainer)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Mata kuliah', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text('$jumlah mata kuliah terdaftar', style: TextStyle(color: warna.onSurfaceVariant, fontSize: 12)),
          ])),
          const Icon(Icons.arrow_forward_ios_rounded, size: 17),
        ]),
      )),
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.ringkasan});
  final RingkasanTugas ringkasan;

  @override
  Widget build(BuildContext context) {
    final total = ringkasan.belumSelesai + ringkasan.selesai;
    final progres = total == 0 ? 0.0 : ringkasan.selesai / total;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF16483B), Color(0xFF287457)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [Icon(Icons.insights_rounded, color: Color(0xFFD4F0DE), size: 19), SizedBox(width: 8), Expanded(child: Text('PROGRES BELAJAR', style: TextStyle(color: Color(0xFFD4F0DE), fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w700)))]),
          const SizedBox(height: 12),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, children: [
            Text('${(progres * 100).round()}%', style: const TextStyle(fontSize: 42, height: 1.1, color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: -2)),
            Text('${ringkasan.selesai} dari $total tugas selesai', style: const TextStyle(color: Color(0xFFE3F3E9))),
          ]),
          const SizedBox(height: 16),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progres, minHeight: 9, backgroundColor: const Color(0xFF487D68), valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFBDEAC8)))),
          const SizedBox(height: 10),
          const Text('Ringkasan berdasarkan daftar yang ditampilkan.', style: TextStyle(color: Color(0xFFD4F0DE), fontSize: 11)),
        ]),
      ),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (context, constraints) {
        final lebar = constraints.maxWidth;
        final kolom = lebar < 300 || MediaQuery.textScalerOf(context).scale(12) > 16 ? 1 : 3;
        final ukuran = (lebar - (kolom - 1) * 8) / kolom;
        return Wrap(spacing: 8, runSpacing: 8, children: [
          SizedBox(width: ukuran, child: _Stat(label: 'Belum selesai', nilai: ringkasan.belumSelesai, ikon: Icons.schedule_rounded, warna: const Color(0xFF875318), latar: const Color(0xFFFFF0D4))),
          SizedBox(width: ukuran, child: _Stat(label: 'Lewat tenggat', nilai: ringkasan.lewatTenggat, ikon: Icons.flag_outlined, warna: const Color(0xFFAA3538), latar: const Color(0xFFFFE6E4))),
          SizedBox(width: ukuran, child: _Stat(label: 'Selesai', nilai: ringkasan.selesai, ikon: Icons.task_alt_rounded, warna: const Color(0xFF216348), latar: const Color(0xFFDDF1E4))),
        ]);
      }),
    ]);
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.nilai, required this.ikon, required this.warna, required this.latar});
  final String label;
  final int nilai;
  final IconData ikon;
  final Color warna;
  final Color latar;
  @override
  Widget build(BuildContext context) => PanelTenggat(
    padding: const EdgeInsets.all(10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(10)), child: Icon(ikon, color: warna, size: 19)),
      const SizedBox(height: 9),
      Text('$nilai', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );
}
