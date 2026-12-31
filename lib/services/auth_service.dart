import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/akun.dart';
import 'api_client.dart';
import 'peserta_service.dart';

/// Login, token storage, and the signed-in account (all roles).
class AuthService {
  static const _tokenKey = 'sincos_token';
  static const _storage = FlutterSecureStorage();

  /// The signed-in account, or null when signed out or not loaded yet.
  static Akun? currentUser;

  static ApiClient get _api => ApiClient.instance;

  static Akun _simpanAkun(ApiResponse response) {
    currentUser = Akun.fromJson(
      response.body['user'] as Map<String, dynamic>,
      response.body['mahasiswa'] as Map<String, dynamic>?,
    );
    return currentUser!;
  }

  /// Signs in with an email or a NIM/username. When [ingatSaya] is true the
  /// token is persisted so the user stays signed in.
  static Future<Akun> login(
    String login,
    String password, {
    bool ingatSaya = true,
  }) async {
    final response = await _api.post(
      '/login',
      data: {
        'email': login.trim(),
        'password': password,
        'device_name': 'sincos-mobile',
      },
    );

    final token = response.body['token'] as String;
    _api.setToken(token);
    if (ingatSaya) {
      await _storage.write(key: _tokenKey, value: token);
    } else {
      await _storage.delete(key: _tokenKey);
    }

    return _simpanAkun(response);
  }

  /// Called on app start. Returns true when a stored session was restored.
  static Future<bool> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return false;

    _api.setToken(token);
    try {
      await refreshUser();
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401) await clearSession();
      // Server unreachable: fall back to login (the role is still unknown).
      return false;
    }
  }

  static Future<Akun> refreshUser() async =>
      _simpanAkun(await _api.get('/user'));

  static Future<void> logout() async {
    try {
      await _api.post('/logout');
    } on ApiException {
      // The token may already be invalid; clear the local session regardless.
    }
    await clearSession();
  }

  static Future<void> clearSession() async {
    _api.setToken(null);
    currentUser = null;
    NotifikasiService.belumDibaca.value =
        null; // do not carry over the previous account's badge count
    await _storage.delete(key: _tokenKey);
  }
}
