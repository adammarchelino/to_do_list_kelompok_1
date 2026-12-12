import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mata_kuliah.dart';
import '../viewmodels/tugas_viewmodel.dart';
import 'widgets/tampilan_tenggat.dart';

class FormMataKuliahScreen extends StatefulWidget {
  const FormMataKuliahScreen({super.key, this.mataKuliah});
  final MataKuliah? mataKuliah;

  @override
  State<FormMataKuliahScreen> createState() => _FormMataKuliahScreenState();
}

class _FormMataKuliahScreenState extends State<FormMataKuliahScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _kode;
  bool _menyimpan = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.mataKuliah?.nama ?? '');
    _kode = TextEditingController(text: widget.mataKuliah?.kode ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _kode.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_form.currentState!.validate()) return;
    final vm = context.read<TugasViewModel>();
    setState(() { _menyimpan = true; _galat = null; });
    final kode = _kode.text.trim();
    final berhasil = await vm.simpanMataKuliah(
      id: widget.mataKuliah?.id,
      nama: _nama.text.trim(),
      kode: kode.isEmpty ? null : kode,
    );
    if (!mounted) return;
    setState(() {
      _menyimpan = false;
      if (!berhasil) _galat = vm.pesan ?? 'Mata kuliah gagal disimpan.';
    });
    if (berhasil) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return temaTenggat(context, PopScope(
      canPop: !_menyimpan,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.mataKuliah == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah')),
        body: Form(
          key: _form,
          child: DaftarResponsif(
            lebar: 600, bawah: 32, form: true,
            children: [
              KepalaForm(ikon: Icons.auto_stories_rounded, judul: widget.mataKuliah == null ? 'Tambahkan mata kuliah' : 'Perbarui mata kuliah', pesan: 'Atur kelompok tugas supaya lebih mudah ditemukan.'),
              const SizedBox(height: 24),
              const Text('INFORMASI MATA KULIAH', style: TextStyle(fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              PanelTenggat(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(
                  controller: _nama, enabled: !_menyimpan,
                  decoration: const InputDecoration(labelText: 'Nama mata kuliah *', hintText: 'Contoh: Basis Data Lanjut', prefixIcon: Icon(Icons.menu_book_outlined)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama mata kuliah wajib diisi.' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(controller: _kode, enabled: !_menyimpan, decoration: const InputDecoration(labelText: 'Kode (opsional)', hintText: 'Contoh: BDL', prefixIcon: Icon(Icons.tag_rounded))),
              ])),
              const SizedBox(height: 8),
              const Text('* Wajib diisi', style: TextStyle(fontSize: 12)),
              if (_galat != null) PesanGalat(pesan: _galat!),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _menyimpan ? null : _simpan,
                icon: _menyimpan ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check_rounded),
                label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Mata Kuliah'),
              ),
              TextButton(onPressed: _menyimpan ? null : () => Navigator.pop(context), child: const Text('Batal')),
            ],
          ),
        ),
      ),
    ));
  }
}
