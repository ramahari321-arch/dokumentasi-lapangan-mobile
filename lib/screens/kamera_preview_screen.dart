import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';

/// Pratinjau kamera langsung di dalam aplikasi (Latihan 4).
///
/// Pada web, pratinjau memakai webcam yang diizinkan browser. Pada
/// emulator Android, pratinjau dapat terbatas; physical device dianjurkan.
class KameraPreviewScreen extends StatefulWidget {
  const KameraPreviewScreen({super.key});

  @override
  State<KameraPreviewScreen> createState() => _KameraPreviewScreenState();
}

class _KameraPreviewScreenState extends State<KameraPreviewScreen>
    with WidgetsBindingObserver {
  CameraController? _kontroler;
  bool _memuat = true;
  bool _mengambil = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _inisialisasi();
  }

  Future<void> _inisialisasi() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final kamera = await availableCameras();
      if (kamera.isEmpty) {
        throw CameraException('tanpa-kamera', 'Kamera tidak tersedia');
      }
      final belakang = kamera.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => kamera.first,
      );
      final kontroler = CameraController(
        belakang,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await kontroler.initialize();
      if (!mounted) {
        await kontroler.dispose();
        return;
      }
      setState(() {
        _kontroler = kontroler;
        _memuat = false;
      });
    } on CameraException catch (galat) {
      if (!mounted) return;
      setState(() {
        _galat = galat.description ?? galat.code;
        _memuat = false;
      });
    } catch (galat) {
      if (!mounted) return;
      setState(() {
        _galat = 'Kamera tidak dapat dibuka: $galat';
        _memuat = false;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final kontroler = _kontroler;
    if (kontroler == null || !kontroler.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      kontroler.dispose();
      _kontroler = null;
    } else if (state == AppLifecycleState.resumed) {
      _inisialisasi();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _kontroler?.dispose();
    super.dispose();
  }

  Future<void> _ambilFoto() async {
    final kontroler = _kontroler;
    if (kontroler == null || !kontroler.value.isInitialized || _mengambil) {
      return;
    }
    setState(() => _mengambil = true);
    try {
      final hasil = await kontroler.takePicture();
      final bytes = await hasil.readAsBytes();
      if (!mounted) return;
      final foto = FotoDokumentasi.dariBerkas(
        bytes: bytes,
        pathFoto: hasil.path,
      );
      context.read<DokumentasiProvider>().tambahFoto(foto);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto dari kamera langsung ditambahkan')),
      );
    } on CameraException catch (galat) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil foto: ${galat.description}')),
      );
    } finally {
      if (mounted) setState(() => _mengambil = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kamera Langsung'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _isi(),
    );
  }

  Widget _isi() {
    if (_memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    final galat = _galat;
    if (galat != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.no_photography, size: 56),
              const SizedBox(height: 12),
              const Text(
                'Kamera tidak tersedia',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(galat, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _inisialisasi,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    final kontroler = _kontroler!;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: kontroler.value.aspectRatio,
              child: CameraPreview(kontroler),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _mengambil ? null : _ambilFoto,
            icon: const Icon(Icons.camera),
            label: Text(_mengambil ? 'Menyimpan...' : 'Ambil Foto'),
          ),
        ),
      ],
    );
  }
}
