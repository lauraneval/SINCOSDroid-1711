import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import 'pembimbing_profil_widgets.dart';

/// ============================================================================
/// FILE: pembimbing_profil_page.dart
/// DESKRIPSI:
/// Halaman "Profil & Pengaturan Akun" untuk Pembimbing Lapangan (Gambar 4).
///
/// PANDUAN UNTUK FRONT-END PEMULA:
/// 1. Menggunakan TextEditingController untuk membaca dan mengubah teks input.
/// 2. Halaman ini terintegrasi langsung dengan menu sidebar drawer pembimbing.
/// ============================================================================

class PembimbingProfilPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;
  final String username;
  final String telepon;
  final String divisi;

  const PembimbingProfilPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing',
    this.username = 'cihuy',
    this.telepon = '081234567891',
    this.divisi = 'Sistem Informasi',
  });

  @override
  State<PembimbingProfilPage> createState() => _PembimbingProfilPageState();
}

class _PembimbingProfilPageState extends State<PembimbingProfilPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late TextEditingController _namaCtrl;
  late TextEditingController _usernameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _teleponCtrl;
  late TextEditingController _passwordLamaCtrl;
  late TextEditingController _passwordBaruCtrl;
  late TextEditingController _konfirmasiPasswordCtrl;

  late String _namaTampil;
  late String _emailTampil;

  @override
  void initState() {
    super.initState();
    _namaTampil = widget.nama;
    _emailTampil = widget.email;

    _namaCtrl = TextEditingController(text: widget.nama);
    _usernameCtrl = TextEditingController(text: widget.username);
    _emailCtrl = TextEditingController(text: widget.email);
    _teleponCtrl = TextEditingController(text: widget.telepon);
    _passwordLamaCtrl = TextEditingController();
    _passwordBaruCtrl = TextEditingController();
    _konfirmasiPasswordCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _teleponCtrl.dispose();
    _passwordLamaCtrl.dispose();
    _passwordBaruCtrl.dispose();
    _konfirmasiPasswordCtrl.dispose();
    super.dispose();
  }

  void _simpanPerubahan() {
    if (_namaCtrl.text.trim().isEmpty) {
      _tampilkanSnackBar('Nama lengkap tidak boleh kosong.');
      return;
    }
    if (_emailCtrl.text.trim().isEmpty) {
      _tampilkanSnackBar('Email tidak boleh kosong.');
      return;
    }

    // Validasi ubah password jika diisi
    if (_passwordBaruCtrl.text.isNotEmpty) {
      if (_passwordLamaCtrl.text.isEmpty) {
        _tampilkanSnackBar('Harap masukkan password saat ini untuk verifikasi.');
        return;
      }
      if (_passwordBaruCtrl.text.length < 6) {
        _tampilkanSnackBar('Password baru minimal 6 karakter.');
        return;
      }
      if (_passwordBaruCtrl.text != _konfirmasiPasswordCtrl.text) {
        _tampilkanSnackBar('Konfirmasi password baru tidak cocok.');
        return;
      }
    }

    setState(() {
      _namaTampil = _namaCtrl.text.trim();
      _emailTampil = _emailCtrl.text.trim();
      _passwordLamaCtrl.clear();
      _passwordBaruCtrl.clear();
      _konfirmasiPasswordCtrl.clear();
    });

    _tampilkanSnackBar('Data akun & sandi berhasil diperbarui!');
  }

  void _tampilkanSnackBar(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Konfirmasi Keluar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun Pembimbing Lapangan?',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'profil_saya',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // Header Top Bar
          PembimbingProfilWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: _namaTampil,
            role: widget.role,
          ),

          // Konten Scrollable (Identitas Profil & Form Pengaturan Akun)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                children: [
                  // 1. Kartu Identitas Akun (Sesuai Kartu Kiri Gambar 4)
                  PembimbingProfilWidgets.buildIdentitasCard(
                    nama: _namaTampil,
                    email: _emailTampil,
                    role: widget.role,
                    divisi: widget.divisi,
                    totalBimbingan: 1,
                    isAkunAktif: true,
                  ),
                  const SizedBox(height: 16),

                  // 2. Kartu Form Perbarui Data Akun & Sandi (Sesuai Kartu Kanan Gambar 4)
                  PembimbingProfilWidgets.buildFormCard(
                    namaCtrl: _namaCtrl,
                    usernameCtrl: _usernameCtrl,
                    emailCtrl: _emailCtrl,
                    teleponCtrl: _teleponCtrl,
                    passwordLamaCtrl: _passwordLamaCtrl,
                    passwordBaruCtrl: _passwordBaruCtrl,
                    konfirmasiPasswordCtrl: _konfirmasiPasswordCtrl,
                    onSimpan: _simpanPerubahan,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
