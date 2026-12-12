import 'package:flutter/material.dart';

/// Tema lokal UI: tidak mengubah app.dart atau dependensi project.
Widget temaTenggat(BuildContext context, Widget child) {
  final dasar = Theme.of(context);
  final gelap = dasar.brightness == Brightness.dark;
  final warna = ColorScheme.fromSeed(
    seedColor: const Color(0xFF246B52),
    brightness: dasar.brightness,
  ).copyWith(primary: gelap ? const Color(0xFF9AD9BA) : const Color(0xFF246B52));
  final garis = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: warna.outlineVariant),
  );
  return Theme(
    data: dasar.copyWith(
      colorScheme: warna,
      scaffoldBackgroundColor: gelap ? const Color(0xFF151E1A) : const Color(0xFFF4F7F3),
      appBarTheme: AppBarTheme(
        backgroundColor: gelap ? const Color(0xFF151E1A) : const Color(0xFFF4F7F3),
        foregroundColor: warna.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: warna.onSurface, fontSize: 21, fontWeight: FontWeight.w800),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: warna.surface,
        border: garis,
        enabledBorder: garis,
        focusedBorder: garis.copyWith(borderSide: BorderSide(color: warna.primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      )),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: warna.primary,
        foregroundColor: warna.onPrimary,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    child: child,
  );
}

class PanelTenggat extends StatelessWidget {
  const PanelTenggat({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: warna.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.outlineVariant.withValues(alpha: .65)),
      ),
      child: child,
    );
  }
}

class DaftarResponsif extends StatelessWidget {
  const DaftarResponsif({super.key, required this.children, this.lebar = 720, this.bawah = 110, this.form = false});
  final List<Widget> children;
  final double lebar;
  final double bawah;
  final bool form;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: lebar),
        child: form
            ? SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 10, 20, bawah),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              )
            : ListView(
                padding: EdgeInsets.fromLTRB(20, 10, 20, bawah),
                children: children,
              ),
      ),
    ),
  );
}

class KepalaForm extends StatelessWidget {
  const KepalaForm({super.key, required this.ikon, required this.judul, required this.pesan});
  final IconData ikon;
  final String judul;
  final String pesan;
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: tema.colorScheme.primaryContainer, borderRadius: BorderRadius.circular(17)),
          child: Icon(ikon, color: tema.colorScheme.onPrimaryContainer, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(judul, style: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(pesan, style: TextStyle(color: tema.colorScheme.onSurfaceVariant)),
        ])),
      ],
    );
  }
}

class PesanGalat extends StatelessWidget {
  const PesanGalat({super.key, required this.pesan});
  final String pesan;
  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: warna.errorContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.error_outline, color: warna.onErrorContainer),
        const SizedBox(width: 10),
        Expanded(child: Text(pesan, style: TextStyle(color: warna.onErrorContainer))),
      ]),
    );
  }
}

class KeadaanKosong extends StatelessWidget {
  const KeadaanKosong({super.key, required this.ikon, required this.judul, required this.pesan, this.aksi});
  final IconData ikon;
  final String judul;
  final String pesan;
  final Widget? aksi;
  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return PanelTenggat(child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: tema.colorScheme.primaryContainer, shape: BoxShape.circle), child: Icon(ikon, size: 32, color: tema.colorScheme.onPrimaryContainer)),
        const SizedBox(height: 14),
        Text(judul, textAlign: TextAlign.center, style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(pesan, textAlign: TextAlign.center, style: TextStyle(color: tema.colorScheme.onSurfaceVariant)),
        if (aksi != null) ...[const SizedBox(height: 12), aksi!],
      ]),
    ));
  }
}
