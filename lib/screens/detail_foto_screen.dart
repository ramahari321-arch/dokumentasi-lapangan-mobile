import 'package:material_ui/material_ui.dart';

import '../models/foto_dokumentasi.dart';

/// Layar detail satu foto dokumentasi.
///
/// Foto dapat diperbesar dengan cubit (pinch), ketuk dua kali, atau tombol
/// zoom. Judul dan waktu pengambilan dapat ditampilkan sebagai watermark.
class DetailFotoScreen extends StatefulWidget {
  const DetailFotoScreen({super.key, required this.foto});

  final FotoDokumentasi foto;

  @override
  State<DetailFotoScreen> createState() => _DetailFotoScreenState();
}

class _DetailFotoScreenState extends State<DetailFotoScreen> {
  final TransformationController _controller = TransformationController();
  bool _sudahDiperbesar = false;
  bool _tampilkanWatermark = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _alihZoom() {
    setState(() {
      _sudahDiperbesar = !_sudahDiperbesar;
      _controller.value = _sudahDiperbesar
          ? (Matrix4.identity()..scaleByDouble(2.5, 2.5, 2.5, 1))
          : Matrix4.identity();
    });
  }

  String _formatWaktu(DateTime waktu) {
    String dua(int nilai) => nilai.toString().padLeft(2, '0');
    return '${dua(waktu.day)}-${dua(waktu.month)}-${waktu.year} '
        '${dua(waktu.hour)}:${dua(waktu.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final foto = widget.foto;
    return Scaffold(
      appBar: AppBar(
        title: Text(foto.judul),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: _tampilkanWatermark
                ? 'Sembunyikan watermark'
                : 'Tampilkan watermark',
            onPressed: () {
              setState(() => _tampilkanWatermark = !_tampilkanWatermark);
            },
            icon: Icon(
              _tampilkanWatermark ? Icons.label_off : Icons.label,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onDoubleTap: _alihZoom,
                  child: InteractiveViewer(
                    transformationController: _controller,
                    minScale: 1,
                    maxScale: 4,
                    child: Image.memory(
                      foto.bytes,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.broken_image, size: 64),
                        );
                      },
                    ),
                  ),
                ),
                if (_tampilkanWatermark)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      color: Colors.black54,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            foto.judul,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Diambil pada ${_formatWaktu(foto.waktuAmbil)}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  foto.judul,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text('Diambil pada ${_formatWaktu(foto.waktuAmbil)}'),
                const SizedBox(height: 4),
                const Text(
                  'Cubit (pinch) atau ketuk dua kali untuk memperbesar foto.',
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _alihZoom,
                    icon: const Icon(Icons.zoom_in),
                    label: Text(
                      _sudahDiperbesar ? 'Perkecil foto' : 'Perbesar foto',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
