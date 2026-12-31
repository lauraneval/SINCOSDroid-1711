import 'package:geolocator/geolocator.dart';

class LokasiException implements Exception {
  final String message;
  final bool bukaPengaturan;

  LokasiException(this.message, {this.bukaPengaturan = false});

  @override
  String toString() => message;
}

/// Wrapper around geolocator: permissions, GPS state and the current position.
class LokasiService {
  static Future<Position> posisiSaatIni() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LokasiException(
        'GPS belum aktif. Nyalakan layanan lokasi untuk presensi.',
        bukaPengaturan: true,
      );
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.denied) {
      throw LokasiException(
        'Izin lokasi ditolak. Izinkan akses lokasi untuk presensi.',
      );
    }
    if (izin == LocationPermission.deniedForever) {
      throw LokasiException(
        'Izin lokasi diblokir. Aktifkan lewat pengaturan aplikasi.',
        bukaPengaturan: true,
      );
    }

    try {
      final posisi = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (posisi.isMocked) {
        throw LokasiException(
          'Terdeteksi lokasi palsu (mock location). Matikan aplikasi pemalsu lokasi.',
        );
      }
      return posisi;
    } on LokasiException {
      rethrow;
    } catch (_) {
      throw LokasiException(
        'Lokasi belum didapat. Pastikan sinyal GPS baik, lalu coba lagi.',
      );
    }
  }

  static double jarakKe(Position posisi, double latitude, double longitude) =>
      Geolocator.distanceBetween(
        posisi.latitude,
        posisi.longitude,
        latitude,
        longitude,
      );

  /// Opens location settings when GPS is off, or app settings when permission is blocked.
  static Future<void> bukaPengaturan() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  /// Human-readable distance, e.g. `85 m` or `1,2 km`.
  static String formatJarak(double meter) => meter < 1000
      ? '${meter.round()} m'
      : '${(meter / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
}
