import 'package:image_picker/image_picker.dart';

import '../models/foto_dokumentasi.dart';

/// Service akses kamera dan galeri perangkat.
///
/// Hasil tangkapan dikompresi dengan [maxWidth] dan [imageQuality]
/// agar berkas foto tidak terlalu besar. Method mengembalikan
/// [FotoDokumentasi] atau null apabila pengguna membatalkan.
class KameraService {
  KameraService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  static const double _lebarMaksimum = 1600;
  static const int _kualitasGambar = 85;

  /// Mengambil foto baru dari kamera perangkat.
  ///
  /// Di web, pickImage(camera) membuka pemilih berkas bawaan browser.
  Future<FotoDokumentasi?> ambilDariKamera() {
    return _ambil(ImageSource.camera);
  }

  /// Memilih foto yang sudah ada dari galeri perangkat.
  Future<FotoDokumentasi?> pilihDariGaleri() {
    return _ambil(ImageSource.gallery);
  }

  Future<FotoDokumentasi?> _ambil(ImageSource sumber) async {
    final XFile? hasil = await _picker.pickImage(
      source: sumber,
      maxWidth: _lebarMaksimum,
      imageQuality: _kualitasGambar,
    );
    if (hasil == null) return null;
    final bytes = await hasil.readAsBytes();
    return FotoDokumentasi.dariBerkas(bytes: bytes, pathFoto: hasil.path);
  }
}
