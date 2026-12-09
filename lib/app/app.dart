import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../ui/daftar_tugas_screen.dart';
import '../viewmodels/tugas_viewmodel.dart';

/// Kerangka aplikasi: tema, Provider, dan layar awal.
class AplikasiTenggat extends StatelessWidget {
  const AplikasiTenggat({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TugasViewModel>(
      create: (_) => TugasViewModel()..muat(),
      child: MaterialApp(
        title: 'Tenggat',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF2F6F4E),
          useMaterial3: true,
        ),
        home: const DaftarTugasScreen(),
      ),
    );
  }
}
