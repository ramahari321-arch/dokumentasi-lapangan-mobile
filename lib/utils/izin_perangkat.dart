import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// Hasil pemeriksaan izin akses perangkat.
enum StatusIzin { diizinkan, ditolak, ditolakPermanen }

/// Meminta izin kamera saat pengguna benar-benar memilih fitur kamera.
///
/// Di web, izin diminta langsung oleh browser ketika kamera diakses
/// (getUserMedia), sehingga lapisan ini meneruskan permintaan ke browser.
Future<StatusIzin> mintaIzinKamera() async {
  if (kIsWeb) return StatusIzin.diizinkan;
  final status = await Permission.camera.request();
  return _petakanStatus(status);
}

StatusIzin _petakanStatus(PermissionStatus status) {
  if (status.isGranted || status.isLimited) {
    return StatusIzin.diizinkan;
  }
  if (status.isPermanentlyDenied || status.isRestricted) {
    return StatusIzin.ditolakPermanen;
  }
  return StatusIzin.ditolak;
}

/// Membuka halaman Pengaturan aplikasi agar pengguna dapat mengaktifkan
/// izin yang sebelumnya ditolak permanen (khusus Android/iOS).
Future<void> bukaPengaturanAplikasi() async {
  if (kIsWeb) return;
  await openAppSettings();
}
