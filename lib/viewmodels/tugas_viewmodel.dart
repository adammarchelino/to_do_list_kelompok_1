import 'package:flutter/foundation.dart';

import '../data/repository/mata_kuliah_repository.dart';
import '../data/repository/tugas_repository.dart';
import '../models/mata_kuliah.dart';
import '../models/ringkasan_tugas.dart';
import '../models/status_tugas.dart';
import '../models/tugas.dart';

/// Kondisi tampilan yang dipakai View.
enum StatusMuat { awal, memuat, berhasil, kosong, gagal }

/// State fitur utama. View hanya membaca berkas ini dan memanggil aksinya.
class TugasViewModel extends ChangeNotifier {
  TugasViewModel({
    TugasRepository? tugasRepository,
    MataKuliahRepository? mataKuliahRepository,
  }) : _tugas = tugasRepository ?? TugasRepository(),
       _mataKuliah = mataKuliahRepository ?? MataKuliahRepository();

  final TugasRepository _tugas;
  final MataKuliahRepository _mataKuliah;

  StatusMuat status = StatusMuat.awal;
  String? pesan;
  List<Tugas> daftar = const <Tugas>[];
  List<MataKuliah> daftarMataKuliah = const <MataKuliah>[];
  RingkasanTugas ringkasan = RingkasanTugas.kosong;

  int? filterMataKuliahId;
  StatusTugas? filterStatus;
  String kataKunci = '';

  Future<void> muat() async {
    status = StatusMuat.memuat;
    pesan = null;
    notifyListeners();

    try {
      final hasil = await _tugas.daftar(
        mataKuliahId: filterMataKuliahId,
        status: filterStatus,
        kataKunci: kataKunci,
      );
      daftarMataKuliah = await _mataKuliah.daftar();

      daftar = hasil;
      ringkasan = RingkasanTugas.dari(hasil, DateTime.now());
      status = hasil.isEmpty ? StatusMuat.kosong : StatusMuat.berhasil;
    } on Object {
      status = StatusMuat.gagal;
      pesan = 'Data gagal dimuat. Coba lagi.';
    }

    notifyListeners();
  }

  Future<void> muatUlang() => muat();

  void setFilter({int? mataKuliahId, StatusTugas? statusTugas, String? cari}) {
    filterMataKuliahId = mataKuliahId;
    filterStatus = statusTugas;
    if (cari != null) {
      kataKunci = cari;
    }
  }

  /// Simpan tugas baru atau ubah tugas lama. Kembalian `false` berarti
  /// input tidak valid, dan [pesan] berisi alasannya.
  Future<bool> simpan({
    int? id,
    required int mataKuliahId,
    required String judul,
    String? catatan,
    required DateTime tenggat,
    required StatusTugas statusTugas,
  }) async {
    final judulBersih = judul.trim();
    if (judulBersih.isEmpty) {
      pesan = 'Judul tugas tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    final sekarang = DateTime.now();
    final tugas = Tugas(
      id: id,
      mataKuliahId: mataKuliahId,
      judul: judulBersih,
      catatan: catatan,
      tenggat: tenggat,
      status: statusTugas,
      dibuatPada: sekarang,
      diubahPada: sekarang,
    );

    status = StatusMuat.memuat;
    pesan = null;
    notifyListeners();

    try {
      if (id == null) {
        await _tugas.tambah(tugas);
      } else {
        await _tugas.ubah(tugas);
      }
      await muat();
      return true;
    } on Object {
      status = StatusMuat.gagal;
      pesan = 'Tugas gagal disimpan. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapus(int id) async {
    try {
      await _tugas.hapus(id);
      await muat();
      return true;
    } on Object {
      status = StatusMuat.gagal;
      pesan = 'Tugas gagal dihapus. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> simpanMataKuliah({
    int? id,
    required String nama,
    String? kode,
  }) async {
    final namaBersih = nama.trim();

    if (namaBersih.isEmpty) {
      pesan = 'Nama mata kuliah tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    status = StatusMuat.memuat;
    pesan = null;
    notifyListeners();

    try {
      final mataKuliah = MataKuliah(
        id: id,
        nama: namaBersih,
        kode: kode,
        dibuatPada: id == null
            ? DateTime.now()
            : daftarMataKuliah.firstWhere((item) => item.id == id).dibuatPada,
      );

      if (id == null) {
        await _mataKuliah.tambah(mataKuliah);
      } else {
        await _mataKuliah.ubah(mataKuliah);
      }

      await muat();
      return true;
    } on NamaMataKuliahGanda catch (galat) {
      status = StatusMuat.gagal;
      pesan = galat.toString();
      notifyListeners();
      return false;
    } on Object {
      status = StatusMuat.gagal;
      pesan = 'Mata kuliah gagal disimpan. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  /// Hapus mata kuliah. Kembalian `false` berarti masih ada tugas di dalamnya.
  Future<bool> hapusMataKuliah(int id, {bool hapusTugasIkut = false}) async {
    try {
      final jumlah = await _mataKuliah.hitungTugas(id);
      if (jumlah > 0 && !hapusTugasIkut) {
        pesan = 'Mata kuliah ini masih punya $jumlah tugas.';
        notifyListeners();
        return false;
      }
      await _mataKuliah.hapus(id, hapusTugasIkut: hapusTugasIkut);
      await muat();
      return true;
    } on Object {
      status = StatusMuat.gagal;
      pesan = 'Mata kuliah gagal dihapus. Coba lagi.';
      notifyListeners();
      return false;
    }
  }
}
