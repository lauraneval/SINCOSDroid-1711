class ApiConfig {
  /// Base URL of the SINCOS REST API (Laravel backend).
  ///
  /// Defaults to `http://10.0.2.2:8000/api`, which is the host machine as seen
  /// from the Android emulator. Override it at build time, for example:
  ///
  /// ```sh
  /// flutter run --dart-define=API_BASE_URL=https://sincos.my.id/api
  /// ```
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
}
