import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../presensi/user_presensi_page.dart';
import 'user_info_perusahaan_widgets.dart';

/// ============================================================================
/// FILE: user_info_perusahaan_page.dart
/// FOLDER: lib/views/user/info_perusahaan/
/// DESKRIPSI:
/// Halaman Informasi Perusahaan & Panduan Magang Peserta Magang (Gambar 1, 2, dan 3).
/// ============================================================================

class UserInfoPerusahaanPage extends StatefulWidget {
  final String nama;
  final String divisi;
  final String pembimbing;
  final String tglMulai;
  final String tglSelesai;

  const UserInfoPerusahaanPage({
    super.key,
    this.nama = 'Rian Pratama',
    this.divisi = 'Sistem Informasi',
    this.pembimbing = 'Kang Cihuy',
    this.tglMulai = '01 Oct 2026',
    this.tglSelesai = '31 Jan 2027',
  });

  @override
  State<UserInfoPerusahaanPage> createState() => _UserInfoPerusahaanPageState();
}

class _UserInfoPerusahaanPageState extends State<UserInfoPerusahaanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _confirmLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _unduhDokumen(String filename) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mengunduh "$filename"... Berkas siap dibuka.'),
        backgroundColor: const Color(0xFF1E293B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'info_perusahaan',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserInfoPerusahaanWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: widget.nama,
          ),

          // 2. Konten Scrollable
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. Profil Perusahaan (Gambar 1)
                UserInfoPerusahaanWidgets.buildProfilPerusahaanCard(),
                const SizedBox(height: 14),

                // 2. Penempatan & Jadwal Magang (Gambar 1)
                UserInfoPerusahaanWidgets.buildPenempatanJadwalCard(
                  divisi: widget.divisi,
                  pembimbing: widget.pembimbing,
                  tglMulai: widget.tglMulai,
                  tglSelesai: widget.tglSelesai,
                  onBukaPresensi: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const UserPresensiPage()),
                    );
                  },
                ),
                const SizedBox(height: 14),

                // 3. Tata Tertib Magang (Gambar 2)
                UserInfoPerusahaanWidgets.buildTataTertibCard(),
                const SizedBox(height: 14),

                // 4. Prosedur Keselamatan Kerja (K3) (Gambar 2)
                UserInfoPerusahaanWidgets.buildK3ProcedureCard(),
                const SizedBox(height: 14),

                // 5. Kontak Penting & Dokumen Panduan (Gambar 3)
                UserInfoPerusahaanWidgets.buildKontakDokumenCard(
                  onUnduhDokumen: _unduhDokumen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
