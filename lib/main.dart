import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'app/app.dart';
import 'data/data_contoh.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // sqflite bawaan hanya untuk Android/iOS. Di web pakai SQLite versi wasm.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Isi data contoh bila database masih kosong, sebelum data tugas dimuat.
  await DataContohSeeder().isiJikaKosong();

  runApp(const AplikasiTenggat());
}
