import 'package:flutter/material.dart';
import '../mahasiswa_bimbingan/mahasiswa_bimbingan_page.dart';
import '../aduan/pembimbing_aduan_page.dart';
import '../cuti_izin/pembimbing_cuti_izin_page.dart';
import 'pembimbing_dashboard_page.dart';
import '../logbook/pembimbing_logbook_page.dart';
import '../presensi/pembimbing_presensi_page.dart';
import '../penilaian/pembimbing_penilaian_page.dart';
import '../profil/pembimbing_profil_page.dart';
/// Class ini berisi kumpulan widget UI untuk halaman Dashboard Pembimbing.
/// Dibuat terpisah agar kodenya modular, rapi, dan sangat mudah dipelajari oleh pemula.
class PembimbingDashboardWidgets {
  // =========================================================================
  // 1. TOP BAR / APP BAR DENGAN LOGO PLN & PROFIL KANG CIHUY (SESUAI GAMBAR 1)
  // =========================================================================
  static Widget buildHeader({
    required BuildContext context,
    required GlobalKey<ScaffoldState> scaffoldKey,
    required VoidCallback onLogout,
    String nama = 'Kang Cihuy',
    String role = 'Pembimbing Lapangan',
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Logo PLN di kiri, Profil Pembimbing & Hamburger di kanan
            Row(
              children: [
                // Logo Resmi PLN Indonesia Power
                Image.asset(
                  'assets/logo-pln.png',
                  height: 26,
                  fit: BoxFit.contain,
                ),
                const Spacer(),

                // Profil Badge (Avatar 'K' + Nama 'Kang Cihuy')
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: const Color(0xFF00A2B9),
                          child: Text(
                            nama.isNotEmpty ? nama[0].toUpperCase() : 'K',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            nama,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                // Tombol Hamburger Menu (Membuka Sidebar Drawer Pembimbing)
                IconButton(
                  icon: const Icon(Icons.menu, color: Color(0xFF1E293B), size: 22),
                  tooltip: 'Menu Pembimbing',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Judul & Subtitle Dashboard Pembimbing Lapangan (Gambar 1)
            const Text(
              'Dashboard Pembimbing Lapangan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Selamat datang kembali! Pantau aktivitas dan progres bimbingan mahasiswa PKL.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // 2. SIDEBAR DRAWER MENU PEMBIMBING (PERSIS SEPERTI SIDEBAR GAMBAR 1 & 2)
  // =========================================================================
  static Widget buildDrawer({
    required BuildContext context,
    required String activeRoute,
    required VoidCallback onLogout,
  }) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Header Drawer: Logo PLN & Info Akun Pembimbing
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/logo-pln.png',
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Daftar Menu Sidebar (Bisa di-scroll)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  // Label Bagian: MENU UTAMA
                  _buildSectionHeader('Menu Utama'),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.dashboard_outlined,
                    label: 'Dashboard',
                    isActive: activeRoute == 'dashboard',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'dashboard') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PembimbingDashboardPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.people_outline_rounded,
                    label: 'Mahasiswa Bimbingan',
                    isActive: activeRoute == 'mahasiswa_bimbingan',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'mahasiswa_bimbingan') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MahasiswaBimbinganPage(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
                  // Label Bagian: MONITORING & VALIDASI
                  _buildSectionHeader('Monitoring & Validasi'),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.location_on_outlined,
                    label: 'Presensi & Koreksi',
                    isActive: activeRoute == 'presensi_koreksi',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'presensi_koreksi') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PembimbingPresensiPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.menu_book_outlined,
                    label: 'Logbook PKL',
                    isActive: activeRoute == 'logbook_pkl',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'logbook_pkl') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PembimbingLogbookPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.calendar_today_outlined,
                    label: 'Cuti & Izin',
                    isActive: activeRoute == 'cuti_izin',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'cuti_izin') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PembimbingCutiIzinPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.error_outline_rounded,
                    label: 'Aduan Masalah',
                    isActive: activeRoute == 'aduan_masalah',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'aduan_masalah') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PembimbingAduanPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.star_outline_rounded,
                    label: 'Penilaian Magang',
                    isActive: activeRoute == 'penilaian_magang',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'penilaian_magang') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PembimbingPenilaianPage(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
                  // Label Bagian: AKUN & PROFIL
                  _buildSectionHeader('Akun & Profil'),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.person_outline_rounded,
                    label: 'Profil Saya',
                    isActive: activeRoute == 'profil_saya',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'profil_saya') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PembimbingProfilPage(),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

            // Tombol Logout di Bawah Sidebar (Gambar 1 & 2)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: onLogout,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      child: Row(
                        children: const [
                          Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                          SizedBox(width: 12),
                          Text(
                            'Keluar',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '© 2026 PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala.',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFF94A3B8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Label Header Seksi pada Sidebar
  static Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 10, bottom: 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF94A3B8),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  // Item Navigasi pada Sidebar Drawer
  static Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFE0F7FA) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          size: 20,
          color: isActive ? const Color(0xFF00A2B9) : const Color(0xFF64748B),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? const Color(0xFF00A2B9) : const Color(0xFF334155),
          ),
        ),
        trailing: isActive
            ? Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFF00A2B9),
                  shape: BoxShape.circle,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }

  // =========================================================================
  // 3. EMPAT KARTU STATISTIK RINGKASAN (SESUAI GAMBAR 1)
  // =========================================================================
  static Widget buildStatCards({
    int mahasiswaCount = 1,
    int logbookPending = 0,
    int koreksiAbsensi = 0,
    int pengajuanCuti = 0,
  }) {
    return Column(
      children: [
        Row(
          children: [
            // Kartu 1: Mahasiswa Bimbingan
            Expanded(
              child: _buildSingleStatCard(
                title: 'Mahasiswa Bimbingan',
                value: mahasiswaCount.toString().padLeft(2, '0'),
                icon: Icons.groups_rounded,
                bgColor: const Color(0xFFE0F7F6),
                iconColor: const Color(0xFF009BB9),
              ),
            ),
            const SizedBox(width: 12),
            // Kartu 2: Logbook Pending
            Expanded(
              child: _buildSingleStatCard(
                title: 'Logbook Pending',
                value: logbookPending.toString().padLeft(2, '0'),
                icon: Icons.hourglass_bottom_rounded,
                bgColor: const Color(0xFFFEF3C7),
                iconColor: const Color(0xFFD97706),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Kartu 3: Koreksi Absensi
            Expanded(
              child: _buildSingleStatCard(
                title: 'Koreksi Absensi',
                value: koreksiAbsensi.toString().padLeft(2, '0'),
                icon: Icons.badge_outlined,
                bgColor: const Color(0xFFE0E7FF),
                iconColor: const Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 12),
            // Kartu 4: Pengajuan Cuti
            Expanded(
              child: _buildSingleStatCard(
                title: 'Pengajuan Cuti',
                value: pengajuanCuti.toString().padLeft(2, '0'),
                icon: Icons.event_available_rounded,
                bgColor: const Color(0xFFDCFCE7),
                iconColor: const Color(0xFF10B981),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Helper Pembuat Satuan Kartu Statistik
  static Widget _buildSingleStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 4. KARTU SEKSI MAHASISWA BIMBINGAN AKTIF (SESUAI GAMBAR 1)
  // =========================================================================
  static Widget buildMahasiswaBimbinganAktifCard({
    required BuildContext context,
    required VoidCallback onLihatSemua,
    required List<Map<String, dynamic>> mahasiswaList,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kartu: Icon Mahasiswa, Judul, Subtitle, dan Tombol "Lihat Semua ->"
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F7F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.school_outlined,
                    color: Color(0xFF00A2B9),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mahasiswa Bimbingan Aktif',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Daftar peserta magang yang berada di bawah bimbingan lapangan Anda.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // Tombol "Lihat Semua ->" (Gambar 1)
                ElevatedButton(
                  onPressed: onLihatSemua,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A2B9),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('Lihat Semua'),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Konten: Tampilkan Daftar Mahasiswa Aktif atau Empty State (Gambar 1)
          if (mahasiswaList.isEmpty)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: mahasiswaList.length,
              separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
              itemBuilder: (context, index) {
                final mhs = mahasiswaList[index];
                return Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0xFFE0F7F6),
                        child: Text(
                          (mhs['nama'] as String?)?.isNotEmpty == true
                              ? mhs['nama'][0].toUpperCase()
                              : 'M',
                          style: const TextStyle(
                            color: Color(0xFF00A2B9),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mhs['nama'] ?? '-',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'NIM: ${mhs['nim'] ?? '-'} • ${mhs['kampus'] ?? '-'}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2FE),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Divisi: ${mhs['divisi'] ?? '-'}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0369A1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                        onPressed: onLihatSemua,
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // Tampilan Kosong Ketika Belum Ada Mahasiswa (Sesuai Gambar 1)
  static Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Center(
        child: Column(
          children: const [
            Icon(
              Icons.person_off_outlined,
              size: 44,
              color: Color(0xFFCBD5E1),
            ),
            SizedBox(height: 10),
            Text(
              'Belum ada mahasiswa bimbingan yang terploting untuk Anda.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF94A3B8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // 5. DIALOG MODAL HELPER
  // =========================================================================
  static void showFiturDialog(BuildContext context, String title, String desc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFF00A2B9)),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 16)),
          ],
        ),
        content: Text(desc, style: const TextStyle(fontSize: 13, height: 1.4)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A2B9),
              foregroundColor: Colors.white,
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  static void showProfilDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Profil Pembimbing Lapangan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Nama: Kang Cihuy, S.T.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('Email: pembimbing@pltu.com', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            SizedBox(height: 4),
            Text('NIP: PLN-99201', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            SizedBox(height: 4),
            Text('Divisi: Sistem Informasi', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            SizedBox(height: 4),
            Text('Unit: PT PLN IP UBP Jateng 2 Adipala', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF00A2B9))),
          ),
        ],
      ),
    );
  }
}
