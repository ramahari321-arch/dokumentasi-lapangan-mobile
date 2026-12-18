import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/foto_dokumentasi.dart';
import '../providers/dokumentasi_provider.dart';
import '../utils/izin_perangkat.dart';
import '../widgets/empty_state.dart';
import '../widgets/foto_card.dart';
import 'detail_foto_screen.dart';
import 'kamera_preview_screen.dart';

/// Pilihan pengurutan galeri.
enum UrutanGaleri {
  terbaru('Terbaru'),
  terlama('Terlama'),
  judulAZ('Judul A-Z'),
  judulZA('Judul Z-A');

  const UrutanGaleri(this.label);
  final String label;
}

/// Layar utama: galeri foto dokumentasi lapangan.
class GaleriScreen extends StatefulWidget {
  const GaleriScreen({super.key});

  @override
  State<GaleriScreen> createState() => _GaleriScreenState();
}

class _GaleriScreenState extends State<GaleriScreen> {
  final TextEditingController _pencarian = TextEditingController();
  final Set<String> _terpilih = {};
  UrutanGaleri _urutan = UrutanGaleri.terbaru;
  String _kataKunci = '';

  bool get _modeSeleksi => _terpilih.isNotEmpty;

  @override
  void dispose() {
    _pencarian.dispose();
    super.dispose();
  }

  List<FotoDokumentasi> _daftarTampil(DokumentasiProvider provider) {
    final daftar = provider.daftarFoto
        .where(
          (foto) => foto.judul.toLowerCase().contains(
                _kataKunci.toLowerCase(),
              ),
        )
        .toList();
    switch (_urutan) {
      case UrutanGaleri.terbaru:
        daftar.sort((a, b) => b.waktuAmbil.compareTo(a.waktuAmbil));
      case UrutanGaleri.terlama:
        daftar.sort((a, b) => a.waktuAmbil.compareTo(b.waktuAmbil));
      case UrutanGaleri.judulAZ:
        daftar.sort(
          (a, b) => a.judul.toLowerCase().compareTo(b.judul.toLowerCase()),
        );
      case UrutanGaleri.judulZA:
        daftar.sort(
          (a, b) => b.judul.toLowerCase().compareTo(a.judul.toLowerCase()),
        );
    }
    return daftar;
  }

  void _bersihkanSeleksi() {
    setState(_terpilih.clear);
  }

  @override
  Widget build(BuildContext context) {
    final sedangMemuat = context.watch<DokumentasiProvider>().sedangMemuat;
    return Scaffold(
      appBar: _modeSeleksi ? _appBarSeleksi() : _appBarNormal(),
      body: Consumer<DokumentasiProvider>(
        builder: (context, provider, child) {
          if (provider.kosong) return const EmptyState();
          final daftar = _daftarTampil(provider);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  controller: _pencarian,
                  onChanged: (nilai) => setState(() => _kataKunci = nilai),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Cari judul foto',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _kataKunci.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Bersihkan pencarian',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _pencarian.clear();
                              setState(() => _kataKunci = '');
                            },
                          ),
                  ),
                ),
              ),
              Expanded(
                child: daftar.isEmpty
                    ? const EmptyState(pesan: 'Foto tidak ditemukan')
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: daftar.length,
                        itemBuilder: (context, indeks) {
                          final foto = daftar[indeks];
                          return _itemGaleri(context, provider, foto);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: sedangMemuat
          ? const FloatingActionButton(
              onPressed: null,
              tooltip: 'Memuat foto',
              child: CircularProgressIndicator(),
            )
          : FloatingActionButton(
              onPressed: () => _tampilkanPilihanSumber(context),
              tooltip: 'Tambah foto',
              child: const Icon(Icons.add_a_photo),
            ),
    );
  }

  AppBar _appBarNormal() {
    return AppBar(
      title: const Text('Dokumentasi Lapangan'),
      backgroundColor: Colors.deepPurple,
      foregroundColor: Colors.white,
      actions: [
        PopupMenuButton<UrutanGaleri>(
          tooltip: 'Urutkan foto',
          icon: const Icon(Icons.sort),
          initialValue: _urutan,
          onSelected: (nilai) => setState(() => _urutan = nilai),
          itemBuilder: (context) => [
            for (final urutan in UrutanGaleri.values)
              PopupMenuItem(value: urutan, child: Text(urutan.label)),
          ],
        ),
      ],
    );
  }

  AppBar _appBarSeleksi() {
    return AppBar(
      backgroundColor: Colors.deepPurple,
      foregroundColor: Colors.white,
      leading: IconButton(
        tooltip: 'Batalkan seleksi',
        icon: const Icon(Icons.close),
        onPressed: _bersihkanSeleksi,
      ),
      title: Text('${_terpilih.length} foto terpilih'),
      actions: [
        if (_terpilih.length == 1)
          IconButton(
            tooltip: 'Ubah judul',
            icon: const Icon(Icons.edit),
            onPressed: () {
              final provider = context.read<DokumentasiProvider>();
              final foto = provider.daftarFoto.firstWhere(
                (item) => _terpilih.contains(item.id),
              );
              _dialogUbahJudul(provider, foto);
            },
          ),
        if (_terpilih.length == 1)
          IconButton(
            tooltip: 'Lihat detail',
            icon: const Icon(Icons.visibility),
            onPressed: () {
              final provider = context.read<DokumentasiProvider>();
              final foto = provider.daftarFoto.firstWhere(
                (item) => _terpilih.contains(item.id),
              );
              _bukaDetail(context, foto);
            },
          ),
        IconButton(
          tooltip: 'Hapus terpilih',
          icon: const Icon(Icons.delete),
          onPressed: _hapusTerpilih,
        ),
      ],
    );
  }

  Widget _itemGaleri(
    BuildContext context,
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) {
    final kartu = FotoCard(
      foto: foto,
      terpilih: _terpilih.contains(foto.id),
      onTap: () {
        if (_modeSeleksi) {
          setState(() {
            if (!_terpilih.remove(foto.id)) _terpilih.add(foto.id);
          });
          return;
        }
        _bukaDetail(context, foto);
      },
      onLongPress: () {
        setState(() => _terpilih.add(foto.id));
      },
    );
    if (_modeSeleksi) return kartu;
    return Dismissible(
      key: ValueKey(foto.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _konfirmasiHapus(context, foto),
      onDismissed: (_) {
        provider.hapusFoto(foto.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Foto "${foto.judul}" dihapus')),
        );
      },
      child: kartu,
    );
  }

  void _bukaDetail(BuildContext context, FotoDokumentasi foto) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailFotoScreen(foto: foto)),
    );
  }

  Future<bool> _konfirmasiHapus(
    BuildContext context,
    FotoDokumentasi foto,
  ) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto'),
        content: Text('Hapus foto "${foto.judul}" dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return hasil ?? false;
  }

  Future<void> _hapusTerpilih() async {
    final jumlah = _terpilih.length;
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Foto Terpilih'),
        content: Text('Hapus $jumlah foto terpilih dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;
    context.read<DokumentasiProvider>().hapusBanyak({..._terpilih});
    _bersihkanSeleksi();
  }

  Future<void> _dialogUbahJudul(
    DokumentasiProvider provider,
    FotoDokumentasi foto,
  ) async {
    final judulBaru = await showDialog<String>(
      context: context,
      builder: (_) => _DialogUbahJudul(judulAwal: foto.judul),
    );
    if (judulBaru == null || !mounted) return;
    provider.ubahJudul(foto.id, judulBaru);
    _bersihkanSeleksi();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Judul diubah menjadi "$judulBaru"')),
    );
  }
  void _tampilkanPilihanSumber(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dari Kamera'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _tambahFoto(dariKamera: true);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _tambahFoto(dariKamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Kamera Langsung'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _bukaKameraLangsung(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _bukaKameraLangsung(BuildContext context) async {
    final status = await mintaIzinKamera();
    if (!context.mounted) return;
    if (status == StatusIzin.ditolak) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin ditolak. Aktifkan izin untuk melanjutkan.'),
        ),
      );
      return;
    }
    if (status == StatusIzin.ditolakPermanen) {
      await _tampilkanDialogPengaturan();
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const KameraPreviewScreen()),
    );
  }

  Future<void> _tambahFoto({required bool dariKamera}) async {
    final provider = context.read<DokumentasiProvider>();
    final status =
        dariKamera ? await mintaIzinKamera() : StatusIzin.diizinkan;
    if (!mounted) return;
    if (status == StatusIzin.ditolak) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin ditolak. Aktifkan izin untuk melanjutkan.'),
        ),
      );
      return;
    }
    if (status == StatusIzin.ditolakPermanen) {
      await _tampilkanDialogPengaturan();
      return;
    }
    final berhasil = dariKamera
        ? await provider.tambahDariKamera()
        : await provider.tambahDariGaleri();
    if (!mounted) return;
    if (!berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada foto yang ditambahkan')),
      );
    }
  }

  Future<void> _tampilkanDialogPengaturan() async {
    final buka = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin Diperlukan'),
        content: const Text(
          'Izin kamera/galeri ditolak permanen. '
          'Aktifkan izin melalui Pengaturan aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Nanti'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
    if (buka ?? false) await bukaPengaturanAplikasi();
  }
}

/// Dialog ubah judul yang memiliki [TextEditingController] sendiri agar
/// controller dilepas dengan aman setelah dialog ditutup.
class _DialogUbahJudul extends StatefulWidget {
  const _DialogUbahJudul({required this.judulAwal});

  final String judulAwal;

  @override
  State<_DialogUbahJudul> createState() => _DialogUbahJudulState();
}

class _DialogUbahJudulState extends State<_DialogUbahJudul> {
  late final TextEditingController _pengendali;
  String? _pesanGalat;

  @override
  void initState() {
    super.initState();
    _pengendali = TextEditingController(text: widget.judulAwal);
  }

  @override
  void dispose() {
    _pengendali.dispose();
    super.dispose();
  }

  void _simpan() {
    final nilai = _pengendali.text.trim();
    if (nilai.isEmpty) {
      setState(() => _pesanGalat = 'Judul tidak boleh kosong');
      return;
    }
    Navigator.of(context).pop(nilai);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Judul Foto'),
      content: TextField(
        controller: _pengendali,
        autofocus: true,
        decoration: InputDecoration(
          labelText: 'Judul foto',
          errorText: _pesanGalat,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        TextButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}