import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';
import '../viewmodels/tugas_viewmodel.dart';
import 'widgets/tampilan_tenggat.dart';
import 'widgets/tanggal.dart';

class FormTugasScreen extends StatefulWidget {
  const FormTugasScreen({super.key, this.tugas});
  final Tugas? tugas;

  @override
  State<FormTugasScreen> createState() => _FormTugasScreenState();
}

class _FormTugasScreenState extends State<FormTugasScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _catatan;
  int? _mataKuliahId;
  DateTime? _tenggat;
  late StatusTugas _status;
  bool _menyimpan = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    final tugas = widget.tugas;
    _judul = TextEditingController(text: tugas?.judul ?? '');
    _catatan = TextEditingController(text: tugas?.catatan ?? '');
    _mataKuliahId = tugas?.mataKuliahId;
    _tenggat = tugas?.tenggat;
    _status = tugas?.status ?? StatusTugas.belum;
  }

  @override
  void dispose() {
    _judul.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal(FormFieldState<DateTime> field) async {
    final awal = _tenggat ?? DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(awal.year < 1900 ? awal.year : 1900),
      lastDate: DateTime(awal.year > 2200 ? awal.year : 2200, 12, 31),
      helpText: 'Pilih tenggat tugas',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) => temaTenggat(context, child ?? const SizedBox.shrink()),
    );
    if (!mounted || tanggal == null) return;
    setState(() => _tenggat = tanggal);
    field.didChange(tanggal);
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_form.currentState!.validate()) return;
    final vm = context.read<TugasViewModel>();
    setState(() { _menyimpan = true; _galat = null; });
    final catatan = _catatan.text.trim();
    final berhasil = await vm.simpan(
      id: widget.tugas?.id,
      mataKuliahId: _mataKuliahId!,
      judul: _judul.text.trim(),
      catatan: catatan.isEmpty ? null : catatan,
      tenggat: _tenggat!,
      statusTugas: _status,
    );
    if (!mounted) return;
    setState(() {
      _menyimpan = false;
      if (!berhasil) _galat = vm.pesan ?? 'Tugas gagal disimpan.';
    });
    if (berhasil) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final daftar = context.watch<TugasViewModel>().daftarMataKuliah.where((m) => m.id != null).toList();
    final terpilih = daftar.any((m) => m.id == _mataKuliahId) ? _mataKuliahId : null;
    return temaTenggat(context, PopScope(
      canPop: !_menyimpan,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.tugas == null ? 'Tambah Tugas' : 'Ubah Tugas')),
        body: Form(
          key: _form,
          child: DaftarResponsif(
            lebar: 600, bawah: 32, form: true,
            children: [
              KepalaForm(ikon: Icons.assignment_outlined, judul: widget.tugas == null ? 'Rencanakan tugasmu' : 'Perbarui tugasmu', pesan: 'Isi informasi tugas agar tenggat lebih mudah dipantau.'),
              const SizedBox(height: 24),
              const Text('DETAIL TUGAS', style: TextStyle(fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              PanelTenggat(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextFormField(
                  controller: _judul,
                  enabled: !_menyimpan,
                  decoration: const InputDecoration(labelText: 'Judul tugas *', hintText: 'Contoh: Laporan praktikum', prefixIcon: Icon(Icons.title_rounded)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul tugas wajib diisi.' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: terpilih,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Mata kuliah *', prefixIcon: Icon(Icons.menu_book_outlined)),
                  items: [for (final m in daftar) DropdownMenuItem(value: m.id!, child: Text(m.nama, overflow: TextOverflow.ellipsis))],
                  onChanged: _menyimpan ? null : (v) => setState(() => _mataKuliahId = v),
                  validator: (v) => v == null ? 'Pilih mata kuliah terlebih dahulu.' : null,
                ),
                const SizedBox(height: 16),
                FormField<DateTime>(
                  initialValue: _tenggat,
                  validator: (v) => v == null ? 'Tenggat wajib dipilih.' : null,
                  builder: (field) => InkWell(
                    onTap: _menyimpan ? null : () => _pilihTanggal(field),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Tenggat *', prefixIcon: const Icon(Icons.event_outlined),
                        errorText: field.errorText, suffixIcon: const Icon(Icons.calendar_month_outlined),
                      ),
                      child: Text(_tenggat == null ? 'Pilih tanggal' : formatTanggal(_tenggat!)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<StatusTugas>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status *', prefixIcon: Icon(Icons.flag_outlined)),
                  items: [for (final s in StatusTugas.values) DropdownMenuItem(value: s, child: Text(s.label))],
                  onChanged: _menyimpan ? null : (v) { if (v != null) setState(() => _status = v); },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _catatan, enabled: !_menyimpan, maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Catatan (opsional)', hintText: 'Tambahkan detail atau instruksi tugas...', alignLabelWithHint: true),
                ),
              ])),
              const SizedBox(height: 8),
              const Text('* Wajib diisi', style: TextStyle(fontSize: 12)),
              if (_galat != null) PesanGalat(pesan: _galat!),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _menyimpan ? null : _simpan,
                icon: _menyimpan ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check_rounded),
                label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Tugas'),
              ),
              TextButton(onPressed: _menyimpan ? null : () => Navigator.pop(context), child: const Text('Batal')),
            ],
          ),
        ),
      ),
    ));
  }
}
