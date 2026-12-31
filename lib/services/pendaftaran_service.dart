import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import '../utils/lampiran.dart';
import 'api_client.dart';

// Public internship application for prospective participants (no login),
// via /api/pendaftaran. Mirrors the web form at /pengajuan-magang.

/// Dropdown option (university, major or division).
class OpsiPendaftaran {
  final int id;
  final String nama;

  OpsiPendaftaran(this.id, this.nama);

  factory OpsiPendaftaran.fromJson(Map<String, dynamic> j) =>
      OpsiPendaftaran(j['id'] as int, j['nama'] as String? ?? '');
}

class ReferensiPendaftaran {
  final List<OpsiPendaftaran> universitas;
  final List<OpsiPendaftaran> jurusan;
  final List<OpsiPendaftaran> divisi;

  ReferensiPendaftaran({
    required this.universitas,
    required this.jurusan,
    required this.divisi,
  });

  static List<OpsiPendaftaran> _daftar(dynamic v) => ((v as List?) ?? [])
      .map((e) => OpsiPendaftaran.fromJson(e as Map<String, dynamic>))
      .toList();

  factory ReferensiPendaftaran.fromJson(Map<String, dynamic> j) =>
      ReferensiPendaftaran(
        universitas: _daftar(j['universitas']),
        jurusan: _daftar(j['jurusan']),
        divisi: _daftar(j['divisi']),
      );
}

class PendaftaranService {
  static ApiClient get _api => ApiClient.instance;

  static Future<ReferensiPendaftaran> referensi() async =>
      ReferensiPendaftaran.fromJson(
        (await _api.get('/pendaftaran/referensi')).data as Map<String, dynamic>,
      );

  /// Finds an id by name, case-insensitively. Returns null for a new name,
  /// which is then submitted as `"new"`.
  static int? cariId(List<OpsiPendaftaran> daftar, String nama) {
    final kunci = nama.trim().toLowerCase();
    for (final o in daftar) {
      if (o.nama.trim().toLowerCase() == kunci) return o.id;
    }
    return null;
  }

  /// Submits the application and returns the server's success message.
  /// Validation errors surface as an [ApiException] with per-field errors.
  static Future<String> kirim({
    required String namaLengkap,
    required String nim,
    required String jenisKelamin,
    required String email,
    required String noTelepon,
    String? kontakDaruratNama,
    String? kontakDaruratTelepon,
    int? universitasId,
    required String namaUniversitas,
    int? jurusanId,
    required String namaJurusan,
    required DateTime tanggalMulai,
    required DateTime tanggalSelesai,
    required LampiranTerpilih cv,
    required LampiranTerpilih proposal,
    required LampiranTerpilih suratPermohonan,
  }) async {
    final tgl = DateFormat('yyyy-MM-dd');
    final response = await _api.post(
      '/pendaftaran',
      data: FormData.fromMap({
        'nama_lengkap': namaLengkap.trim(),
        'nim': nim.trim(),
        'jenis_kelamin': jenisKelamin,
        'email': email.trim(),
        'no_telepon': noTelepon.trim(),
        'emergency_contact_name': kontakDaruratNama?.trim() ?? '',
        'emergency_contact_phone': kontakDaruratTelepon?.trim() ?? '',
        'universitas_id': universitasId?.toString() ?? 'new',
        if (universitasId == null)
          'nama_universitas_baru': namaUniversitas.trim(),
        'jurusan_id': jurusanId?.toString() ?? 'new',
        if (jurusanId == null) 'nama_jurusan_baru': namaJurusan.trim(),
        'tanggal_mulai': tgl.format(tanggalMulai),
        'tanggal_selesai': tgl.format(tanggalSelesai),
        'cv': await cv.toMultipart(),
        'proposal': await proposal.toMultipart(),
        'surat_permohonan': await suratPermohonan.toMultipart(),
      }),
    );
    return response.message ?? 'Pengajuan magang berhasil dikirim.';
  }
}
