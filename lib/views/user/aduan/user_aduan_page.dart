import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import 'user_aduan_widgets.dart';

/// ============================================================================
/// FILE: user_aduan_page.dart
/// FOLDER: lib/views/user/aduan/
/// DESKRIPSI:
/// Halaman Aduan Masalah & Kendala Peserta Magang (Gambar 4 & Gambar 5).
/// ============================================================================

class UserAduanPage extends StatefulWidget {
  final String nama;

  const UserAduanPage({
    super.key,
    this.nama = 'Rian Pratama',
  });

  @override
  State<UserAduanPage> createState() => _UserAduanPageState();
}

class _UserAduanPageState extends State<UserAduanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Map<String, dynamic>> _daftarAduan = [];

  void _bukaModalAduan() {
    UserAduanWidgets.showBuatAduanModal(
      context: context,
      onSubmit: (data) {
        setState(() {
          _daftarAduan.insert(0, data);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aduan resmi berhasil dikirimkan ke tim pembimbing.'),
            backgroundColor: Color(0xFF1E293B),
          ),
        );
      },
    );
  }

  void _confirmLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'aduan',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserAduanWidgets.buildHeader(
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
                // Header Action Box & Tombol "+ Buat Aduan Baru" (Gambar 4)
                UserAduanWidgets.buildActionHeader(
                  onBuatAduan: _bukaModalAduan,
                ),
                const SizedBox(height: 16),

                // List Data atau Empty State (Gambar 4)
                if (_daftarAduan.isEmpty)
                  UserAduanWidgets.buildEmptyState(
                    onBuatAduan: _bukaModalAduan,
                  )
                else
                  ..._daftarAduan.map(
                    (item) => UserAduanWidgets.buildAduanItemCard(
                      data: item,
                      onDetail: () {},
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
