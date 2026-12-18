import 'dart:typed_data';

/// Model data untuk satu foto dokumentasi lapangan.
///
/// Pada versi web [pathFoto] hanya identitas berkas (nama/URI), sedangkan
/// isi foto dibaca ke [bytes] agar dapat ditampilkan lewat `Image.memory`
/// di Chrome maupun perangkat Android/iOS.
class FotoDokumentasi {
  final String id;
  final String pathFoto;
  final String judul;
  final DateTime waktuAmbil;
  final Uint8List bytes;

  const FotoDokumentasi({
    required this.id,
    required this.pathFoto,
    required this.judul,
    required this.waktuAmbil,
    required this.bytes,
  });

  /// Membuat [FotoDokumentasi] baru dari hasil tangkapan kamera/galeri.
  factory FotoDokumentasi.dariBerkas({
    required Uint8List bytes,
    required String pathFoto,
    DateTime? waktu,
  }) {
    final sekarang = waktu ?? DateTime.now();
    return FotoDokumentasi(
      id: sekarang.microsecondsSinceEpoch.toString(),
      pathFoto: pathFoto,
      judul: 'Foto ${_formatTanggal(sekarang)}',
      waktuAmbil: sekarang,
      bytes: bytes,
    );
  }

  static String _formatTanggal(DateTime waktu) {
    String dua(int nilai) => nilai.toString().padLeft(2, '0');
    return '${dua(waktu.day)}-${dua(waktu.month)}-${waktu.year} '
        '${dua(waktu.hour)}:${dua(waktu.minute)}';
  }

  /// Copy with untuk update sebagian, misalnya mengganti judul.
  FotoDokumentasi copyWith({
    String? id,
    String? pathFoto,
    String? judul,
    DateTime? waktuAmbil,
    Uint8List? bytes,
  }) {
    return FotoDokumentasi(
      id: id ?? this.id,
      pathFoto: pathFoto ?? this.pathFoto,
      judul: judul ?? this.judul,
      waktuAmbil: waktuAmbil ?? this.waktuAmbil,
      bytes: bytes ?? this.bytes,
    );
  }
}
