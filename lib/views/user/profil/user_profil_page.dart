import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import 'user_profil_widgets.dart';

/// ============================================================================
/// FILE: user_profil_page.dart
/// FOLDER: lib/views/user/profil/
/// DESKRIPSI:
/// Halaman Profil Saya & Data Penempatan Peserta Magang (Gambar 4).
/// ============================================================================

class UserProfilPage extends StatefulWidget {
  final String nama;
  final String nim;
  final String kampus;
  final String prodi;
  final String email;
  final String phone;
  final String divisi;
  final String pembimbing;
  final String periode;

  const UserProfilPage({
    super.key,
    this.nama = 'Rian Pratama',
    this.nim = '2311102001',
    this.kampus = 'Telkom University',
    this.prodi = 'S1 Informatika',
    this.email = 'rian.pratama@pltu.com',
    this.phone = '081234567801',
    this.divisi = 'Sistem Informasi',
    this.pembimbing = 'Kang Cihuy',
    this.periode = '01 Oct 2026 s/d 31 Jan 2027',
  });

  @override
  State<UserProfilPage> createState() => _UserProfilPageState();
}

class _UserProfilPageState extends State<UserProfilPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late TextEditingController _phoneCtrl;
  late TextEditingController _daruratNamaCtrl;
  late TextEditingController _daruratPhoneCtrl;

  @override
  void initState() {
    super.initState();
    _phoneCtrl = TextEditingController(text: widget.phone);
    _daruratNamaCtrl = TextEditingController(text: 'Bapak Joko Pratama (Orang Tua)');
    _daruratPhoneCtrl = TextEditingController(text: '081298765001');
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _daruratNamaCtrl.dispose();
    _daruratPhoneCtrl.dispose();
    super.dispose();
  }

  void _simpanPerubahan() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perubahan data kontak dan kontak darurat berhasil disimpan!'),
        backgroundColor: Color(0xFF1E293B),
      ),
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
        activeRoute: 'profil',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserProfilWidgets.buildHeader(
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
                // 1. Identitas Peserta Magang (Gambar 4 - Kiri)
                UserProfilWidgets.buildIdentitasPesertaCard(
                  nama: widget.nama,
                  nim: widget.nim,
                  kampus: widget.kampus,
                  prodi: widget.prodi,
                  email: widget.email,
                  phone: _phoneCtrl.text,
                ),
                const SizedBox(height: 14),

                // 2. Kontak & Kontak Darurat (Gambar 4 - Kanan)
                UserProfilWidgets.buildKontakDaruratCard(
                  phoneCtrl: _phoneCtrl,
                  daruratNamaCtrl: _daruratNamaCtrl,
                  daruratPhoneCtrl: _daruratPhoneCtrl,
                  onSimpan: _simpanPerubahan,
                ),
                const SizedBox(height: 14),

                // 3. Rincian Penempatan PKL di PLTU Adipala (Gambar 4 - Bawah)
                UserProfilWidgets.buildRincianPenempatanCard(
                  divisi: widget.divisi,
                  pembimbing: widget.pembimbing,
                  periode: widget.periode,
                  status: 'Sedang Magang',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
