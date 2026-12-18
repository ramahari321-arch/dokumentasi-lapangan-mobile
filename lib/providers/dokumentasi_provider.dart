import 'package:flutter/foundation.dart';

import '../models/foto_dokumentasi.dart';
import '../services/kamera_service.dart';

/// State galeri foto dokumentasi.
///
/// Menyimpan daftar [FotoDokumentasi] di memori dan memberi tahu UI melalui
/// [notifyListeners] setiap ada foto ditambah, diubah, atau dihapus.
class DokumentasiProvider extends ChangeNotifier {
  DokumentasiProvider({KameraService? kameraService})
      : _kameraService = kameraService ?? KameraService();

  final KameraService _kameraService;
  final List<FotoDokumentasi> _daftarFoto = [];
  bool _sedangMemuat = false;

  List<FotoDokumentasi> get daftarFoto => List.unmodifiable(_daftarFoto);
  bool get sedangMemuat => _sedangMemuat;
  bool get kosong => _daftarFoto.isEmpty;

  /// Mengambil foto dari kamera lalu menambahkannya ke galeri.
  Future<bool> tambahDariKamera() {
    return _tambahFoto(_kameraService.ambilDariKamera);
  }

  /// Memilih foto dari galeri lalu menambahkannya ke galeri.
  Future<bool> tambahDariGaleri() {
    return _tambahFoto(_kameraService.pilihDariGaleri);
  }

  Future<bool> _tambahFoto(
    Future<FotoDokumentasi?> Function() ambilFoto,
  ) async {
    _sedangMemuat = true;
    notifyListeners();
    try {
      final foto = await ambilFoto();
      if (foto == null) return false;
      _daftarFoto.insert(0, foto);
      return true;
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Menambahkan foto yang sudah terbentuk, misalnya dari kamera langsung.
  void tambahFoto(FotoDokumentasi foto) {
    _daftarFoto.insert(0, foto);
    notifyListeners();
  }

  /// Menghapus foto dengan [id] tertentu dari galeri.
  void hapusFoto(String id) {
    _daftarFoto.removeWhere((foto) => foto.id == id);
    notifyListeners();
  }

  /// Menghapus semua foto dengan id pada [ids].
  void hapusBanyak(Set<String> ids) {
    _daftarFoto.removeWhere((foto) => ids.contains(foto.id));
    notifyListeners();
  }

  /// Mengganti judul foto dengan [id] tertentu.
  void ubahJudul(String id, String judulBaru) {
    final indeks = _daftarFoto.indexWhere((foto) => foto.id == id);
    if (indeks == -1) return;
    _daftarFoto[indeks] = _daftarFoto[indeks].copyWith(judul: judulBaru);
    notifyListeners();
  }
}
