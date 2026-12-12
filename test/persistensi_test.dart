
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:to_do_list_kelompok_1/data/data_contoh.dart';
import 'package:to_do_list_kelompok_1/data/local/app_database.dart';
import 'package:to_do_list_kelompok_1/data/repository/mata_kuliah_repository.dart';
import 'package:to_do_list_kelompok_1/data/repository/tugas_repository.dart';
import 'package:to_do_list_kelompok_1/models/mata_kuliah.dart';
import 'package:to_do_list_kelompok_1/models/status_tugas.dart';
import 'package:to_do_list_kelompok_1/models/tugas.dart';

void main() {
  const namaDatabase = 'persistensi_test.db';

  late AppDatabase database;
  late MataKuliahRepository mataKuliahRepository;
  late TugasRepository tugasRepository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = AppDatabase(namaBasisData: namaDatabase);

    mataKuliahRepository = MataKuliahRepository(
      database: database,
    );

    tugasRepository = TugasRepository(
      database: database,
    );
  });

  tearDown(() async {
    await database.tutup();
    final lokasi = await getDatabasesPath();
    await deleteDatabase('$lokasi/$namaDatabase');
  });

  group('Pengujian Persistensi Database', () {
    test('Data mata kuliah dan tugas tetap tersimpan '
        'setelah database dibuka kembali', () async {
      final sekarang = DateTime.now();

      final idMataKuliah = await mataKuliahRepository.tambah(
        MataKuliah(
          nama: 'Basis Data',
          kode: 'BD',
          dibuatPada: sekarang,
        ),
      );

      await tugasRepository.tambah(
        Tugas(
          mataKuliahId: idMataKuliah,
          judul: 'Membuat ERD',
          catatan: 'Tugas praktikum basis data',
          tenggat: sekarang.add(const Duration(days: 3)),
          status: StatusTugas.belum,
          dibuatPada: sekarang,
          diubahPada: sekarang,
        ),
      );

      await database.tutup();
      database = AppDatabase(namaBasisData: namaDatabase);

      mataKuliahRepository = MataKuliahRepository(
        database: database,
      );

      tugasRepository = TugasRepository(
        database: database,
      );

      final daftarMataKuliah =
          await mataKuliahRepository.daftar();

      final daftarTugas = await tugasRepository.daftar();

      expect(daftarMataKuliah.length, 1);
      expect(daftarTugas.length, 1);

      expect(daftarMataKuliah.first.nama, 'Basis Data');
      expect(daftarTugas.first.judul, 'Membuat ERD');

      expect(
        daftarTugas.first.mataKuliahId,
        daftarMataKuliah.first.id,
      );
    });

    test('Mata kuliah yang memiliki tugas tidak bisa '
        'dihapus langsung', () async {
      final sekarang = DateTime.now();

      final id = await mataKuliahRepository.tambah(
        MataKuliah(
          nama: 'Pemrograman Web Lanjut',
          kode: 'PWL',
          dibuatPada: sekarang,
        ),
      );
      await tugasRepository.tambah(
        Tugas(
          mataKuliahId: id,
          judul: 'Praktikum Laravel',
          catatan: 'Mengerjakan CRUD',
          tenggat: sekarang.add(const Duration(days: 5)),
          status: StatusTugas.belum,
          dibuatPada: sekarang,
          diubahPada: sekarang,
        ),
      );

      await expectLater(
        mataKuliahRepository.hapus(id),
        throwsA(isA<DatabaseException>()),
      );

      final daftarMataKuliah =
          await mataKuliahRepository.daftar();

      final daftarTugas = await tugasRepository.daftar();

      expect(daftarMataKuliah.length, 1);
      expect(daftarTugas.length, 1);
    });

    test('Data contoh hanya dimasukkan satu kali', () async {
      final seeder = DataContohSeeder(database: database);
      final pertama = await seeder.isiJikaKosong();
      final kedua = await seeder.isiJikaKosong();

      expect(pertama, isTrue);
      expect(kedua, isFalse);

      final daftarMataKuliah =
          await mataKuliahRepository.daftar();

      final daftarTugas = await tugasRepository.daftar();

      expect(daftarMataKuliah.length, 4);
      expect(daftarTugas.length, 4);
    });
  });
}
