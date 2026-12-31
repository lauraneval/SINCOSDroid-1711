import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../models/admin.dart';
import '../models/peserta.dart';
import '../utils/lampiran.dart';
import 'api_client.dart';

// Admin (/api/admin/*) and Super Admin (/api/superadmin/*) endpoints.
// Admin monitoring of attendance, logbooks, leave, complaints and evaluations
// reuses PembimbingService, which switches to the /admin prefix automatically.

ApiClient get _api => ApiClient.instance;

String _tgl(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

Map<String, dynamic> _filter(Map<String, dynamic> q) => {
  for (final e in q.entries)
    if (e.value != null && e.value != '' && e.value != 'all') e.key: e.value,
};

/// Student form data (admin and super admin create/edit). A dropdown id may be
/// `'new'` together with a new name.
class FormMahasiswa {
  String nama = '';
  String nim = '';
  String jenisKelamin = 'Laki-laki';
  String email = '';
  String telepon = '';
  String? kontakDaruratNama;
  String? kontakDaruratTelepon;
  String universitasId = '';
  String? universitasBaru;
  String jurusanId = '';
  String? jurusanBaru;
  String divisiId = '';
  String? divisiBaru;
  DateTime? mulai;
  DateTime? selesai;
  int? pembimbingId;
  String? namaPembimbing;
  String? status;
  LampiranTerpilih? suratPermohonan;
  LampiranTerpilih? proposal;
  LampiranTerpilih? cv;
  bool buatAkun = false;
  String? passwordAkun;

  Future<FormData> keFormData() async => FormData.fromMap({
    'nama_lengkap': nama.trim(),
    'nim': nim.trim(),
    'jenis_kelamin': jenisKelamin,
    'email': email.trim(),
    'no_telepon': telepon.trim(),
    'emergency_contact_name': ?kontakDaruratNama,
    'emergency_contact_phone': ?kontakDaruratTelepon,
    'universitas_id': universitasId,
    'nama_universitas_baru': ?universitasBaru,
    'jurusan_id': jurusanId,
    'nama_jurusan_baru': ?jurusanBaru,
    'divisi_id': divisiId,
    'nama_divisi_baru': ?divisiBaru,
    if (mulai != null) 'tanggal_mulai': _tgl(mulai!),
    if (selesai != null) 'tanggal_selesai': _tgl(selesai!),
    'pembimbing_id': ?pembimbingId,
    'nama_pembimbing': ?namaPembimbing,
    'status': ?status,
    if (suratPermohonan != null)
      'surat_permohonan': await suratPermohonan!.toMultipart(),
    if (proposal != null) 'proposal': await proposal!.toMultipart(),
    if (cv != null) 'cv': await cv!.toMultipart(),
    if (buatAkun) 'buat_akun': 1,
    if (buatAkun && (passwordAkun ?? '').isNotEmpty)
      'password_akun': passwordAkun,
  });
}

class AdminService {
  static Future<DashboardAdmin> dashboard({
    Map<String, dynamic> filter = const {},
  }) async {
    final d =
        (await _api.get('/admin/dashboard', query: _filter(filter))).data
            as Map<String, dynamic>;
    List<(String, int)> chart(dynamic x) => daftar(
      x,
      (r) => (r['label'] as String? ?? '-', (r['total'] as num).toInt()),
    );
    return DashboardAdmin(
      ringkasan: (d['summary'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toInt()),
      ),
      chartDivisi: chart(d['chart_divisi']),
      chartUniversitas: chart(d['chart_universitas']),
      terbaru: daftar(d['pengajuan_terbaru'], Pengajuan.fromJson),
    );
  }

  static ReferensiAdmin? _ref;

  static Future<ReferensiAdmin> referensi({bool segarkan = false}) async {
    if (_ref != null && !segarkan) return _ref!;
    return _ref = ReferensiAdmin.fromJson(
      (await _api.get('/admin/referensi')).data as Map<String, dynamic>,
    );
  }

  /// [filter] keys: search, jurusan_id, universitas_id, divisi_id, jenis_kelamin,
  /// status, tahun, tanggal_mulai, tanggal_selesai, sort.
  static Future<Halaman<Pengajuan>> dataMahasiswa({
    int page = 1,
    Map<String, dynamic> filter = const {},
  }) async => Halaman.dari(
    await _api.get(
      '/admin/mahasiswa',
      query: _filter({'page': page, 'per_page': 20, ...filter}),
    ),
    Pengajuan.fromJson,
  );

  static Future<Pengajuan> detail(int idPengajuan) async => Pengajuan.fromJson(
    (await _api.get('/admin/mahasiswa/$idPengajuan')).data
        as Map<String, dynamic>,
  );

  static Future<(Pengajuan, String)> tambahMahasiswa(FormMahasiswa f) async {
    final r = await _api.post('/admin/mahasiswa', data: await f.keFormData());
    _ref = null; // new university, major or division
    return (
      Pengajuan.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Data tersimpan.',
    );
  }

  static Future<(Pengajuan, String)> editMahasiswa(
    int idPengajuan,
    FormMahasiswa f,
  ) async {
    final r = await _api.post(
      '/admin/mahasiswa/$idPengajuan/update',
      data: await f.keFormData(),
    );
    _ref = null;
    return (
      Pengajuan.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Data diperbarui.',
    );
  }

  // Certificates issued from the final evaluation (two pages: certificate and transcript).

  /// Returns `{mahasiswa, isian, alasan_belum_bisa, sertifikat}`.
  static Future<Map<String, dynamic>> sertifikatForm(int idMhs) async =>
      (await _api.get('/admin/nilai/$idMhs/sertifikat')).data
          as Map<String, dynamic>;

  /// Signed preview PDF URL (valid for 10 minutes), opened in the browser.
  static Future<String> sertifikatPratinjau(
    int idMhs,
    Map<String, String> isian,
  ) async =>
      ((await _api.post(
                '/admin/nilai/$idMhs/sertifikat/pratinjau',
                data: isian,
              )).data
              as Map<String, dynamic>)['url']
          as String;

  /// Issues the certificate and emails it to the participant.
  /// Returns `({nomor, url, email_terkirim}, message)`.
  static Future<(Map<String, dynamic>, String)> sertifikatTerbitkan(
    int idMhs,
    Map<String, String> isian,
  ) async {
    final r = await _api.post('/admin/nilai/$idMhs/sertifikat', data: isian);
    return (
      r.data as Map<String, dynamic>,
      r.message ?? 'Sertifikat diterbitkan.',
    );
  }

  static Future<String> hapusMahasiswa(int idPengajuan) async =>
      (await _api.delete('/admin/mahasiswa/$idPengajuan')).message ??
      'Data dihapus.';

  static Future<(Pengajuan, String)> terima(
    int idPengajuan, {
    required int pembimbingId,
    required int divisiId,
    required DateTime mulai,
    required DateTime selesai,
    String? catatan,
  }) async {
    final r = await _api.post(
      '/admin/pengajuan/$idPengajuan/terima',
      data: {
        'pembimbing_id': pembimbingId,
        'divisi_id': divisiId,
        'tanggal_mulai': _tgl(mulai),
        'tanggal_selesai': _tgl(selesai),
        if ((catatan ?? '').trim().isNotEmpty) 'catatan_admin': catatan!.trim(),
      },
    );
    return (
      Pengajuan.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Pengajuan diterima.',
    );
  }

  static Future<(Pengajuan, String)> tolak(
    int idPengajuan,
    String alasan,
  ) async {
    final r = await _api.post(
      '/admin/pengajuan/$idPengajuan/tolak',
      data: {'alasan_penolakan': alasan.trim()},
    );
    return (
      Pengajuan.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Pengajuan ditolak.',
    );
  }

  /// [status]: `verified`, `not_verified`, or null for all.
  static Future<Halaman<Pengajuan>> dokumen({
    int page = 1,
    String? status,
    String? cari,
    String? sort,
  }) async => Halaman.dari(
    await _api.get(
      '/admin/dokumen',
      query: _filter({
        'page': page,
        'per_page': 20,
        'status_verifikasi': status,
        'search': cari,
        'sort': sort,
      }),
    ),
    Pengajuan.fromJson,
  );

  static Future<(Pengajuan, String)> uploadSuratBalasan(
    int idPengajuan,
    LampiranTerpilih pdf,
  ) async {
    final r = await _api.post(
      '/admin/dokumen/$idPengajuan/upload',
      data: FormData.fromMap({'surat_balasan': await pdf.toMultipart()}),
    );
    return (
      Pengajuan.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Surat balasan terkirim.',
    );
  }

  static Future<Halaman<SertifikatMhs>> sertifikat({
    int page = 1,
    String? cari,
    int? divisiId,
  }) async => Halaman.dari(
    await _api.get(
      '/admin/sertifikat',
      query: _filter({
        'page': page,
        'per_page': 20,
        'search': cari,
        'divisi': divisiId,
      }),
    ),
    SertifikatMhs.fromJson,
  );

  static Future<(SertifikatMhs, String)> _sertifikatAksi(
    String path, [
    Object? data,
  ]) async {
    final r = await _api.post(path, data: data);
    return (
      SertifikatMhs.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Tersimpan.',
    );
  }

  static Future<(SertifikatMhs, String)> uploadLaporan(
    int idMhs,
    LampiranTerpilih pdf,
  ) async => _sertifikatAksi(
    '/admin/sertifikat/$idMhs/laporan',
    FormData.fromMap({'laporan': await pdf.toMultipart()}),
  );

  static Future<(SertifikatMhs, String)> verifikasiIdCard(int idMhs) =>
      _sertifikatAksi('/admin/sertifikat/$idMhs/verify-id-card');

  static Future<(SertifikatMhs, String)> uploadSertifikat(
    int idMhs,
    LampiranTerpilih berkas,
  ) async => _sertifikatAksi(
    '/admin/sertifikat/$idMhs/upload',
    FormData.fromMap({'certificate': await berkas.toMultipart()}),
  );

  /// `meta['company']` and `meta['policy']` carry the company profile.
  static Future<Halaman<Informasi>> pengumuman({int page = 1}) async =>
      Halaman.dari(
        await _api.get(
          '/admin/pengumuman',
          query: {'page': page, 'per_page': 50},
        ),
        Informasi.fromJson,
      );

  static Future<String> tambahPengumuman({
    required String judul,
    required String kategori,
    required String isi,
    LampiranTerpilih? lampiran,
  }) async =>
      (await _api.post(
        '/admin/pengumuman/store',
        data: FormData.fromMap({
          'title': judul.trim(),
          'category': kategori,
          'content': isi.trim(),
          if (lampiran != null) 'attachment': await lampiran.toMultipart(),
        }),
      )).message ??
      'Pengumuman tersimpan.';

  static Future<String> hapusPengumuman(int id) async =>
      (await _api.delete('/admin/pengumuman/$id')).message ??
      'Informasi dihapus.';

  /// [data] keys: name, industry, address, latitude, longitude,
  /// attendance_radius_meters, work_start_time, work_end_time, phone, email,
  /// website, description.
  static Future<(Map<String, dynamic>, String)> updatePerusahaan(
    Map<String, dynamic> data,
  ) async {
    final r = await _api.post('/admin/pengumuman/company', data: data);
    return (
      r.data as Map<String, dynamic>,
      r.message ?? 'Profil perusahaan diperbarui.',
    );
  }

  static Future<Halaman<Faq>> faq({
    int page = 1,
    String? cari,
    String? roleAccess,
    String? status,
  }) async => Halaman.dari(
    await _api.get(
      '/admin/chatbot',
      query: _filter({
        'page': page,
        'per_page': 50,
        'search': cari,
        'role_access': roleAccess,
        'status': status,
      }),
    ),
    Faq.fromJson,
  );

  static Future<Halaman<LogChatbot>> logChatbot({
    int page = 1,
    String? cari,
    String? userType,
  }) async => Halaman.dari(
    await _api.get(
      '/admin/chatbot/logs',
      query: _filter({
        'page': page,
        'per_page': 30,
        'search': cari,
        'user_type': userType,
      }),
    ),
    LogChatbot.fromJson,
  );

  static Map<String, dynamic> _faqData(
    String kode,
    String pertanyaan,
    String jawaban,
    String kategori,
    String roleAccess,
    int? urutan,
    bool aktif,
  ) => {
    'kode': kode.trim(),
    'pertanyaan': pertanyaan.trim(),
    'jawaban': jawaban.trim(),
    'kategori': kategori.trim(),
    'role_access': roleAccess,
    'urutan': ?urutan,
    'is_active': aktif ? 1 : 0,
  };

  static Future<(Faq, String)> simpanFaq({
    int? id,
    required String kode,
    required String pertanyaan,
    required String jawaban,
    String kategori = 'Umum',
    required String roleAccess,
    int? urutan,
    bool aktif = true,
  }) async {
    final data = _faqData(
      kode,
      pertanyaan,
      jawaban,
      kategori,
      roleAccess,
      urutan,
      aktif,
    );
    final r = id == null
        ? await _api.post('/admin/chatbot', data: data)
        : await _api.put('/admin/chatbot/$id', data: data);
    return (
      Faq.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'FAQ tersimpan.',
    );
  }

  static Future<String> hapusFaq(int id) async =>
      (await _api.delete('/admin/chatbot/$id')).message ?? 'FAQ dihapus.';

  static Future<(Faq, String)> toggleFaq(int id) async {
    final r = await _api.post('/admin/chatbot/$id/toggle');
    return (
      Faq.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Status FAQ diperbarui.',
    );
  }

  static Future<String> bersihkanLog() async =>
      (await _api.post('/admin/chatbot/clear-logs')).message ??
      'Log dibersihkan.';

  static Future<ProfilAdmin> profil() async => ProfilAdmin.fromJson(
    (await _api.get('/admin/profil')).data as Map<String, dynamic>,
  );

  static Future<(ProfilAdmin, String)> updateProfil({
    required String nama,
    required String email,
  }) async {
    final r = await _api.post(
      '/admin/profil/update',
      data: {'nama_lengkap': nama.trim(), 'email': email.trim()},
    );
    return (
      ProfilAdmin.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Profil diperbarui.',
    );
  }

  static Future<String> gantiPassword({
    required String lama,
    required String baru,
    required String konfirmasi,
  }) async =>
      (await _api.post(
        '/admin/profil/password',
        data: {
          'current_password': lama,
          'password': baru,
          'password_confirmation': konfirmasi,
        },
      )).message ??
      'Password diubah.';
}

class SuperAdminService {
  static const roles = [
    'Admin',
    'Super Admin',
    'Pembimbing',
    'Pembimbing Lapangan',
    'Peserta',
  ];

  /// System accounts. `meta`: total_admin, total_pembimbing, total_peserta_user,
  /// total_mahasiswa, mahasiswa_tanpa_akun.
  static Future<Halaman<AkunSistem>> akun({
    int page = 1,
    String? role,
    String? cari,
  }) async => Halaman.dari(
    await _api.get(
      '/superadmin/dashboard',
      query: _filter({'page': page, 'per_page': 50, 'role': role, 'q': cari}),
    ),
    AkunSistem.fromJson,
  );

  static Future<Map<String, dynamic>> referensi() async =>
      (await _api.get('/superadmin/referensi')).data as Map<String, dynamic>;

  static Future<(AkunSistem, String)> simpanAkun({
    int? id,
    required String nama,
    required String username,
    required String email,
    String? password,
    required String role,
    String? divisiId,
    String? divisiBaru,
    int? mahasiswaId,
    bool aktif = true,
  }) async {
    final data = {
      'nama_lengkap': nama.trim(),
      'username': username.trim(),
      'email': email.trim(),
      if ((password ?? '').isNotEmpty) 'password': password,
      'role': role,
      'id_divisi': divisiId ?? '',
      'nama_divisi_baru': ?divisiBaru,
      'id_mhs': ?mahasiswaId,
      'is_active': aktif ? 1 : 0,
    };
    final r = id == null
        ? await _api.post('/superadmin/akun', data: data)
        : await _api.put('/superadmin/akun/$id', data: data);
    return (
      AkunSistem.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Akun tersimpan.',
    );
  }

  static Future<String> hapusAkun(int id) async =>
      (await _api.delete('/superadmin/akun/$id')).message ?? 'Akun dihapus.';

  /// `meta`: total_pembimbing, pembimbing_aktif, total_mahasiswa_dibimbing.
  static Future<(List<PembimbingSA>, Map<String, dynamic>)> pembimbing() async {
    final r = await _api.get('/superadmin/pembimbing');
    return (daftar(r.data, PembimbingSA.fromJson), r.meta);
  }

  /// [statusAkun]: `ada_akun` or `belum_akun`. `meta`: total_peserta,
  /// sedang_magang, akan_magang, belum_punya_akun.
  static Future<Halaman<PesertaSA>> peserta({
    int page = 1,
    String? cari,
    int? divisiId,
    String? status,
    String? statusAkun,
  }) async => Halaman.dari(
    await _api.get(
      '/superadmin/peserta',
      query: _filter({
        'page': page,
        'per_page': 30,
        'q': cari,
        'divisi_id': divisiId,
        'status': status,
        'status_akun': statusAkun,
      }),
    ),
    PesertaSA.fromJson,
  );

  static Future<Map<String, dynamic>> detailPeserta(int idMhs) async =>
      (await _api.get('/superadmin/peserta/$idMhs')).data
          as Map<String, dynamic>;

  static Future<(PesertaSA, String)> tambahPeserta(FormMahasiswa f) async {
    final r = await _api.post(
      '/superadmin/peserta',
      data: await f.keFormData(),
    );
    return (
      PesertaSA.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Peserta tersimpan.',
    );
  }

  static Future<(PesertaSA, String)> editPeserta(
    int idMhs,
    FormMahasiswa f,
  ) async {
    final r = await _api.post(
      '/superadmin/peserta/$idMhs/update',
      data: await f.keFormData(),
    );
    return (
      PesertaSA.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Peserta diperbarui.',
    );
  }

  static Future<String> hapusPeserta(int idMhs) async =>
      (await _api.delete('/superadmin/peserta/$idMhs')).message ??
      'Peserta dihapus.';

  static Future<String> buatAkunPeserta(int idMhs, {String? password}) async =>
      (await _api.post(
        '/superadmin/peserta/$idMhs/buat-akun',
        data: {if ((password ?? '').isNotEmpty) 'password': password},
      )).message ??
      'Akun dibuat.';

  static Future<String> resetPasswordPeserta(
    int idMhs, {
    String? password,
  }) async =>
      (await _api.post(
        '/superadmin/peserta/$idMhs/reset-password',
        data: {if ((password ?? '').isNotEmpty) 'new_password': password},
      )).message ??
      'Password direset.';

  static Future<ProfilAdmin> profil() async => ProfilAdmin.fromJson(
    (await _api.get('/superadmin/profil')).data as Map<String, dynamic>,
  );

  static Future<(ProfilAdmin, String)> updateProfil({
    required String nama,
    required String username,
    required String email,
    String? passwordLama,
    String? passwordBaru,
    String? konfirmasi,
  }) async {
    final r = await _api.post(
      '/superadmin/profil/update',
      data: {
        'nama_lengkap': nama.trim(),
        'username': username.trim(),
        'email': email.trim(),
        if ((passwordBaru ?? '').isNotEmpty) ...{
          'current_password': passwordLama ?? '',
          'password': passwordBaru,
          'password_confirmation': konfirmasi ?? passwordBaru,
        },
      },
    );
    return (
      ProfilAdmin.fromJson(r.data as Map<String, dynamic>),
      r.message ?? 'Profil diperbarui.',
    );
  }
}
