class ApiConfig {
  /// Alamat API backend SINCOS (Laravel, lihat api.ini di repo web).
  ///
  /// - Emulator Android: 10.0.2.2 = localhost laptop (default).
  /// - HP sungguhan (satu WiFi dengan laptop), jalankan dengan:
  ///   flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
}
