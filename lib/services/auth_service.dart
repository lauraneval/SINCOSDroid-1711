import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/akun.dart';
import 'api_client.dart';
import 'peserta_service.dart';

/// Login, penyimpanan token, dan data akun yang sedang login (semua role).
class AuthService {
  static const _tokenKey = 'sincos_token';
  static const _storage = FlutterSecureStorage();

  /// Akun yang sedang login (null jika belum login / belum dimuat).
  static Akun? currentUser;

  static ApiClient get _api => ApiClient.instance;

  static Akun _simpanAkun(ApiResponse response) {
    currentUser = Akun.fromJson(
      response.body['user'] as Map<String, dynamic>,
      response.body['mahasiswa'] as Map<String, dynamic>?,
    );
    return currentUser!;
  }

  /// Login dengan email atau NIM/username. [ingatSaya] = token disimpan sehingga tidak perlu login ulang.
  static Future<Akun> login(String login, String password, {bool ingatSaya = true}) async {
    final response = await _api.post('/login', data: {
      'email': login.trim(),
      'password': password,
      'device_name': 'sincos-mobile',
    });

    final token = response.body['token'] as String;
    _api.setToken(token);
    if (ingatSaya) {
      await _storage.write(key: _tokenKey, value: token);
    } else {
      await _storage.delete(key: _tokenKey);
    }

    return _simpanAkun(response);
  }

  /// Dipanggil saat aplikasi dibuka. true = ada sesi tersimpan & akun berhasil dimuat.
  static Future<bool> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return false;

    _api.setToken(token);
    try {
      await refreshUser();
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401) await clearSession();
      // Server tidak terjangkau: kembali ke login (role belum diketahui)
      return false;
    }
  }

  static Future<Akun> refreshUser() async => _simpanAkun(await _api.get('/user'));

  static Future<void> logout() async {
    try {
      await _api.post('/logout');
    } on ApiException {
      // Token mungkin sudah tidak berlaku; sesi lokal tetap dihapus
    }
    await clearSession();
  }

  static Future<void> clearSession() async {
    _api.setToken(null);
    currentUser = null;
    NotifikasiService.belumDibaca.value = null; // lonceng tidak membawa jumlah akun sebelumnya
    await _storage.delete(key: _tokenKey);
  }
}
