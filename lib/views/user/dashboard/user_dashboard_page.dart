import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../../login/login_page.dart';
import '../notifikasi/user_notifikasi_page.dart';
import '../presensi/user_presensi_page.dart';
import '../logbook/user_logbook_page.dart';
import '../cuti_izin/user_cuti_izin_page.dart';
import '../aduan/user_aduan_page.dart';
import '../arsip_nilai/user_arsip_nilai_page.dart';
import '../info_perusahaan/user_info_perusahaan_page.dart';
import '../profil/user_profil_page.dart';
import '../user_common.dart';
import 'user_dashboard_widgets.dart';

/// ============================================================================
/// FILE: user_dashboard_page.dart
/// FOLDER: lib/views/user/dashboard/
/// DESKRIPSI:
/// Halaman Dashboard Utama Khusus Peserta Magang (Gambar 1 & Gambar 2).
/// Menampilkan greeting, status kegiatan harian, rekap kehadiran, logbook,
/// pengumuman perusahaan, pintasan aksi cepat, notifikasi, dan floating chatbot.
/// Data diambil dari API GET /peserta/dashboard.
/// ============================================================================

class UserDashboardPage extends StatefulWidget {
  const UserDashboardPage({super.key});

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  DashboardPeserta? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PesertaService.dashboard();
      if (mounted) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  /// Buka halaman lalu muat ulang dashboard saat kembali (data bisa berubah, mis. setelah presensi).
  Future<void> _buka(Widget halaman) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
    if (mounted) _muat();
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.userCardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.userCardBorder),
        ),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Color(0xFFEF4444)),
            SizedBox(width: 8),
            Text(
              'Konfirmasi Keluar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari Portal Peserta Magang?',
          style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.userTextMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.userTextMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  Widget _bannerAlumni(String? statusMagang) {
    const warna = Color(0xFF7C3AED);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warna.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: warna.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.school_rounded, color: warna, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Masa Magang Telah Selesai',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: warna)),
                const SizedBox(height: 3),
                Text(
                  'Status Anda: ${statusMagang ?? 'Alumni'}. Presensi, logbook baru, dan aduan sudah ditutup. '
                  'Riwayat, transkrip nilai, dan sertifikat tetap dapat diakses.',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.4),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _buka(const UserArsipNilaiPage()),
                  child: const Text('Lihat nilai & sertifikat →',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: warna)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _isiDashboard(DashboardPeserta data) {
    final mhs = data.mahasiswa ?? AuthService.currentUser?.mahasiswa;

    return [
      // Greeting Banner (Gambar 1)
      UserDashboardWidgets.buildGreetingBanner(
        nama: mhs?.nama ?? AuthService.currentUser?.nama ?? '',
        nim: mhs?.nim ?? '-',
        kampus: mhs?.universitas ?? '-',
        prodi: mhs?.jurusan ?? '-',
        jamKerja: '${data.kantor.jamMulai} - ${data.kantor.jamSelesai}',
        onPresensiTap: () => _buka(const UserPresensiPage()),
      ),
      const SizedBox(height: 14),

      // Masa magang selesai (alumni) — sama dengan banner di dashboard web
      if (data.alumni) ...[
        _bannerAlumni(data.statusMagang),
        const SizedBox(height: 14),
      ],

      // Status Kegiatan Hari Ini (Gambar 1)
      UserDashboardWidgets.buildStatusKegiatanCard(
        data: data,
        onCheckInTap: () => _buka(const UserPresensiPage()),
        onLogbookTap: () => _buka(const UserLogbookPage()),
      ),
      const SizedBox(height: 14),

      // Rekap Kehadiran (Bar Chart Hadir, Telat, Izin - Gambar 1 & 2)
      UserDashboardWidgets.buildRekapKehadiranCard(
        ringkasan: data.ringkasan,
        onTapDetail: () => _buka(const UserPresensiPage()),
      ),
      const SizedBox(height: 14),

      // Pengumuman Perusahaan (Gambar 1)
      UserDashboardWidgets.buildPengumumanCard(
        pengumuman: data.pengumuman,
        onTapDetail: () => _buka(const UserInfoPerusahaanPage()),
      ),
      const SizedBox(height: 14),

      // Summary Metric Cards (Logbook, Aduan, Rata-rata Nilai, Izin - Gambar 1 & 2)
      UserDashboardWidgets.buildMetricCardsGrid(
        ringkasan: data.ringkasan,
        onLogbookTap: () => _buka(const UserLogbookPage()),
        onAduanTap: () => _buka(const UserAduanPage()),
        onNilaiTap: () => _buka(const UserArsipNilaiPage()),
        onCutiTap: () => _buka(const UserCutiIzinPage()),
      ),
      const SizedBox(height: 14),

      // Aksi Cepat / Pintasan Menu (Gambar 1 & 2)
      UserDashboardWidgets.buildAksiCepatCard(
        onPresensi: () => _buka(const UserPresensiPage()),
        onLogbook: () => _buka(const UserLogbookPage()),
        onCuti: () => _buka(const UserCutiIzinPage()),
        onAduan: () => _buka(const UserAduanPage()),
        onNilai: () => _buka(const UserArsipNilaiPage()),
        onPanduan: () => _buka(const UserInfoPerusahaanPage()),
      ),
      const SizedBox(height: 14),

      // Aktivitas & Notifikasi Terbaru (Gambar 1 & 2)
      UserDashboardWidgets.buildAktivitasNotifikasiCard(
        notifikasi: data.notifikasi,
        onTapDetail: () => _buka(const UserNotifikasiPage()),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final akun = AuthService.currentUser;
    final data = _data;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'dashboard',
        onLogout: _confirmLogout,
      ),
      floatingActionButton: UserDashboardWidgets.buildFloatingChatbot(
        onTap: () => UserUi.tampilkanChatbot(context),
      ),
      body: Column(
        children: [
          // 1. Topbar PLN & Profil Peserta (Gambar 1 & 2)
          UserDashboardWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            nama: akun?.nama ?? '',
            role: akun?.role ?? 'Peserta Magang',
            notifCount: data?.notifikasiBelumDibaca ?? 0,
            onNotifTap: () => _buka(const UserNotifikasiPage()),
            onProfilTap: () => _buka(const UserProfilPage()),
          ),

          // 2. Konten Dashboard (Scrollable)
          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80), // extra bottom padding for floating chatbot
                children: data != null
                    ? _isiDashboard(data)
                    : [_error != null ? UserUi.gagal(_error!, _muat) : UserUi.memuat()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
