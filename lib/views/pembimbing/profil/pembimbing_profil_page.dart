import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import '../pembimbing_common.dart';
import 'pembimbing_profil_widgets.dart';

/// ============================================================================
/// FILE: pembimbing_profil_page.dart
/// DESKRIPSI:
/// Halaman "Profil & Pengaturan Akun" untuk Pembimbing Lapangan (Gambar 4).
/// Data dari API /pembimbing/profil. Username tidak dapat diubah (sama dengan web);
/// ganti password wajib memasukkan password saat ini.
/// ============================================================================

class PembimbingProfilPage extends StatefulWidget {
  const PembimbingProfilPage({super.key});

  @override
  State<PembimbingProfilPage> createState() => _PembimbingProfilPageState();
}

class _PembimbingProfilPageState extends State<PembimbingProfilPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _passwordLamaCtrl = TextEditingController();
  final _passwordBaruCtrl = TextEditingController();
  final _konfirmasiPasswordCtrl = TextEditingController();

  ProfilPembimbing? _profil;
  String? _error;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _muat();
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

  void _isi(ProfilPembimbing p) {
    _profil = p;
    _namaCtrl.text = p.nama;
    _usernameCtrl.text = p.username;
    _emailCtrl.text = p.email;
    _teleponCtrl.text = p.phone ?? '';
  }

  Future<void> _muat() async {
    try {
      final p = await PembimbingService.profil();
      if (mounted) {
        setState(() {
          _isi(p);
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _simpanPerubahan() async {
    if (_menyimpan) return;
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

    FocusScope.of(context).unfocus();
    setState(() => _menyimpan = true);
    try {
      final (p, pesan) = await PembimbingService.updateProfil(
        nama: _namaCtrl.text,
        email: _emailCtrl.text,
        phone: _teleponCtrl.text.trim(),
        passwordLama: _passwordLamaCtrl.text,
        passwordBaru: _passwordBaruCtrl.text,
      );
      await AuthService.refreshUser();
      if (!mounted) return;
      setState(() {
        _isi(p);
        _passwordLamaCtrl.clear();
        _passwordBaruCtrl.clear();
        _konfirmasiPasswordCtrl.clear();
      });
      _tampilkanSnackBar(pesan);
    } on ApiException catch (e) {
      if (mounted) _tampilkanSnackBar(e.message);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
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

  void _confirmLogout() => PembimbingUi.keluar(context);

  @override
  Widget build(BuildContext context) {
    final p = _profil;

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
            nama: p?.nama ?? PembimbingUi.namaAkun,
            role: p?.role ?? 'Pembimbing',
          ),

          // Konten Scrollable (Identitas Profil & Form Pengaturan Akun)
          Expanded(
            child: p == null
                ? (_error != null ? PembimbingUi.gagal(_error!, _muat) : PembimbingUi.memuat())
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    child: Column(
                      children: [
                        // 1. Kartu Identitas Akun (Sesuai Kartu Kiri Gambar 4)
                        PembimbingProfilWidgets.buildIdentitasCard(
                          nama: p.nama,
                          email: p.email,
                          role: p.role,
                          divisi: p.divisi ?? '-',
                          totalBimbingan: p.totalBimbingan,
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
                        if (_menyimpan)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: LinearProgressIndicator(color: PembimbingUi.utama),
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
