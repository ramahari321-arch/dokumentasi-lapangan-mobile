import 'dart:convert';
import 'dart:typed_data';

import 'package:dokumentasi_lapangan/main.dart';
import 'package:dokumentasi_lapangan/models/foto_dokumentasi.dart';
import 'package:dokumentasi_lapangan/providers/dokumentasi_provider.dart';
import 'package:dokumentasi_lapangan/screens/detail_foto_screen.dart';
import 'package:dokumentasi_lapangan/screens/galeri_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// PNG 1x1 transparan untuk pengujian tanpa berkas nyata.
final Uint8List pngKosong = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

FotoDokumentasi buatFoto({
  required String id,
  required String judul,
  required DateTime waktu,
}) {
  return FotoDokumentasi(
    id: id,
    pathFoto: '$id.png',
    judul: judul,
    waktuAmbil: waktu,
    bytes: pngKosong,
  );
}

Future<void> pumpGaleri(WidgetTester tester, DokumentasiProvider provider) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: provider,
      child: const MaterialApp(home: GaleriScreen()),
    ),
  );
}

void main() {
  testWidgets('galeri kosong membuka pilihan sumber foto', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Belum ada foto dokumentasi'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah foto'));
    await tester.pumpAndSettle();
    expect(find.text('Ambil dari Kamera'), findsOneWidget);
    expect(find.text('Pilih dari Galeri'), findsOneWidget);
    expect(find.text('Kamera Langsung'), findsOneWidget);
  });

  test('provider: tambah, ubah judul, hapus banyak', () {
    final provider = DokumentasiProvider();
    var notifikasi = 0;
    provider.addListener(() => notifikasi++);
    provider.tambahFoto(
      buatFoto(id: '1', judul: 'Pos A', waktu: DateTime(2026, 12, 10)),
    );
    provider.tambahFoto(
      buatFoto(id: '2', judul: 'Pos B', waktu: DateTime(2026, 12, 11)),
    );
    expect(provider.daftarFoto.length, 2);

    provider.ubahJudul('1', 'Pos A Baru');
    expect(
      provider.daftarFoto.firstWhere((foto) => foto.id == '1').judul,
      'Pos A Baru',
    );

    provider.hapusBanyak({'1', '2'});
    expect(provider.kosong, isTrue);
    expect(notifikasi, 4);
  });

  testWidgets('pencarian dan pengurutan memfilter daftar', (tester) async {
    final provider = DokumentasiProvider()
      ..tambahFoto(
        buatFoto(id: '1', judul: 'Jembatan', waktu: DateTime(2026, 12, 10)),
      )
      ..tambahFoto(
        buatFoto(id: '2', judul: 'Gudang', waktu: DateTime(2026, 12, 11)),
      );
    await pumpGaleri(tester, provider);

    await tester.enterText(find.byType(TextField).first, 'gud');
    await tester.pump();
    expect(find.text('Gudang'), findsOneWidget);
    expect(find.text('Jembatan'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pump();
    expect(find.text('Foto tidak ditemukan'), findsOneWidget);
  });

  testWidgets('long press menyeleksi lalu ubah judul', (tester) async {
    final provider = DokumentasiProvider()
      ..tambahFoto(
        buatFoto(id: '1', judul: 'Jembatan', waktu: DateTime(2026, 12, 10)),
      );
    await pumpGaleri(tester, provider);

    await tester.longPress(find.text('Jembatan'));
    await tester.pumpAndSettle();
    expect(find.text('1 foto terpilih'), findsOneWidget);

    await tester.tap(find.byTooltip('Ubah judul'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Jembatan Sungai');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(provider.daftarFoto.first.judul, 'Jembatan Sungai');
    expect(find.text('Jembatan Sungai'), findsOneWidget);
  });

  testWidgets('hapus banyak foto setelah konfirmasi', (tester) async {
    final provider = DokumentasiProvider()
      ..tambahFoto(
        buatFoto(id: '1', judul: 'A', waktu: DateTime(2026, 12, 10)),
      )
      ..tambahFoto(
        buatFoto(id: '2', judul: 'B', waktu: DateTime(2026, 12, 11)),
      );
    await pumpGaleri(tester, provider);

    await tester.longPress(find.text('A'));
    await tester.pump();
    await tester.tap(find.text('B'));
    await tester.pump();
    expect(find.text('2 foto terpilih'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus terpilih'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(provider.kosong, isTrue);
  });

  testWidgets('detail menampilkan watermark dan zoom', (tester) async {
    final foto = buatFoto(
      id: '1',
      judul: 'Pos A',
      waktu: DateTime(2026, 12, 10, 14, 30),
    );
    final provider = DokumentasiProvider()..tambahFoto(foto);
    await pumpGaleri(tester, provider);

    await tester.tap(find.text('Pos A'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailFotoScreen), findsOneWidget);
    expect(find.text('Diambil pada 10-12-2026 14:30'), findsWidgets);

    await tester.tap(find.byTooltip('Sembunyikan watermark'));
    await tester.pump();
    expect(find.text('Diambil pada 10-12-2026 14:30'), findsOneWidget);

    await tester.tap(find.text('Perbesar foto'));
    await tester.pump();
    expect(find.text('Perkecil foto'), findsOneWidget);
  });
}
