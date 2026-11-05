import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../login/login_page.dart';
import '../pembimbing/kelola_pembimbing/pembimbing_page.dart';
import '../peserta_magang/peserta_magang_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_kelola_akun_page.dart';
import 'admin_kelola_akun_widgets.dart';
import 'admin_profile_widgets.dart';

class AdminProfilePage extends StatefulWidget {
  final String nama;
  final String username;
  final String email;
  final String role;
  final String status;
  final bool isAdmin;

  const AdminProfilePage({
    super.key,
    this.nama = 'Super Admin PLTU',
    this.username = 'superadmin',
    this.email = 'superadmin@pltu.com',
    this.role = 'Super Admin',
    this.status = 'Aktif',
    this.isAdmin = false,
  });
  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  // Controller Data Profil
  late final TextEditingController _namaCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _roleCtrl;

  // Controller Ganti Password
  final _passLamaCtrl = TextEditingController();
  final _passBaruCtrl = TextEditingController();
  final _passKonfirmasiCtrl = TextEditingController();

  // Status Sembunyikan Password
  bool _obscurePassLama = true;
  bool _obscurePassBaru = true;
  bool _obscurePassKonfirmasi = true;

  // Indeks Tab Navigasi Bawah (4 = Profil)
  final int _currentNavIndex = 3;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.nama);
    _usernameCtrl = TextEditingController(text: widget.username);
    _emailCtrl = TextEditingController(text: widget.email);
    _roleCtrl = TextEditingController(text: widget.role);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _roleCtrl.dispose();
    _passLamaCtrl.dispose();
    _passBaruCtrl.dispose();
    _passKonfirmasiCtrl.dispose();
    super.dispose();
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
    );
  }

  // Fungsi Berpindah Halaman Lewat Bottom Nav
  void _onBottomNavTapped(int index) {
    if (index == 3) return;
    Widget target;
    if (index == 0) {
      target = const AdminKelolaAkunPage();
    } else if (index == 1) {
      target = const PembimbingPage();
    } else {
      target = const PesertaMagangPage();
    }
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => target,
        transitionDuration: Duration.zero,
      ),
    );
  }

  // Dialog Konfirmasi Keluar Akun
  void _konfirmasiLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text('Apakah Anda yakin ingin keluar dari panel Super Admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,

      // AppBar Mobile
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () {
            if (widget.isAdmin) {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const AdminDashboardPage(),
                    transitionDuration: Duration.zero,
                  ),
                );
              }
            } else {
              _onBottomNavTapped(0);
            }
          },
        ),
        title: Row(
          children: [
            Image.asset(
              'assets/logo-pln.png',
              height: 24,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Container(
              height: 18,
              width: 1,
              color: const Color(0xFFCBD5E1),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.isAdmin ? 'Profil Administrator' : 'Profil Super Admin',
                style: const TextStyle(color: AppColors.textDark, fontSize: 15.5, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),

      // Form Profil & Password Scrollable
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. KOTAK INFORMASI AKUN (Avatar, Nama, Role, Status)
            AdminProfileWidgets.buildAccountSummaryCard(
              nama: widget.nama,
              username: widget.username,
              email: widget.email,
              role: widget.role,
              status: widget.status,
            ),
            const SizedBox(height: 18),

            // 2. BAGIAN INFORMASI PROFIL
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.adminCyanLight,
                  child: const Icon(Icons.person, size: 14, color: AppColors.adminCyan),
                ),
                const SizedBox(width: 8),
                const Text('Informasi Profil', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ],
            ),
            const SizedBox(height: 2),
            const Text('Perbarui informasi akun dan keamanan password Anda.', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
            const SizedBox(height: 12),

            AdminProfileWidgets.buildInputField(label: 'Nama Lengkap', controller: _namaCtrl),
            const SizedBox(height: 10),
            AdminProfileWidgets.buildInputField(label: 'Username', controller: _usernameCtrl),
            const SizedBox(height: 10),
            AdminProfileWidgets.buildInputField(label: 'Email', controller: _emailCtrl),
            const SizedBox(height: 10),
            AdminProfileWidgets.buildInputField(label: 'Role', controller: _roleCtrl, readOnly: true),
            const SizedBox(height: 4),
            const Text('Role tidak dapat diubah melalui halaman ini.', style: TextStyle(fontSize: 10, color: AppColors.textGrey)),
            const SizedBox(height: 20),

            // 3. BAGIAN GANTI PASSWORD
            const Row(
              children: [
                Icon(Icons.lock_outline, size: 16, color: AppColors.textDark),
                SizedBox(width: 6),
                Text('Ganti Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              ],
            ),
            const SizedBox(height: 2),
            const Text('Kosongkan bagian password jika tidak ingin mengganti password Anda.', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
            const SizedBox(height: 12),

            AdminProfileWidgets.buildInputField(
              label: 'Password Lama',
              hint: 'Masukkan password lama',
              controller: _passLamaCtrl,
              isPassword: true,
              obscureText: _obscurePassLama,
              onTogglePassword: () => setState(() => _obscurePassLama = !_obscurePassLama),
            ),
            const SizedBox(height: 10),
            AdminProfileWidgets.buildInputField(
              label: 'Password Baru',
              hint: 'Masukkan password baru',
              controller: _passBaruCtrl,
              isPassword: true,
              obscureText: _obscurePassBaru,
              onTogglePassword: () => setState(() => _obscurePassBaru = !_obscurePassBaru),
            ),
            const SizedBox(height: 10),
            AdminProfileWidgets.buildInputField(
              label: 'Konfirmasi Password Baru',
              hint: 'Ulangi password baru',
              controller: _passKonfirmasiCtrl,
              isPassword: true,
              obscureText: _obscurePassKonfirmasi,
              onTogglePassword: () => setState(() => _obscurePassKonfirmasi = !_obscurePassKonfirmasi),
            ),
            const SizedBox(height: 22),

            // 4. TOMBOL AKSI: BATAL & SIMPAN PERUBAHAN
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => _onBottomNavTapped(0),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text('Batal', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _showToast('Perubahan profil berhasil disimpan!'),
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 5. TOMBOL KELUAR DARI AKUN (LOGOUT)
            Center(
              child: TextButton.icon(
                onPressed: _konfirmasiLogout,
                icon: const Icon(Icons.logout, size: 18, color: AppColors.dangerRed),
                label: const Text(
                  'Keluar dari akun',
                  style: TextStyle(color: AppColors.dangerRed, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      // 6. BOTTOM NAVIGATION BAR MOBILE
      bottomNavigationBar: widget.isAdmin
          ? null
          : AdminKelolaAkunWidgets.buildBottomNavigationBar(
              currentIndex: _currentNavIndex,
              onTap: _onBottomNavTapped,
            ),
    );
  }
}

