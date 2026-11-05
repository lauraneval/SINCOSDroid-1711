import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import 'pembimbing_widgets.dart';
import '../../admin/admin_dashboard_page.dart';
import '../../admin/admin_kelola_akun_page.dart';
import '../../admin/admin_kelola_akun_widgets.dart';
import '../../admin/edit_admin_page.dart';
import '../../admin/admin_profile_page.dart';
import '../../peserta_magang/peserta_magang_page.dart';

class PembimbingPage extends StatefulWidget {
  final bool isAdmin;

  const PembimbingPage({
    super.key,
    this.isAdmin = false,
  });

  @override
  State<PembimbingPage> createState() => _PembimbingPageState();
}

class _PembimbingPageState extends State<PembimbingPage> {
  // Controller Pencarian
  final TextEditingController _searchCtrl = TextEditingController();

  // Data Dummy Pembimbing & Mahasiswa Bimbingannya
  final List<Map<String, dynamic>> _daftarPembimbing = [
    {
      'nama': 'Budi Santoso, S.T.',
      'divisi': 'SDM & Umum',
      'email': 'budi.santoso@pltu.com',
      'username': 'budisantoso',
      'beban': '1 Mahasiswa (1 Aktif)',
      'status': 'Aktif',
      'mahasiswa': {
        'nama': 'Siti Nurhaliza',
        'prodi': 'S1 Sistem Informasi',
        'nim': '2311102002',
        'kampus': 'Telkom University',
        'periode': '01/10/2026 s/d 31/01/2027',
        'status': 'Sedang Magang',
      }
    },
    {
      'nama': 'Kang Cihuy',
      'divisi': 'Sistem Informasi',
      'email': 'pembimbing@pltu.com',
      'username': 'cihuy',
      'beban': '1 Mahasiswa (1 Aktif)',
      'status': 'Aktif',
      'mahasiswa': {
        'nama': 'Rian Pratama',
        'prodi': 'D3 Teknik Informatika',
        'nim': '2311102001',
        'kampus': 'Universitas Diponegoro',
        'periode': '01/09/2026 s/d 30/11/2026',
        'status': 'Sedang Magang',
      }
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
    );
  }

  // Fungsi Membuka Form Edit Data Admin / Pembimbing Lapangan
  Future<void> _bukaEditPembimbing(Map<String, dynamic> mentor, int index) async {
    final account = AdminAccount(
      no: index + 1,
      nama: mentor['nama'],
      email: mentor['email'] ?? 'budi.santoso@pltu.com',
      username: mentor['username'] ?? 'budisantoso',
      divisi: mentor['divisi'] ?? 'SDM & Umum',
      role: 'Pembimbing Lapangan',
      status: mentor['status'] ?? 'Aktif',
    );

    final updated = await Navigator.push<AdminAccount>(
      context,
      MaterialPageRoute(
        builder: (_) => EditAdminPage(account: account),
      ),
    );

    if (updated != null) {
      setState(() {
        mentor['nama'] = updated.nama;
        mentor['email'] = updated.email;
        mentor['username'] = updated.username;
        mentor['divisi'] = updated.divisi;
        mentor['status'] = updated.status;
      });
      _showToast('Data pembimbing ${updated.nama} berhasil diperbarui!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,

      // Bagian AppBar Atas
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
                    pageBuilder: (context, anim1, anim2) => const AdminDashboardPage(),
                    transitionDuration: Duration.zero,
                  ),
                );
              }
            } else {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, anim1, anim2) => const AdminKelolaAkunPage(),
                  transitionDuration: Duration.zero,
                ),
              );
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
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pembimbing Lapangan',
                    style: TextStyle(color: AppColors.textDark, fontSize: 15.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Pantau beban pembimbingan dan mahasiswa',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Isi Halaman Utama yang Bisa Di-scroll
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Panggil Search Bar dari File Widget
            PembimbingWidgets.buildSearchBar(controller: _searchCtrl),
            const SizedBox(height: 14),

            // 2. Panggil 3 Kartu Statistik Horisontal
            PembimbingWidgets.buildStatCards(),
            const SizedBox(height: 18),

            // Judul Bagian Daftar
            const Text(
              'Data Pembimbing & Mahasiswa',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 10),

            // 3 & 4. Panggil Card Pembimbing Bersarang (ExpansionTile)
            ..._daftarPembimbing.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return PembimbingWidgets.buildMentorExpansionCard(
                mentor: item,
                onEdit: () => _bukaEditPembimbing(item, index),
              );
            }),

            const SizedBox(height: 16),
          ],
        ),
      ),

      // Bottom Navigation Bar Mobile (index 2 = Pembimbing)
      bottomNavigationBar: widget.isAdmin
          ? null
          : AdminKelolaAkunWidgets.buildBottomNavigationBar(
              currentIndex: 1,
              onTap: (index) {
                if (index == 1) return;
                Widget target;
                if (index == 0) {
                  target = const AdminKelolaAkunPage();
                } else if (index == 2) {
                  target = const PesertaMagangPage();
                } else {
                  target = const AdminProfilePage();
                }
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, anim1, anim2) => target,
                    transitionDuration: Duration.zero,
                  ),
                );
              },
            ),
    );
  }
}
