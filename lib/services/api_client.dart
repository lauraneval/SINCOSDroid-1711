import 'package:dio/dio.dart';
import '../config/api_config.dart';

/// Kesalahan dari API dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic> errors;

  ApiException(this.message, {this.statusCode, this.errors = const {}});

  @override
  String toString() => message;
}

/// Isi respons API: { success, message, data, meta }. [body] = seluruh JSON (mis. token login).
class ApiResponse {
  final dynamic data;
  final String? message;
  final Map<String, dynamic> meta;
  final Map<String, dynamic> body;

  ApiResponse({this.data, this.message, this.meta = const {}, this.body = const {}});
}

/// Daftar ber-halaman dari API (meta: current_page, last_page, total).
class Halaman<T> {
  final List<T> items;
  final bool adaLagi;
  final int total;
  final Map<String, dynamic> meta;

  Halaman(this.items, {required this.adaLagi, required this.total, this.meta = const {}});

  factory Halaman.dari(ApiResponse response, T Function(Map<String, dynamic>) fromJson) {
    final items = ((response.data as List?) ?? []).map((e) => fromJson(e as Map<String, dynamic>)).toList();
    final current = response.meta['current_page'] as int? ?? 1;
    final last = response.meta['last_page'] as int? ?? current;

    return Halaman(items, adaLagi: current < last, total: response.meta['total'] as int? ?? items.length, meta: response.meta);
  }
}

class ApiClient {
  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        handler.next(options);
      },
    ));
  }

  static final ApiClient instance = ApiClient._();

  late final Dio _dio;
  String? _token;

  /// Dipanggil saat token ditolak server (401), mis. untuk kembali ke halaman login.
  void Function()? onUnauthorized;

  void setToken(String? token) => _token = token;

  bool get hasToken => _token != null;

  Future<ApiResponse> get(String path, {Map<String, dynamic>? query}) {
    return _send(() => _dio.get(path, queryParameters: query));
  }

  /// [data] boleh Map biasa atau FormData (untuk upload file).
  Future<ApiResponse> post(String path, {Object? data}) {
    return _send(() => _dio.post(path, data: data));
  }

  Future<ApiResponse> put(String path, {Object? data}) {
    return _send(() => _dio.put(path, data: data));
  }

  Future<ApiResponse> delete(String path) {
    return _send(() => _dio.delete(path));
  }

  Future<ApiResponse> _send(Future<Response> Function() request) async {
    try {
      final response = await request();
      final body = response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : <String, dynamic>{};

      return ApiResponse(
        data: body['data'],
        message: body['message'] as String?,
        meta: (body['meta'] as Map<String, dynamic>?) ?? const {},
        body: body,
      );
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  ApiException _toApiException(DioException e) {
    final response = e.response;

    if (response == null) {
      return switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout =>
          ApiException('Koneksi ke server terlalu lama. Coba lagi.'),
        _ => ApiException('Tidak dapat terhubung ke server SINCOS. Periksa koneksi internet Anda.'),
      };
    }

    final body = response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : <String, dynamic>{};
    final status = response.statusCode;
    final errors = (body['errors'] as Map<String, dynamic>?) ?? const {};

    // 401 di luar proses login = sesi habis
    if (status == 401 && response.requestOptions.path != '/login') {
      onUnauthorized?.call();
    }

    // Error validasi: tampilkan pesan field pertama (lebih jelas daripada ringkasan Laravel)
    String? pesan = body['message'] as String?;
    if (status == 422 && errors.isNotEmpty) {
      final pertama = errors.values.first;
      if (pertama is List && pertama.isNotEmpty) pesan = pertama.first.toString();
    }
    if (status == 404 && (pesan == null || pesan.startsWith('No query results'))) {
      pesan = 'Data tidak ditemukan atau sudah dihapus.';
    }
    if (status == 403 && pesan == null) {
      pesan = 'Anda tidak memiliki akses ke fitur ini.';
    }

    return ApiException(
      pesan ?? 'Terjadi kesalahan pada server ($status).',
      statusCode: status,
      errors: errors,
    );
  }
}
