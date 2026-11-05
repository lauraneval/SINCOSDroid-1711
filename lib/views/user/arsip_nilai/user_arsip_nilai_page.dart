import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import 'user_arsip_nilai_widgets.dart';

/// ============================================================================
/// FILE: user_arsip_nilai_page.dart
/// FOLDER: lib/views/user/arsip_nilai/
/// DESKRIPSI:
/// Halaman Arsip Nilai & Rekapitulasi Evaluasi Peserta Magang (Gambar 6).
/// ============================================================================

class UserArsipNilaiPage extends StatefulWidget {
  final String nama;

  const UserArsipNilaiPage({
    super.key,
    this.nama = 'Rian Pratama',
  });

  @override
  State<UserArsipNilaiPage> createState() => _UserArsipNilaiPageState();
}

class _UserArsipNilaiPageState extends State<UserArsipNilaiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Data Evaluasi Awal (Bisa kosong sesuai Gambar 6, atau ditampilkan bila ada publikasi)
  final List<Map<String, dynamic>> _daftarEvaluasi = [];

  void _confirmLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int sesiCount = _daftarEvaluasi.length;
    final String avgScore = sesiCount > 0 ? '88.5' : '-';
    final String maxScore = sesiCount > 0 ? '88.5' : '-';

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'arsip_nilai',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserArsipNilaiWidgets.buildHeader(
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
                // 3 Kartu Ringkasan Nilai (Sesuai Gambar 6)
                UserArsipNilaiWidgets.buildSummaryCards(
                  rataRata: avgScore,
                  nilaiTertinggi: maxScore,
                  sesiPublikasi: sesiCount,
                ),
                const SizedBox(height: 16),

                // Kondisi: Jika kosong tampilkan Empty State Bintang (Gambar 6)
                if (_daftarEvaluasi.isEmpty)
                  UserArsipNilaiWidgets.buildEmptyState()
                else
                  ..._daftarEvaluasi.map(
                    (item) => UserArsipNilaiWidgets.buildEvaluasiCard(data: item),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
