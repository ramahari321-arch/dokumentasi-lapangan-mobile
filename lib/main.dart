import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/dokumentasi_provider.dart';
import 'screens/galeri_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Mengaktifkan pohon semantik saat dibuka dengan ?a11y=1, sehingga
  // pengujian otomatis dan pembaca layar dapat mengenali label tombol.
  final tanya = Uri.base.queryParameters['a11y'];
  if (tanya == '1') {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DokumentasiProvider(),
      child: MaterialApp(
        title: 'Dokumentasi Lapangan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const GaleriScreen(),
      ),
    );
  }
}
