import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:geolocator/geolocator.dart';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import '../models/akun.dart';
import '../models/peserta.dart';
import '../utils/lampiran.dart';
import 'api_client.dart';
import 'auth_service.dart';

// Participant portal endpoints (/api/peserta/*).

ApiClient get _api => ApiClient.instance;

String _tgl(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

class PesertaService {
  /// Latest alumni status of the signed-in student, refreshed by the dashboard
  /// and today's attendance.
  static (int, bool)? _alumni;

  /// True once the internship has ended; submissions (logbook, absence,
  /// complaints, corrections) are then locked.
  static bool get alumni {
    final mhs = AuthService.currentUser?.mahasiswa;
    if (mhs == null) return false;
    final cache = _alumni;
    return cache != null && cache.$1 == mhs.id ? cache.$2 : mhs.alumni;
  }

  static void _catatAlumni(bool alumni) {
    final id = AuthService.currentUser?.mahasiswa?.id;
    if (id != null) _alumni = (id, alumni);
  }

  static Future<DashboardPeserta> dashboard() async {
    final data = DashboardPeserta.fromJson(
      (await _api.get('/peserta/dashboard')).data as Map<String, dynamic>,
    );
    _catatAlumni(data.alumni);
    NotifikasiService.belumDibaca.value = data.notifikasiBelumDibaca;
    return data;
  }

  static ReferensiPeserta? _referensi;

  /// Dropdown options (leave types, complaint categories, ...), cached after the first load.
  static Future<ReferensiPeserta> referensi() async =>
      _referensi ??= ReferensiPeserta.fromJson(
        (await _api.get('/peserta/referensi')).data as Map<String, dynamic>,
      );

  static Future<Mahasiswa> profil() async {
    final data =
        (await _api.get('/peserta/profil')).data as Map<String, dynamic>;
    return Mahasiswa.fromJson(data['mahasiswa'] as Map<String, dynamic>);
  }

  static Future<Mahasiswa> updateProfil({
    required String noTelepon,
    required String kontakDaruratNama,
    required String kontakDaruratTelepon,
  }) async {
    final response = await _api.post(
      '/peserta/profil/update',
      data: {
        'no_telepon': noTelepon,
        'emergency_contact_name': kontakDaruratNama,
        'emergency_contact_phone': kontakDaruratTelepon,
      },
    );
    await AuthService.refreshUser();
    return Mahasiswa.fromJson(response.data as Map<String, dynamic>);
  }
}

class PresensiService {
  static Future<AbsensiHariIni> hariIni() async {
    final data = AbsensiHariIni.fromJson(
      (await _api.get('/peserta/absensi/today')).data as Map<String, dynamic>,
    );
    PesertaService._catatAlumni(data.alumni);
    return data;
  }

  /// Watermarked selfie (PNG, same as the web) as a multipart file.
  static MultipartFile? _selfie(Uint8List? png, String prefix) => png == null
      ? null
      : MultipartFile.fromBytes(
          png,
          filename: '${prefix}_${DateTime.now().millisecondsSinceEpoch}.png',
        );

  /// Returns the server's success message. [catatan] is an optional note, as on the web.
  static Future<String> checkIn(
    Position posisi, {
    Uint8List? selfie,
    String? catatan,
  }) async {
    final response = await _api.post(
      '/peserta/absensi/check-in',
      data: FormData.fromMap({
        'latitude': posisi.latitude,
        'longitude': posisi.longitude,
        'accuracy': posisi.accuracy,
        'selfie_image': ?_selfie(selfie, 'selfie_in'),
        if ((catatan ?? '').trim().isNotEmpty) 'notes': catatan!.trim(),
      }),
    );
    return response.message ?? 'Check-in berhasil.';
  }

  static Future<String> checkOut(Position? posisi, {Uint8List? selfie}) async {
    final response = await _api.post(
      '/peserta/absensi/check-out',
      data: FormData.fromMap({
        'latitude': ?posisi?.latitude,
        'longitude': ?posisi?.longitude,
        'selfie_image': ?_selfie(selfie, 'selfie_out'),
      }),
    );
    return response.message ?? 'Check-out berhasil.';
  }

  static Future<Halaman<Absensi>> riwayat({
    int page = 1,
    int? bulan,
    int? tahun,
  }) async => Halaman.dari(
    await _api.get(
      '/peserta/absensi/history',
      query: {'page': page, 'month': ?bulan, 'year': ?tahun},
    ),
    Absensi.fromJson,
  );

  static Future<Halaman<KoreksiAbsensi>> daftarKoreksi({int page = 1}) async =>
      Halaman.dari(
        await _api.get('/peserta/absensi/koreksi', query: {'page': page}),
        KoreksiAbsensi.fromJson,
      );

  static const ekstensiLampiran = ['jpg', 'jpeg', 'png', 'pdf'];
  static const maksLampiranByte = 5 * 1024 * 1024;

  static Future<String> ajukanKoreksi({
    required DateTime tanggal,
    required String jenis,
    String? jamMasuk,
    String? jamPulang,
    required String alasan,
    LampiranTerpilih? lampiran,
  }) async {
    final response = await _api.post(
      '/peserta/absensi/koreksi',
      data: FormData.fromMap({
        'correction_date': _tgl(tanggal),
        'correction_type': jenis,
        'requested_check_in_at': ?jamMasuk,
        'requested_check_out_at': ?jamPulang,
        'reason': alasan,
        'attachment': ?await lampiran?.toMultipart(),
      }),
    );
    return response.message ?? 'Pengajuan koreksi terkirim.';
  }
}

class LogbookService {
  static const ekstensiLampiran = ['jpg', 'jpeg', 'png', 'pdf', 'docx'];
  static const maksLampiranByte = 10 * 1024 * 1024;

  static Future<Halaman<Logbook>> daftar({
    int page = 1,
    String? status,
    String? cari,
  }) async => Halaman.dari(
    await _api.get(
      '/peserta/logbook',
      query: {
        'page': page,
        if (status != null && status != 'all') 'status': status,
        if (cari != null && cari.isNotEmpty) 'search': cari,
      },
    ),
    Logbook.fromJson,
  );

  static Future<Logbook> detail(int id) async => Logbook.fromJson(
    (await _api.get('/peserta/logbook/$id')).data as Map<String, dynamic>,
  );

  static Future<LogbookPreset> preset(DateTime tanggal) async =>
      LogbookPreset.fromJson(
        (await _api.get(
              '/peserta/logbook/preset',
              query: {'date': _tgl(tanggal)},
            )).data
            as Map<String, dynamic>,
      );

  /// Set [kirim] to true to submit to the supervisor, or false to save a draft.
  /// Returns the server message.
  static Future<String> simpan({
    required DateTime tanggal,
    required String judul,
    required String aktivitas,
    String? hasil,
    String? kendala,
    String? solusi,
    String? rencana,
    String? jamMulai,
    String? jamSelesai,
    LampiranTerpilih? lampiran,
    required bool kirim,
  }) async {
    String? isi(String? s) => (s ?? '').trim().isEmpty ? null : s!.trim();

    final response = await _api.post(
      '/peserta/logbook/store',
      data: FormData.fromMap({
        'logbook_date': _tgl(tanggal),
        'title': judul.trim(),
        'activity': aktivitas.trim(),
        'result': ?isi(hasil),
        'obstacle': ?isi(kendala),
        'solution': ?isi(solusi),
        'next_plan': ?isi(rencana),
        'start_time': ?jamMulai,
        'end_time': ?jamSelesai,
        'action_type': kirim ? 'submit' : 'draft',
        'attachment': ?await lampiran?.toMultipart(),
      }),
    );
    return response.message ?? 'Logbook tersimpan.';
  }
}

class CutiService {
  static const ekstensiLampiran = ['jpg', 'jpeg', 'png', 'pdf'];
  static const maksLampiranByte = 5 * 1024 * 1024;

  static Future<Halaman<Cuti>> daftar({int page = 1, int perPage = 10}) async =>
      Halaman.dari(
        await _api.get(
          '/peserta/cuti',
          query: {'page': page, 'per_page': perPage},
        ),
        Cuti.fromJson,
      );

  static Future<String> ajukan({
    required String jenis,
    required DateTime mulai,
    required DateTime selesai,
    required String alasan,
    String? kontakDarurat,
    LampiranTerpilih? lampiran,
  }) async {
    final response = await _api.post(
      '/peserta/cuti/store',
      data: FormData.fromMap({
        'leave_type': jenis,
        'start_date': _tgl(mulai),
        'end_date': _tgl(selesai),
        'reason': alasan.trim(),
        if ((kontakDarurat ?? '').trim().isNotEmpty)
          'emergency_contact': kontakDarurat!.trim(),
        'attachment': ?await lampiran?.toMultipart(),
      }),
    );
    return response.message ?? 'Pengajuan terkirim.';
  }

  static Future<String> batalkan(int id) async =>
      (await _api.post('/peserta/cuti/$id/cancel')).message ??
      'Pengajuan dibatalkan.';
}

class AduanService {
  static const ekstensiLampiran = ['jpg', 'jpeg', 'png', 'pdf', 'docx'];
  static const maksLampiranByte = 10 * 1024 * 1024;

  static Future<Halaman<Aduan>> daftar({
    int page = 1,
    String? kategori,
    String? status,
  }) async => Halaman.dari(
    await _api.get(
      '/peserta/aduan',
      query: {
        'page': page,
        if (kategori != null && kategori != 'all') 'category': kategori,
        if (status != null && status != 'all') 'status': status,
      },
    ),
    Aduan.fromJson,
  );

  static Future<Aduan> detail(int id) async => Aduan.fromJson(
    (await _api.get('/peserta/aduan/$id')).data as Map<String, dynamic>,
  );

  static Future<(Aduan, String)> kirim({
    required String kategori,
    required String judul,
    required String deskripsi,
    required String prioritas,
    required String kerahasiaan,
    LampiranTerpilih? lampiran,
  }) async {
    final response = await _api.post(
      '/peserta/aduan/store',
      data: FormData.fromMap({
        'category': kategori,
        'title': judul.trim(),
        'description': deskripsi.trim(),
        'priority': prioritas,
        'confidentiality': kerahasiaan,
        'attachment': ?await lampiran?.toMultipart(),
      }),
    );
    return (
      Aduan.fromJson(response.data as Map<String, dynamic>),
      response.message ?? 'Aduan terkirim.',
    );
  }

  static Future<Aduan> balas(int id, String pesan) async => Aduan.fromJson(
    (await _api.post(
          '/peserta/aduan/$id/reply',
          data: {'message': pesan.trim()},
        )).data
        as Map<String, dynamic>,
  );
}

class NilaiService {
  /// The certificate issued by the admin (`{nomor, tanggal_terbit, penandatangan, url}`),
  /// or null when none has been issued yet.
  static Future<Map<String, dynamic>?> sertifikat() async =>
      (await _api.get('/peserta/sertifikat')).data as Map<String, dynamic>?;

  /// Returns (evaluations, average, highest, lowest).
  static Future<(List<Evaluasi>, double, double, double)> daftar() async {
    final response = await _api.get('/peserta/nilai');
    final items = ((response.data as List?) ?? [])
        .map((e) => Evaluasi.fromJson(e as Map<String, dynamic>))
        .toList();
    return (
      items,
      parseAngka(response.meta['average_score']) ?? 0,
      parseAngka(response.meta['highest_score']) ?? 0,
      parseAngka(response.meta['lowest_score']) ?? 0,
    );
  }
}

/// Exports a recap, like the export buttons on the web. The server returns a
/// signed download URL (valid for 10 minutes) that is opened in the browser.
class ExportService {
  static const absensiPdf = 'absensi-pdf';
  static const absensiExcel = 'absensi-excel';
  static const logbookPdf = 'logbook-pdf';
  static const logbookExcel = 'logbook-excel';
  static const nilaiPdf = 'nilai-pdf';

  static Future<String> tautan(String jenis) async {
    final response = await _api.get('/peserta/export/$jenis');
    return (response.data as Map<String, dynamic>)['url'] as String;
  }
}

class InformasiService {
  static Future<InfoPerusahaan> semua() async => InfoPerusahaan.fromJson(
    (await _api.get('/peserta/informasi')).data as Map<String, dynamic>,
  );
}

class NotifikasiService {
  /// Unread notification count for the header bell (null until loaded).
  static final belumDibaca = ValueNotifier<int?>(null);
  static bool _memuatJumlah = false;

  /// Returns (notification page, unread count).
  static Future<(Halaman<Notifikasi>, int)> daftar({int page = 1}) async {
    final response = await _api.get('/notifikasi', query: {'page': page});
    final belum = (response.meta['unread_count'] as num?)?.toInt() ?? 0;
    belumDibaca.value = belum;
    return (Halaman.dari(response, Notifikasi.fromJson), belum);
  }

  /// Refreshes the unread count; network failures are ignored.
  static Future<void> perbaruiJumlah() async {
    if (_memuatJumlah) return;
    _memuatJumlah = true;
    try {
      await daftar();
    } on ApiException {
      // keep showing the bell without a count
    } finally {
      _memuatJumlah = false;
    }
  }

  static Future<void> tandaiDibaca(int id) => _api.post('/notifikasi/$id/read');

  static Future<void> tandaiSemuaDibaca() async {
    await _api.post('/notifikasi/read-all');
    belumDibaca.value = 0;
  }
}

class ChatbotService {
  static Future<List<FaqItem>> pertanyaan() async {
    final response = await _api.get('/chatbot/questions');
    return ((response.data as List?) ?? [])
        .map(
          (q) => FaqItem(
            id: q['id'] as int,
            pertanyaan: q['pertanyaan'] as String? ?? '',
            kategori: q['kategori'] as String? ?? 'Umum',
          ),
        )
        .toList();
  }

  static Future<String> jawaban(int id) async =>
      ((await _api.post('/chatbot/answer', data: {'faq_id': id})).data
              as Map<String, dynamic>)['jawaban']
          as String? ??
      '';
}
