import 'package:flutter/material.dart';
import 'tampilan_tenggat.dart';

Future<bool> konfirmasiHapus(
  BuildContext context, {
  required String judul,
  required String pesan,
  String label = 'Hapus',
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => temaTenggat(context, AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          icon: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, shape: BoxShape.circle),
            child: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.onErrorContainer, size: 30),
          ),
          title: Text(judul, style: const TextStyle(fontWeight: FontWeight.w800)),
          content: Text(pesan),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(label),
            ),
          ],
        )),
      ) ??
      false;
}

void tampilkanPesan(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))));
}
