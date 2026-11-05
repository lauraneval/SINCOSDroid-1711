import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../mahasiswa_bimbingan/mahasiswa_bimbingan_page.dart';
import 'pembimbing_dashboard_widgets.dart';

/// Halaman Utama: Dashboard Pembimbing Lapangan
/// Halaman ini menampilkan ringkasan data bimbingan sesuai Gambar 1.
class PembimbingDashboardPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const PembimbingDashboardPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing Lapangan',
  });

  @override
  State<PembimbingDashboardPage> createState() => _PembimbingDashboardPageState();
}

class _PembimbingDashboardPageState extends State<PembimbingDashboardPage> {
  // Key untuk mengontrol pembukaan Sidebar Drawer dari tombol Hamburger
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Data Dummy Mahasiswa Bimbingan Aktif (Sesuai dengan Gambar 2: Rian Pratama)
  final List<Map<String, dynamic>> _mahasiswaAktif = [
    {
      'nama': 'Rian Pratama',
      'nim': '2311102001',
      'kampus': 'Telkom University',
      'prodi': 'S1 Informatika',
      'divisi': 'Sistem Informasi',
      'telepon': '081234567801',
      'email': 'rian.pratama@pltu.com',
      'wali': 'Wali (Bapak Joko Pratama (Orang Tua)): 081298765001',
      'periode': '01 Oct 2026 s/d 31 Jan 2027',
      'status': 'Sedang Magang',
    },
  ];

  // Fungsi Konfirmasi Logout (Kembali ke Halaman Login)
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

  // Fungsi Berpindah ke Halaman Daftar Mahasiswa Bimbingan (Gambar 2)
  void _bukaMahasiswaBimbingan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MahasiswaBimbinganPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,

      // Sidebar Drawer Menu Pembimbing
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'dashboard',
        onLogout: _confirmLogout,
      ),

      body: Column(
        children: [
          // 1. Top Bar / App Bar dengan Logo Resmi PLN & Info Pembimbing
          PembimbingDashboardWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onLogout: _confirmLogout,
            nama: widget.nama,
            role: widget.role,
          ),

          // 2. Konten Utama Dashboard yang Bisa Di-scroll
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 4 Kotak Ringkasan Statistik (Gambar 1: Mahasiswa, Logbook, Koreksi, Cuti)
                  PembimbingDashboardWidgets.buildStatCards(
                    mahasiswaCount: _mahasiswaAktif.length,
                    logbookPending: 0,
                    koreksiAbsensi: 0,
                    pengajuanCuti: 0,
                  ),
                  const SizedBox(height: 16),

                  // Kartu Daftar Mahasiswa Bimbingan Aktif (Gambar 1)
                  PembimbingDashboardWidgets.buildMahasiswaBimbinganAktifCard(
                    context: context,
                    onLihatSemua: _bukaMahasiswaBimbingan,
                    mahasiswaList: _mahasiswaAktif,
                  ),
                  const SizedBox(height: 24),

                  // Banner Bantuan / Tips Pembimbing Lapangan
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBBF7D0)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.lightbulb_outline, color: Color(0xFF16A34A), size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tips: Anda dapat memvalidasi logbook dan absensi harian mahasiswa secara langsung melalui menu Mahasiswa Bimbingan.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF15803D),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
