import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/akun.dart';
import '../../models/peserta.dart';
import '../../services/auth_service.dart';
import '../../utils/formatters.dart';
import '../login/login_page.dart';

/// Shared components of the supervisor portal and adapters from API models to
/// the maps consumed by the supervisor widgets.
class PembimbingUi {
  static const Color utama = Color(0xFF00A2B9);

  static String get namaAkun => AuthService.currentUser?.nama ?? '';

  static void pesan(BuildContext context, String teks, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(teks),
          behavior: SnackBarBehavior.floating,
          backgroundColor: error ? const Color(0xFFDC2626) : utama,
        ),
      );
  }

  static Future<void> bukaUrl(BuildContext context, String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      pesan(context, 'Lampiran tidak dapat dibuka.', error: true);
    }
  }

  static Widget memuat() => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: CircularProgressIndicator(color: utama),
    ),
  );

  static Widget gagal(String teks, VoidCallback onCobaLagi) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: Color(0xFF94A3B8),
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            teks,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
          ),
          TextButton.icon(
            onPressed: onCobaLagi,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Coba lagi'),
            style: TextButton.styleFrom(foregroundColor: utama),
          ),
        ],
      ),
    ),
  );

  /// Confirms sign-out, revokes the token and returns to the login page.
  static void keluar(
    BuildContext context, {
    String pesanKonfirmasi =
        'Apakah Anda yakin ingin keluar dari akun Pembimbing Lapangan?',
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.redAccent),
            SizedBox(width: 8),
            Text(
              'Konfirmasi Keluar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          pesanKonfirmasi,
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  /// Optional review note dialog. Returns null when cancelled.
  static Future<String?> mintaCatatan(
    BuildContext context, {
    required String judul,
    required String tombol,
    Color warna = utama,
    bool wajib = false,
  }) {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          judul,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: wajib
                ? 'Tulis catatan untuk peserta...'
                : 'Catatan untuk peserta (opsional)',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (wajib && ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, ctrl.text.trim());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: warna,
              foregroundColor: Colors.white,
            ),
            child: Text(tombol),
          ),
        ],
      ),
    );
  }

  // Adapters: API models to the map keys used by the supervisor widgets.

  static String _tgl(DateTime? d) => d != null ? Fmt.tanggalPendek(d) : '-';

  static Map<String, dynamic> mahasiswa(Mahasiswa m) {
    final p = m.penempatan;
    return {
      'id': m.id,
      'nama': m.nama,
      'nim': m.nim,
      'kampus': m.universitas ?? '-',
      'prodi': m.jurusan ?? '-',
      'divisi': p?.divisi ?? '-',
      'telepon': m.noTelepon ?? '-',
      'email': m.email ?? '-',
      'wali': m.kontakDaruratTelepon != null
          ? 'Wali (${m.kontakDaruratNama ?? '-'}): ${m.kontakDaruratTelepon}'
          : '-',
      'periode': p?.tanggalMulai != null
          ? '${_tgl(p!.tanggalMulai)} s/d ${_tgl(p.tanggalSelesai)}'
          : '-',
      'status': p?.status ?? '-',
    };
  }

  static Map<String, dynamic> presensi(Absensi a) => {
    'id': a.id,
    'nama': a.pemilik?.nama ?? '-',
    'nim': a.pemilik?.nim ?? '-',
    'tanggal': a.tanggal != null ? Fmt.tanggalPanjang(a.tanggal!) : '-',
    'jamMasuk': a.checkInAt != null ? '${Fmt.jam(a.checkInAt!)} WIB' : '--:--',
    'jamPulang': a.checkOutAt != null
        ? '${Fmt.jam(a.checkOutAt!)} WIB'
        : '--:--',
    'jarak': a.jarakMasuk != null ? '${a.jarakMasuk!.round()} m' : '-',
    'status': a.statusLabel,
    'statusKey': a.status,
    'catatan': a.catatan ?? '-',
  };

  static Map<String, dynamic> logbook(Logbook l) => {
    'id': l.id,
    'nama': l.pemilik?.nama ?? '-',
    'nim': l.pemilik?.nim ?? '-',
    'tanggal': l.tanggal != null ? Fmt.tanggalPanjang(l.tanggal!) : '-',
    'tglIso': l.tanggal?.toIso8601String().substring(0, 10) ?? '',
    'waktu': '${l.jamKerja} WIB',
    'jamDetail': l.jamKerja,
    'judul': l.judul,
    'aktivitas': l.aktivitas,
    'output': (l.hasil ?? '').isEmpty ? '-' : l.hasil,
    'kendala': (l.kendala ?? '').isEmpty ? '-' : l.kendala,
    'solusi': (l.solusi ?? '').isEmpty ? '-' : l.solusi,
    'rencana': (l.rencana ?? '').isEmpty ? '-' : l.rencana,
    'catatan': l.catatanReview ?? '',
    'status': l.statusLabel,
    'statusKey': l.status,
    'lampiranUrl': l.lampiranUrl,
    'lampiranNama': l.lampiranNama,
  };

  static Map<String, dynamic> cuti(Cuti c) => {
    'id': c.id,
    'nama': c.pemilik?.nama ?? '-',
    'nim': c.pemilik?.nim ?? '-',
    'jenis': c.jenisLabel,
    'periode': '${_tgl(c.mulai)} s/d ${_tgl(c.selesai)} (${c.hari} hari)',
    'alasan': c.alasan,
    'catatan': c.catatanReview ?? '',
    'status': c.statusLabel,
    'statusKey': c.status,
    'lampiranUrl': c.lampiranUrl,
    'kontak': c.kontakDarurat ?? '-',
  };

  static Map<String, dynamic> aduan(Aduan a) {
    final publik = a.balasan.where((b) => !b.catatanInternal).toList();
    return {
      'id': a.id,
      'tiket': a.nomor,
      'nama': a.pemilik?.nama ?? '-',
      'nim': a.pemilik?.nim ?? '-',
      'subjek': a.judul,
      'kategori': a.kategoriLabel,
      'prioritas': a.prioritasLabel,
      'prioritasKey': a.prioritas,
      'uraian': a.deskripsi,
      'waktu': a.diajukan != null
          ? '${Fmt.tanggalPendek(Fmt.wib(a.diajukan!))}, ${Fmt.jam(a.diajukan!)} WIB'
          : '-',
      'status': a.statusLabel,
      'statusKey': a.status,
      'tanggapan': publik.isNotEmpty ? publik.last.pesan : '',
      'lampiranUrl': a.lampiranUrl,
      'balasan': a.balasan
          .map(
            (b) => {
              'pesan': b.pesan,
              'penulis': b.penulis,
              'internal': b.catatanInternal,
              'waktu': b.waktu != null
                  ? '${Fmt.tanggalPendek(Fmt.wib(b.waktu!))} ${Fmt.jam(b.waktu!)}'
                  : '',
            },
          )
          .toList(),
    };
  }
}
