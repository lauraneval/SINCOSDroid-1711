import 'package:flutter/material.dart';
import '../../models/admin.dart';
import '../../models/peserta.dart';
import '../../services/api_client.dart';
import '../../utils/formatters.dart';
import '../../utils/lampiran.dart';
import '../pembimbing/pembimbing_common.dart';

/// Shared components of the Admin and Super Admin portals.
class AdminUi {
  static const Color utama = PembimbingUi.utama;

  static void pesan(BuildContext context, String teks, {bool error = false}) =>
      PembimbingUi.pesan(context, teks, error: error);

  static Future<void> bukaUrl(BuildContext context, String? url) async {
    if (url == null) {
      return pesan(context, 'Berkas belum tersedia.', error: true);
    }
    await PembimbingUi.bukaUrl(context, url);
  }

  static Widget memuat() => PembimbingUi.memuat();

  static Widget gagal(String teks, VoidCallback onCobaLagi) =>
      PembimbingUi.gagal(teks, onCobaLagi);

  static Widget kosong(String teks) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
    child: Column(
      children: [
        const Icon(Icons.inbox_outlined, size: 40, color: Color(0xFFCBD5E1)),
        const SizedBox(height: 8),
        Text(
          teks,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
        ),
      ],
    ),
  );

  static void keluar(BuildContext context, {bool superAdmin = false}) =>
      PembimbingUi.keluar(
        context,
        pesanKonfirmasi: superAdmin
            ? 'Apakah Anda yakin ingin keluar dari Panel Super Admin?'
            : 'Apakah Anda yakin ingin keluar dari Panel Administrator PLTU?',
      );

  static Future<String?> mintaTeks(
    BuildContext context, {
    required String judul,
    required String tombol,
    String? petunjuk,
    Color warna = utama,
    bool wajib = false,
  }) => PembimbingUi.mintaCatatan(
    context,
    judul: judul,
    tombol: tombol,
    warna: warna,
    wajib: wajib,
  );

  static Future<bool> konfirmasi(
    BuildContext context, {
    required String judul,
    required String isi,
    String tombol = 'Ya',
    Color warna = const Color(0xFFDC2626),
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            judul,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Text(isi, style: const TextStyle(fontSize: 13, height: 1.4)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Batal',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: warna,
                foregroundColor: Colors.white,
              ),
              child: Text(tombol),
            ),
          ],
        ),
      ) ??
      false;

  /// Runs an API action behind a loading dialog and shows the success or error
  /// message. Returns true on success.
  static Future<bool> jalankan(
    BuildContext context,
    Future<String> Function() aksi,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: utama)),
    );
    try {
      final msg = await aksi();
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        pesan(context, msg);
      }
      return true;
    } on ApiException catch (e) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        pesan(context, e.message, error: true);
      }
      return false;
    }
  }

  /// Picks a file with format and size limits (errors are shown in a snackbar).
  static Future<LampiranTerpilih?> pilihBerkas(
    BuildContext context, {
    List<String> ekstensi = const ['pdf'],
    int maksMb = 4,
  }) => Lampiran.pilih(
    ekstensi: ekstensi,
    maksByte: maksMb * 1024 * 1024,
    onError: (m) => pesan(context, m, error: true),
  );

  static String tanggal(DateTime? d) => d != null ? Fmt.tanggalPendek(d) : '-';

  /// Maps a web application status to its mobile display label.
  static String labelStatus(String status) => switch (status) {
    'Sedang Magang' => 'Aktif',
    'Akan Magang' => 'Akan Datang',
    'Selesai Magang' => 'Selesai',
    _ => status,
  };

  static Color warnaStatus(String status) => switch (status) {
    'Sedang Magang' => const Color(0xFF10B981),
    'Akan Magang' => const Color(0xFF0EA5E9),
    'Selesai Magang' => const Color(0xFF64748B),
    'Menunggu Verifikasi' => const Color(0xFFF59E0B),
    'Ditolak' => const Color(0xFFEF4444),
    _ => const Color(0xFF64748B),
  };

  static String _iso(DateTime? d) => d == null
      ? ''
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _berkas(String? url) => url == null
      ? 'Belum dilampirkan'
      : 'Sudah dilampirkan • ketuk untuk membuka';

  /// Maps an API application to the keys used by the student list, detail and edit pages.
  static Map<String, dynamic> mapPengajuan(Pengajuan p) {
    final m = p.mahasiswa;
    return {
      'id': p.id,
      'mahasiswaId': m?.id,
      'nim': m?.nim ?? '-',
      'nama': m?.nama ?? '-',
      'jenisKelamin': m?.jenisKelamin ?? '-',
      'universitas': m?.universitas ?? '-',
      'jurusan': m?.jurusan ?? '-',
      'divisi': p.divisi ?? '-',
      'divisiId': p.divisiId,
      'pembimbing': p.namaPembimbing ?? '-',
      'pembimbingId': p.pembimbingId,
      'periode': '${tanggal(p.mulai)} s.d. ${tanggal(p.selesai)}',
      'status': p.status,
      'email': m?.email ?? '-',
      'noHp': m?.noTelepon ?? '-',
      'kontakDarurat': m?.kontakDaruratNama ?? '-',
      'noHpDarurat': m?.kontakDaruratTelepon ?? '-',
      'tglMulai': _iso(p.mulai),
      'tglSelesai': _iso(p.selesai),
      'suratPengantar': _berkas(p.suratPermohonanUrl),
      'proposal': _berkas(p.proposalUrl),
      'cv': _berkas(p.cvUrl),
      'suratPengantarUrl': p.suratPermohonanUrl,
      'proposalUrl': p.proposalUrl,
      'cvUrl': p.cvUrl,
      'suratBalasanUrl': p.suratBalasanUrl,
      'catatanAdmin': p.catatanAdmin,
      'alasanPenolakan': p.alasanPenolakan,
    };
  }

  /// Maps a Super Admin participant to the keys used by the peserta_magang pages.
  static Map<String, dynamic> mapPeserta(PesertaSA s) {
    final m = s.mahasiswa;
    final p = m.penempatan;
    final durasi = (p?.tanggalMulai != null && p?.tanggalSelesai != null)
        ? p!.tanggalSelesai!.difference(p.tanggalMulai!).inDays + 1
        : null;
    return {
      'id': m.id,
      'nama': m.nama.isEmpty ? '-' : m.nama,
      'nim': m.nim,
      'kampus': m.universitas ?? '-',
      'prodi': m.jurusan ?? '-',
      'divisi': p?.divisi ?? '-',
      'pembimbing': p?.namaPembimbing ?? 'Belum Ditentukan',
      'periode': p?.tanggalMulai != null
          ? '${tanggal(p!.tanggalMulai)} s/d ${tanggal(p.tanggalSelesai)}'
          : '-',
      'durasi': durasi != null ? '$durasi Hari' : '-',
      'status': p?.status ?? '-',
      'akunPortal': s.punyaAkun
          ? (s.akunAktif ? 'Aktif' : 'Nonaktif')
          : 'Belum Ada',
      'punyaAkun': s.punyaAkun,
      'username': s.usernameAkun,
      'jenisKelamin': m.jenisKelamin ?? '-',
      'email': m.email ?? '-',
      'noHp': m.noTelepon ?? '-',
      'kontakDarurat': m.kontakDaruratNama ?? '',
      'noHpDarurat': m.kontakDaruratTelepon ?? '',
      'passwordAwal': 'mhs123',
      'tglMulai': _iso(p?.tanggalMulai),
      'tglSelesai': _iso(p?.tanggalSelesai),
      'universitasId': s.universitasId,
      'jurusanId': s.jurusanId,
      'divisiId': s.divisiId,
    };
  }

  /// Deletion is only allowed for applications that have not started: records of
  /// active interns and alumni are protected. The server also refuses when any
  /// attendance, logbook or evaluation history exists.
  static bool bolehDihapus(String? status) =>
      status != 'Sedang Magang' && status != 'Selesai Magang';

  /// Badge colours (background, text) for a status.
  static (Color, Color) badgeStatus(String status) => switch (status) {
    'Sedang Magang' => (const Color(0xFFDCFCE7), const Color(0xFF166534)),
    'Akan Magang' => (const Color(0xFFE0F2FE), const Color(0xFF0369A1)),
    'Selesai Magang' => (const Color(0xFFF1F5F9), const Color(0xFF475569)),
    'Menunggu Verifikasi' => (const Color(0xFFFEF3C7), const Color(0xFF92400E)),
    'Ditolak' => (const Color(0xFFFEE2E2), const Color(0xFF991B1B)),
    _ => (const Color(0xFFF1F5F9), const Color(0xFF475569)),
  };

  /// Attendance correction card (approve / reject), shared with the supervisor portal.
  static Widget kartuKoreksi(
    BuildContext context,
    KoreksiAbsensi k,
    void Function(bool setujui) onReview,
  ) {
    final jam = [
      if (k.jamMasuk != null) 'Masuk ${k.jamMasuk}',
      if (k.jamPulang != null) 'Pulang ${k.jamPulang}',
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${k.pemilik?.nama ?? '-'} (${k.pemilik?.nim ?? '-'})',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${k.tanggal != null ? Fmt.tanggalPanjang(k.tanggal!) : '-'} · ${k.jenisLabel}${jam.isNotEmpty ? ' · $jam' : ''}',
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 6),
          Text(
            k.alasan,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF334155),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (k.lampiranUrl != null)
                TextButton.icon(
                  onPressed: () => bukaUrl(context, k.lampiranUrl),
                  icon: const Icon(Icons.attach_file_rounded, size: 15),
                  label: const Text('Bukti', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(foregroundColor: utama),
                ),
              const Spacer(),
              OutlinedButton(
                onPressed: () => onReview(false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                ),
                child: const Text('Tolak', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => onReview(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Setujui', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// "All ..." option followed by reference items. The value is the id as a
  /// string, or `''` for all.
  static List<DropdownMenuItem<String>> itemRef(
    List<ItemRef> data,
    String semua,
  ) => [
    DropdownMenuItem(
      value: '',
      child: Text(semua, style: const TextStyle(fontSize: 12.5)),
    ),
    ...data.map(
      (e) => DropdownMenuItem(
        value: '${e.id}',
        child: Text(
          e.nama,
          style: const TextStyle(fontSize: 12.5),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
  ];
}
