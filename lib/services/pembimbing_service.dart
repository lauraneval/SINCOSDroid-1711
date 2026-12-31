import 'package:intl/intl.dart';
import '../models/akun.dart';
import '../models/peserta.dart';
import 'api_client.dart';
import 'auth_service.dart';

// Field supervisor endpoints (/api/pembimbing/*). The admin monitoring
// endpoints (/api/admin/*) are identical but cover every student, so the
// prefix follows the signed-in role.

ApiClient get _api => ApiClient.instance;

String get _p =>
    AuthService.currentUser?.roleKey == 'admin' ? '/admin' : '/pembimbing';

String _tgl(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

Map<String, dynamic> _filter(Map<String, dynamic> q) => {
  for (final e in q.entries)
    if (e.value != null && e.value != '' && e.value != 'all') e.key: e.value,
};

class KriteriaNilai {
  final int id;
  final String nama;
  final String? deskripsi;
  final int bobot;
  final int maksimal;

  KriteriaNilai({
    required this.id,
    required this.nama,
    this.deskripsi,
    required this.bobot,
    required this.maksimal,
  });
}

class ReferensiPembimbing {
  final List<MhsRingkas> mahasiswa;
  final List<KriteriaNilai> kriteria;

  ReferensiPembimbing({required this.mahasiswa, required this.kriteria});
}

class DashboardPembimbing {
  final Map<String, int> ringkasan;
  final List<Mahasiswa> mahasiswa;
  final List<Logbook> logbookTerbaru;
  final List<KoreksiAbsensi> koreksiTerbaru;

  DashboardPembimbing({
    required this.ringkasan,
    required this.mahasiswa,
    required this.logbookTerbaru,
    required this.koreksiTerbaru,
  });

  int get totalMahasiswa => ringkasan['total_mahasiswa'] ?? 0;
}

class DetailMahasiswaBimbingan {
  final Mahasiswa mahasiswa;
  final Map<String, dynamic> stats;
  final List<Absensi> presensi;
  final List<Logbook> logbook;
  final List<Evaluasi> evaluasi;

  DetailMahasiswaBimbingan({
    required this.mahasiswa,
    required this.stats,
    required this.presensi,
    required this.logbook,
    required this.evaluasi,
  });
}

class ProfilPembimbing {
  final String nama;
  final String username;
  final String email;
  final String? phone;
  final String role;
  final String? divisi;
  final int totalBimbingan;

  ProfilPembimbing({
    required this.nama,
    required this.username,
    required this.email,
    this.phone,
    required this.role,
    this.divisi,
    required this.totalBimbingan,
  });

  factory ProfilPembimbing.fromJson(Map<String, dynamic> j) => ProfilPembimbing(
    nama: j['nama_lengkap'] as String? ?? '',
    username: j['username'] as String? ?? '',
    email: j['email'] as String? ?? '',
    phone: j['phone'] as String?,
    role: j['role'] as String? ?? '',
    divisi: j['divisi'] as String?,
    totalBimbingan: (j['total_bimbingan'] as num?)?.toInt() ?? 0,
  );
}

List<T> _list<T>(dynamic data, T Function(Map<String, dynamic>) f) =>
    ((data as List?) ?? []).map((e) => f(e as Map<String, dynamic>)).toList();

class PembimbingService {
  static Future<DashboardPembimbing> dashboard() async {
    final d = (await _api.get('$_p/dashboard')).data as Map<String, dynamic>;
    return DashboardPembimbing(
      ringkasan: (d['summary'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toInt()),
      ),
      mahasiswa: _list(d['mahasiswa'], Mahasiswa.fromJson),
      logbookTerbaru: _list(d['recent_logbooks'], Logbook.fromJson),
      koreksiTerbaru: _list(d['recent_corrections'], KoreksiAbsensi.fromJson),
    );
  }

  static ReferensiPembimbing? _referensi;
  static String? _referensiPrefix;

  static Future<ReferensiPembimbing> referensi({bool segarkan = false}) async {
    if (_referensi != null && !segarkan && _referensiPrefix == _p) {
      return _referensi!;
    }
    _referensiPrefix = _p;
    final d = (await _api.get('$_p/referensi')).data as Map<String, dynamic>;
    return _referensi = ReferensiPembimbing(
      mahasiswa: _list(
        d['mahasiswa'],
        (m) => MhsRingkas(
          id: m['id'] as int,
          nim: m['nim'] as String? ?? '',
          nama: m['nama_lengkap'] as String? ?? '',
        ),
      ),
      kriteria: _list(
        d['criteria'],
        (c) => KriteriaNilai(
          id: c['id'] as int,
          nama: c['name'] as String? ?? '',
          deskripsi: c['description'] as String?,
          bobot: (c['weight'] as num?)?.toInt() ?? 10,
          maksimal: (c['maximum_score'] as num?)?.toInt() ?? 100,
        ),
      ),
    );
  }

  static Future<Halaman<Mahasiswa>> mahasiswa({
    int page = 1,
    String? cari,
    String? status,
  }) async => Halaman.dari(
    await _api.get(
      '$_p/mahasiswa',
      query: _filter({
        'page': page,
        'per_page': 50,
        'search': cari,
        'status': status,
      }),
    ),
    Mahasiswa.fromJson,
  );

  static Future<DetailMahasiswaBimbingan> detailMahasiswa(int id) async {
    final d =
        (await _api.get('$_p/mahasiswa/$id')).data as Map<String, dynamic>;
    return DetailMahasiswaBimbingan(
      mahasiswa: Mahasiswa.fromJson(d['mahasiswa'] as Map<String, dynamic>),
      stats: d['stats'] as Map<String, dynamic>,
      presensi: _list(d['recent_attendances'], Absensi.fromJson),
      logbook: _list(d['recent_logbooks'], Logbook.fromJson),
      evaluasi: _list(d['evaluations'], Evaluasi.fromJson),
    );
  }

  static Future<Halaman<Absensi>> presensi({
    int page = 1,
    DateTime? tanggal,
    String? status,
    int? mahasiswaId,
    String? cari,
  }) async => Halaman.dari(
    await _api.get(
      '$_p/absensi',
      query: _filter({
        'page': page,
        'date': tanggal != null ? _tgl(tanggal) : null,
        'status': status,
        'mahasiswa_id': mahasiswaId,
        'search': cari,
      }),
    ),
    Absensi.fromJson,
  );

  static Future<Halaman<KoreksiAbsensi>> koreksi({
    int page = 1,
    String? status,
    String? cari,
  }) async => Halaman.dari(
    await _api.get(
      '$_p/absensi/koreksi',
      query: _filter({'page': page, 'status': status, 'search': cari}),
    ),
    KoreksiAbsensi.fromJson,
  );

  /// Approves ([setujui] true) or rejects a correction. Returns the server message.
  static Future<String> reviewKoreksi(
    int id, {
    required bool setujui,
    String? catatan,
  }) async =>
      (await _api.post(
        '$_p/absensi/koreksi/$id/review',
        data: {
          'status': setujui ? 'approved' : 'rejected',
          if ((catatan ?? '').trim().isNotEmpty) 'review_note': catatan!.trim(),
        },
      )).message ??
      'Koreksi diperbarui.';

  static Future<Halaman<Logbook>> logbook({
    int page = 1,
    String? status,
    int? mahasiswaId,
    String? cari,
    DateTime? tanggal,
  }) async => Halaman.dari(
    await _api.get(
      '$_p/logbook',
      query: _filter({
        'page': page,
        'status': status,
        'mahasiswa_id': mahasiswaId,
        'search': cari,
        'date': tanggal != null ? _tgl(tanggal) : null,
      }),
    ),
    Logbook.fromJson,
  );

  static Future<Logbook> detailLogbook(int id) async => Logbook.fromJson(
    (await _api.get('$_p/logbook/$id')).data as Map<String, dynamic>,
  );

  /// [status]: `approved`, `revision_required` or `rejected`.
  static Future<(Logbook, String)> reviewLogbook(
    int id, {
    required String status,
    String? catatan,
    String? komentar,
  }) async {
    final r = await _api.post(
      '$_p/logbook/$id/review',
      data: {
        'status': status,
        if ((catatan ?? '').trim().isNotEmpty) 'review_note': catatan!.trim(),
        if ((komentar ?? '').trim().isNotEmpty) 'comment': komentar!.trim(),
      },
    );
    return (
      Logbook.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Review tersimpan.',
    );
  }

  static Future<Halaman<Cuti>> cuti({
    int page = 1,
    String? status,
    String? jenis,
    int? mahasiswaId,
    String? cari,
  }) async => Halaman.dari(
    await _api.get(
      '$_p/cuti',
      query: _filter({
        'page': page,
        'status': status,
        'leave_type': jenis,
        'mahasiswa_id': mahasiswaId,
        'search': cari,
      }),
    ),
    Cuti.fromJson,
  );

  static Future<String> reviewCuti(
    int id, {
    required bool setujui,
    String? catatan,
  }) async =>
      (await _api.post(
        '$_p/cuti/$id/review',
        data: {
          'status': setujui ? 'approved' : 'rejected',
          if ((catatan ?? '').trim().isNotEmpty) 'review_note': catatan!.trim(),
        },
      )).message ??
      'Pengajuan diperbarui.';

  static Future<Halaman<Aduan>> aduan({
    int page = 1,
    String? status,
    String? kategori,
    String? prioritas,
    String? cari,
  }) async => Halaman.dari(
    await _api.get(
      '$_p/aduan',
      query: _filter({
        'page': page,
        'status': status,
        'category': kategori,
        'priority': prioritas,
        'search': cari,
      }),
    ),
    Aduan.fromJson,
  );

  static Future<Aduan> detailAduan(int id) async => Aduan.fromJson(
    (await _api.get('$_p/aduan/$id')).data as Map<String, dynamic>,
  );

  static Future<(Aduan, String)> balasAduan(
    int id, {
    required String pesan,
    required String status,
    bool internal = false,
  }) async {
    final r = await _api.post(
      '$_p/aduan/$id/reply',
      data: {
        'message': pesan.trim(),
        'status': status,
        'is_internal_note': internal ? 1 : 0,
      },
    );
    return (
      Aduan.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Tanggapan terkirim.',
    );
  }

  static Future<Halaman<Evaluasi>> nilai({
    int page = 1,
    int? mahasiswaId,
    String? status,
  }) async => Halaman.dari(
    await _api.get(
      '$_p/nilai',
      query: _filter({
        'page': page,
        'mahasiswa_id': mahasiswaId,
        'status': status,
      }),
    ),
    Evaluasi.fromJson,
  );

  /// [skor] maps criterion id to a 0–100 score. Set [publikasi] to false to save a draft.
  static Future<(Evaluasi, String)> simpanNilai({
    required int mahasiswaId,
    required DateTime tanggal,
    required Map<int, num> skor,
    String? catatanPeserta,
    String? catatanInternal,
    required bool publikasi,
  }) async {
    final r = await _api.post(
      '$_p/nilai/store',
      data: {
        'mahasiswa_id': mahasiswaId,
        'evaluation_date': _tgl(tanggal),
        // Sent as a JSON object {criterion_id: score} so Laravel reads it as the `scores` array.
        'scores': {for (final e in skor.entries) '${e.key}': e.value},
        'participant_note': ?catatanPeserta,
        'internal_note': ?catatanInternal,
        'action_type': publikasi ? 'publish' : 'draft',
      },
    );
    return (
      Evaluasi.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Penilaian tersimpan.',
    );
  }

  static Future<ProfilPembimbing> profil() async => ProfilPembimbing.fromJson(
    (await _api.get('$_p/profil')).data as Map<String, dynamic>,
  );

  static Future<(ProfilPembimbing, String)> updateProfil({
    required String nama,
    required String email,
    String? phone,
    String? passwordLama,
    String? passwordBaru,
  }) async {
    final r = await _api.post(
      '$_p/profil/update',
      data: {
        'nama_lengkap': nama.trim(),
        'email': email.trim(),
        'phone': ?phone,
        if ((passwordBaru ?? '').isNotEmpty) ...{
          'old_password': passwordLama ?? '',
          'password': passwordBaru,
          'password_confirmation': passwordBaru,
        },
      },
    );
    return (
      ProfilPembimbing.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Profil diperbarui.',
    );
  }
}
