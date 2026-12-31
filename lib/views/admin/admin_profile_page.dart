import 'package:flutter/material.dart';
import 'admin_dashboard_widgets.dart';
import '../common/app_header_bar.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';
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
  late final TextEditingController _namaCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _roleCtrl;

  final _passLamaCtrl = TextEditingController();
  final _passBaruCtrl = TextEditingController();
  final _passKonfirmasiCtrl = TextEditingController();

  bool _obscurePassLama = true;
  bool _obscurePassBaru = true;
  bool _obscurePassKonfirmasi = true;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.nama);
    _usernameCtrl = TextEditingController(text: widget.username);
    _emailCtrl = TextEditingController(text: widget.email);
    _roleCtrl = TextEditingController(text: widget.role);
    _muat();
  }

  ProfilAdmin? _profil;
  bool _menyimpan = false;

  Future<void> _muat() async {
    try {
      final p = widget.isAdmin
          ? await AdminService.profil()
          : await SuperAdminService.profil();
      if (!mounted) return;
      setState(() => _isi(p));
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    }
  }

  void _isi(ProfilAdmin p) {
    _profil = p;
    _namaCtrl.text = p.nama;
    _usernameCtrl.text = p.username;
    _emailCtrl.text = p.email;
    _roleCtrl.text = p.role;
  }

  Future<void> _simpan() async {
    if (_passBaruCtrl.text.isNotEmpty &&
        _passBaruCtrl.text != _passKonfirmasiCtrl.text) {
      AdminUi.pesan(
        context,
        'Konfirmasi password baru tidak cocok.',
        error: true,
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _menyimpan = true);
    try {
      final ProfilAdmin p;
      String msg;
      if (widget.isAdmin) {
        // Like the web AdminProfileController, profile details and password are updated separately.
        (p, msg) = await AdminService.updateProfil(
          nama: _namaCtrl.text,
          email: _emailCtrl.text,
        );
        if (_passBaruCtrl.text.isNotEmpty) {
          msg = await AdminService.gantiPassword(
            lama: _passLamaCtrl.text,
            baru: _passBaruCtrl.text,
            konfirmasi: _passKonfirmasiCtrl.text,
          );
        }
      } else {
        (p, msg) = await SuperAdminService.updateProfil(
          nama: _namaCtrl.text,
          username: _usernameCtrl.text,
          email: _emailCtrl.text,
          passwordLama: _passLamaCtrl.text,
          passwordBaru: _passBaruCtrl.text,
          konfirmasi: _passKonfirmasiCtrl.text,
        );
      }
      if (!mounted) return;
      setState(() {
        _isi(p);
        _passLamaCtrl.clear();
        _passBaruCtrl.clear();
        _passKonfirmasiCtrl.clear();
      });
      AdminUi.pesan(context, msg);
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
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
        pageBuilder: (_, _, _) => target,
        transitionDuration: Duration.zero,
      ),
    );
  }

  void _konfirmasiLogout() =>
      AdminUi.keluar(context, superAdmin: !widget.isAdmin);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: widget.isAdmin
          ? AdminDashboardWidgets.buildDrawer(context, currentRoute: 'profil')
          : AdminKelolaAkunWidgets.buildDrawer(context, currentRoute: 'profil'),
      body: Column(
        children: [
          AppHeader(
            onBack: () {
              if (widget.isAdmin) {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacement(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, _, _) => const AdminDashboardPage(),
                      transitionDuration: Duration.zero,
                    ),
                  );
                }
              } else if (Navigator.canPop(context)) {
                // Opened from the header avatar, so go back to the previous page.
                Navigator.pop(context);
              } else {
                _onBottomNavTapped(0);
              }
            },
            judul: widget.isAdmin
                ? 'Profil Administrator'
                : 'Profil Super Admin',
            deskripsi: 'Kelola informasi akun dan keamanan kata sandi Anda.',
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AdminProfileWidgets.buildAccountSummaryCard(
                    nama: _profil?.nama ?? widget.nama,
                    username: _profil?.username ?? widget.username,
                    email: _profil?.email ?? widget.email,
                    role: _profil?.role ?? widget.role,
                    status: widget.status,
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.adminCyanLight,
                        child: const Icon(
                          Icons.person,
                          size: 14,
                          color: AppColors.adminCyan,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Informasi Profil',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Perbarui informasi akun dan keamanan password Anda.',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 12),

                  AdminProfileWidgets.buildInputField(
                    label: 'Nama Lengkap',
                    controller: _namaCtrl,
                  ),
                  const SizedBox(height: 10),
                  // Admins cannot change their username (same as the web); super admins can.
                  AdminProfileWidgets.buildInputField(
                    label: 'Username',
                    controller: _usernameCtrl,
                    readOnly: widget.isAdmin,
                  ),
                  const SizedBox(height: 10),
                  AdminProfileWidgets.buildInputField(
                    label: 'Email',
                    controller: _emailCtrl,
                  ),
                  const SizedBox(height: 10),
                  AdminProfileWidgets.buildInputField(
                    label: 'Role',
                    controller: _roleCtrl,
                    readOnly: true,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Role tidak dapat diubah melalui halaman ini.',
                    style: TextStyle(fontSize: 10, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 20),

                  const Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppColors.textDark,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Ganti Password',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Kosongkan bagian password jika tidak ingin mengganti password Anda.',
                    style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 12),

                  AdminProfileWidgets.buildInputField(
                    label: 'Password Lama',
                    hint: 'Masukkan password lama',
                    controller: _passLamaCtrl,
                    isPassword: true,
                    obscureText: _obscurePassLama,
                    onTogglePassword: () =>
                        setState(() => _obscurePassLama = !_obscurePassLama),
                  ),
                  const SizedBox(height: 10),
                  AdminProfileWidgets.buildInputField(
                    label: 'Password Baru',
                    hint: 'Masukkan password baru',
                    controller: _passBaruCtrl,
                    isPassword: true,
                    obscureText: _obscurePassBaru,
                    onTogglePassword: () =>
                        setState(() => _obscurePassBaru = !_obscurePassBaru),
                  ),
                  const SizedBox(height: 10),
                  AdminProfileWidgets.buildInputField(
                    label: 'Konfirmasi Password Baru',
                    hint: 'Ulangi password baru',
                    controller: _passKonfirmasiCtrl,
                    isPassword: true,
                    obscureText: _obscurePassKonfirmasi,
                    onTogglePassword: () => setState(
                      () => _obscurePassKonfirmasi = !_obscurePassKonfirmasi,
                    ),
                  ),
                  const SizedBox(height: 22),

                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: () => _onBottomNavTapped(0),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: AppColors.cardBorder),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            backgroundColor: Colors.white,
                          ),
                          child: const Text(
                            'Batal',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _menyimpan ? null : _simpan,
                          icon: const Icon(
                            Icons.save,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: Text(
                            _menyimpan ? 'Menyimpan...' : 'Simpan Perubahan',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.adminCyan,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: TextButton.icon(
                      onPressed: _konfirmasiLogout,
                      icon: const Icon(
                        Icons.logout,
                        size: 18,
                        color: AppColors.dangerRed,
                      ),
                      label: const Text(
                        'Keluar dari akun',
                        style: TextStyle(
                          color: AppColors.dangerRed,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
