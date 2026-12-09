import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ringkasan_tugas.dart';
import '../viewmodels/tugas_viewmodel.dart';
import 'widgets/kartu_tugas.dart';

/// Layar utama. Hanya menampilkan state ViewModel.
class DaftarTugasScreen extends StatelessWidget {
  const DaftarTugasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TugasViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenggat'),
        actions: <Widget>[
          IconButton(
            onPressed: viewModel.muatUlang,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: switch (viewModel.status) {
        StatusMuat.awal || StatusMuat.memuat => const Center(
            child: CircularProgressIndicator(),
          ),
        StatusMuat.gagal => _Pesan(
            ikon: Icons.error_outline,
            judul: viewModel.pesan ?? 'Terjadi kesalahan.',
          ),
        StatusMuat.kosong => const _Pesan(
            ikon: Icons.inbox_outlined,
            judul: 'Belum ada tugas.',
          ),
        StatusMuat.berhasil => Column(
            children: <Widget>[
              _Ringkasan(ringkasan: viewModel.ringkasan),
              Expanded(
                child: ListView.builder(
                  itemCount: viewModel.daftar.length,
                  itemBuilder: (context, index) {
                    return KartuTugas(tugas: viewModel.daftar[index]);
                  },
                ),
              ),
            ],
          ),
      },
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.ringkasan});

  final RingkasanTugas ringkasan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text('Belum selesai: ${ringkasan.belumSelesai}'),
          Text('Lewat tenggat: ${ringkasan.lewatTenggat}'),
          Text('Selesai: ${ringkasan.selesai}'),
        ],
      ),
    );
  }
}

class _Pesan extends StatelessWidget {
  const _Pesan({required this.ikon, required this.judul});

  final IconData ikon;
  final String judul;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(ikon, size: 48),
            const SizedBox(height: 12),
            Text(judul, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
