import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../presensi/user_presensi_page.dart';
import '../logbook/user_logbook_page.dart';
import '../cuti_izin/user_cuti_izin_page.dart';
import '../aduan/user_aduan_page.dart';
import '../arsip_nilai/user_arsip_nilai_page.dart';
import '../info_perusahaan/user_info_perusahaan_page.dart';
import '../profil/user_profil_page.dart';
import 'user_dashboard_page.dart';

/// ============================================================================
/// FILE: user_dashboard_widgets.dart
/// FOLDER: lib/views/user/dashboard/
/// DESKRIPSI:
/// Berisi kumpulan komponen widget UI untuk halaman Dashboard Peserta Magang
/// (Dark theme sesuai Gambar 1 & Gambar 2).
/// ============================================================================

class UserDashboardWidgets {
  // ===========================================================================
  // 1. TOPBAR DENGAN LOGO PLN & PROFIL RIAN PRATAMA (GAMBAR 1 & 2)
  // ===========================================================================
  static Widget buildHeader({
    required BuildContext context,
    required GlobalKey<ScaffoldState> scaffoldKey,
    String nama = 'Rian Pratama',
    String role = 'Peserta Magang',
    int notifCount = 1,
    required VoidCallback onNotifTap,
    VoidCallback? onProfilTap,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.userCardBg,
        border: Border(
          bottom: BorderSide(color: AppColors.userCardBorder, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Logo PLN pill, Title info, Notifikasi, Avatar & Hamburger
            Row(
              children: [
                // Logo PLN dengan kontainer putih melengkung (Sesuai Gambar 1 & 2)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset(
                    'assets/logo-pln.png',
                    height: 22,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 10),

                // Judul Portal & Subjudul
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Portal Peserta Magang',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'PT PLN IP UBP Jateng 2 Adipala',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.userTextMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Tombol Lonceng Notifikasi dengan Badge Merah (Gambar 1 & 2)
                InkWell(
                  onTap: onNotifTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.userCardSubtle,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.userCardBorder),
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.userTextWhite,
                          size: 18,
                        ),
                      ),
                      if (notifCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.all(3.5),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$notifCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Profil Avatar Hijau Lime "R" (Gambar 1 & 2)
                InkWell(
                  onTap: onProfilTap,
                  borderRadius: BorderRadius.circular(14),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.userLimeAccent,
                    child: Text(
                      nama.isNotEmpty ? nama[0].toUpperCase() : 'R',
                      style: const TextStyle(
                        color: Color(0xFF181B20),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Tombol Hamburger Menu Sidebar
                IconButton(
                  icon: const Icon(Icons.menu_rounded, color: AppColors.userTextWhite, size: 22),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Menu Utama',
                  onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. SIDEBAR DRAWER KHUSUS USER PESERTA MAGANG (SESUAI GAMBAR 1 & 2)
  // ===========================================================================
  static Widget buildDrawer({
    required BuildContext context,
    required String activeRoute,
    required VoidCallback onLogout,
  }) {
    return Drawer(
      backgroundColor: AppColors.userCardBg,
      child: SafeArea(
        child: Column(
          children: [
            // Header Drawer: Logo PLN & Info Akun Rian Pratama
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.userCardBorder)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.userLimeAccent,
                    child: const Text(
                      'R',
                      style: TextStyle(
                        color: Color(0xFF181B20),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rian Pratama',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextWhite,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Peserta Magang • 2311102001',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.userLimeAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.userTextMuted, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Daftar Menu Sidebar (Scrollable)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  // SECTION: MENU UTAMA
                  _buildSectionHeader('MENU UTAMA'),
                  _buildDrawerItem(
                    icon: Icons.dashboard_outlined,
                    label: 'Dashboard',
                    isActive: activeRoute == 'dashboard',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'dashboard') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const UserDashboardPage()),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_on_outlined,
                    label: 'Presensi & Koreksi',
                    isActive: activeRoute == 'presensi',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'presensi') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserPresensiPage()),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.menu_book_outlined,
                    label: 'Logbook Harian',
                    isActive: activeRoute == 'logbook',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'logbook') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserLogbookPage()),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.calendar_today_outlined,
                    label: 'Cuti & Izin',
                    isActive: activeRoute == 'cuti_izin',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'cuti_izin') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserCutiIzinPage()),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
                  // SECTION: AKTIVITAS & EVALUASI
                  _buildSectionHeader('AKTIVITAS & EVALUASI'),
                  _buildDrawerItem(
                    icon: Icons.help_outline_rounded,
                    label: 'Aduan Masalah',
                    isActive: activeRoute == 'aduan',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'aduan') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserAduanPage()),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.star_outline_rounded,
                    label: 'Arsip Nilai',
                    isActive: activeRoute == 'arsip_nilai',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'arsip_nilai') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserArsipNilaiPage()),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
                  // SECTION: INFORMASI & PENGATURAN
                  _buildSectionHeader('INFORMASI & PENGATURAN'),
                  _buildDrawerItem(
                    icon: Icons.business_outlined,
                    label: 'Info Perusahaan',
                    isActive: activeRoute == 'info_perusahaan',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'info_perusahaan') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserInfoPerusahaanPage()),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.person_outline_rounded,
                    label: 'Profil Saya',
                    isActive: activeRoute == 'profil',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'profil') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const UserProfilPage()),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
                  // SECTION: SISTEM
                  _buildSectionHeader('SISTEM'),
                  _buildDrawerItem(
                    icon: Icons.logout_rounded,
                    label: 'Keluar',
                    isActive: false,
                    isDestructive: true,
                    onTap: onLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Color(0xFF6B7280),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  static Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? AppColors.userCardSubtle : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isActive
            ? Border.all(color: AppColors.userLimeAccent.withValues(alpha: 0.3))
            : null,
      ),
      child: ListTile(
        onTap: onTap,
        dense: true,
        horizontalTitleGap: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: Icon(
          icon,
          size: 19,
          color: isDestructive
              ? const Color(0xFFEF4444)
              : (isActive ? AppColors.userLimeAccent : AppColors.userTextMuted),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isDestructive
                ? const Color(0xFFEF4444)
                : (isActive ? AppColors.userTextWhite : const Color(0xFFD1D5DB)),
          ),
        ),
        trailing: isActive
            ? Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.userLimeAccent,
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }

  // ===========================================================================
  // 3. GREETING BANNER DENGAN CHIP TANGGAL, JAM & TOMBOL PRESENSI (GAMBAR 1)
  // ===========================================================================
  static Widget buildGreetingBanner({
    required String nama,
    required String nim,
    required String kampus,
    required String prodi,
    required VoidCallback onPresensiTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selamat Datang, $nama!',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'NIM $nim • $kampus • $prodi',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.userLimeAccent,
            ),
          ),
          const SizedBox(height: 14),

          // Baris Chips Info & Tombol Aksi Presensi (Gambar 1)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Chip 1: Tanggal Hari Ini
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.userCardSubtle,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.userCardBorder),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.userTextMuted),
                    SizedBox(width: 6),
                    Text(
                      'Kamis, 05 November 2026',
                      style: TextStyle(fontSize: 11.5, color: AppColors.userTextWhite),
                    ),
                  ],
                ),
              ),

              // Chip 2: Jam Kerja
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.userCardSubtle,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.userCardBorder),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time_rounded, size: 13, color: AppColors.userTextMuted),
                    SizedBox(width: 6),
                    Text(
                      '08:00 - 16:00 WIB',
                      style: TextStyle(fontSize: 11.5, color: AppColors.userTextWhite),
                    ),
                  ],
                ),
              ),

              // Tombol Presensi Hijau Lime (Sesuai Gambar 1)
              ElevatedButton.icon(
                onPressed: onPresensiTap,
                icon: const Icon(Icons.location_on_rounded, size: 14),
                label: const Text(
                  'Presensi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userLimeAccent,
                  foregroundColor: const Color(0xFF181B20),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. STATUS KEGIATAN HARI INI (CHECK-IN, CHECK-OUT, LOGBOOK, PEMBIMBING)
  // ===========================================================================
  static Widget buildStatusKegiatanCard({
    required VoidCallback onCheckInTap,
    required VoidCallback onLogbookTap,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Kegiatan Hari Ini',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '05 Nov 2026',
                      style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Badge Status Belum Presensi
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.userCardSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.userCardBorder),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.hourglass_empty_rounded, size: 11, color: Color(0xFFFBBF24)),
                    SizedBox(width: 4),
                    Text(
                      'Belum Presensi',
                      style: TextStyle(fontSize: 11, color: Color(0xFFFBBF24), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Grid 2x2: Check-In, Check-Out, Logbook, Pembimbing
          Row(
            children: [
              // 1. Check-In Masuk
              Expanded(
                child: InkWell(
                  onTap: onCheckInTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF232A20), // Dark green-subtle
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.userLimeAccent.withValues(alpha: 0.3)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CHECK-IN MASUK',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent, letterSpacing: 0.3),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Belum Check-in',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Toleransi: 08:15 WIB',
                          style: TextStyle(fontSize: 10, color: AppColors.userTextMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // 2. Check-Out Pulang
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.userCardSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.userCardBorder),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHECK-OUT PULANG',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Belum Pulang',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Mulai pukul 16:00 WIB',
                        style: TextStyle(fontSize: 10, color: AppColors.userTextMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              // 3. Logbook Hari Ini
              Expanded(
                child: InkWell(
                  onTap: onLogbookTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LOGBOOK HARI INI',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0x33EF4444),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Belum Diisi',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Wajib diisi sblm 17:00',
                          style: TextStyle(fontSize: 10, color: AppColors.userTextMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // 4. Pembimbing Lapangan
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.userCardSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.userCardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PEMBIMBING LAPANGAN',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Kang Cihuy',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.business_rounded, size: 10, color: AppColors.userLimeAccent),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Sistem Informasi',
                              style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 5. REKAP KEHADIRAN (BAR CHART STATISTIK - GAMBAR 1 & 2)
  // ===========================================================================
  static Widget buildRekapKehadiranCard({required VoidCallback onTapDetail}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rekap Kehadiran',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                  ),
                  SizedBox(height: 2),
                  Text('total hari', style: TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.open_in_new_rounded, size: 16, color: AppColors.userTextMuted),
                onPressed: onTapDetail,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Total angka besar
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                  ),
                  Text(
                    'hadir',
                    style: TextStyle(fontSize: 11, color: AppColors.userTextMuted),
                  ),
                ],
              ),
              const SizedBox(width: 24),

              // Bar Chart: Hadir (Lime), Telat (Yellow), Izin (Blue)
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildBarItem(label: 'Hadir', count: 1, color: AppColors.userLimeAccent, height: 50),
                    _buildBarItem(label: 'Telat', count: 0, color: const Color(0xFFFBBF24), height: 16),
                    _buildBarItem(label: 'Izin', count: 0, color: const Color(0xFF60A5FA), height: 16),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildBarItem({
    required String label,
    required int count,
    required Color color,
    required double height,
  }) {
    return Column(
      children: [
        Container(
          width: 26,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$count',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.userTextMuted),
        ),
      ],
    );
  }

  // ===========================================================================
  // 6. PENGUMUMAN DARI PERUSAHAAN (GAMBAR 1)
  // ===========================================================================
  static Widget buildPengumumanCard({required VoidCallback onTapDetail}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengumuman',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                  ),
                  SizedBox(height: 2),
                  Text('dari perusahaan', style: TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.open_in_new_rounded, size: 16, color: AppColors.userTextMuted),
                onPressed: onTapDetail,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.userCardBorder),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pengumuman Pengisian Logbook Harian Terintegrasi',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Seluruh mahasiswa magang diwajibkan mengisi logbook kegiatan harian sebelum pukul 17:00 WIB...',
                  style: TextStyle(fontSize: 11, color: AppColors.userTextMuted, height: 1.35),
                ),
                SizedBox(height: 8),
                Text(
                  '1 hari yang lalu',
                  style: TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 7. SUMMARY METRIC CARDS (LOGBOOK, ADUAN, RATA-RATA NILAI, IZIN/CUTI)
  // ===========================================================================
  static Widget buildMetricCardsGrid({
    required VoidCallback onLogbookTap,
    required VoidCallback onAduanTap,
    required VoidCallback onNilaiTap,
    required VoidCallback onCutiTap,
  }) {
    return Column(
      children: [
        Row(
          children: [
            // Logbook Disetujui 100%
            Expanded(
              child: _buildMetricCard(
                title: 'Logbook',
                subtitle: 'disetujui',
                badgeText: '✓ 100%',
                badgeColor: const Color(0xFF0F9D58),
                statText: '1',
                statTotal: '/ 1',
                hasProgressBar: true,
                onTap: onLogbookTap,
              ),
            ),
            const SizedBox(width: 10),

            // Aduan Aktif Sedang Diproses
            Expanded(
              child: _buildMetricCard(
                title: 'Aduan Aktif',
                subtitle: 'sedang diproses',
                badgeText: '✓ Tidak ada',
                badgeColor: const Color(0xFF0F9D58),
                statText: '0',
                onTap: onAduanTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            // Rata-rata Nilai (Evaluasi) - Gambar 2
            Expanded(
              child: _buildMetricCard(
                title: 'Rata-rata Nilai',
                subtitle: 'evaluasi',
                statText: '88.5',
                statTotal: '/ 100',
                badgeText: 'Predikat A',
                badgeColor: AppColors.userLimeAccent,
                onTap: onNilaiTap,
              ),
            ),
            const SizedBox(width: 10),

            // Izin / Sakit / Cuti
            Expanded(
              child: _buildMetricCard(
                title: 'Izin / Sakit / Cuti',
                subtitle: 'total pengajuan',
                statText: '0',
                onTap: onCutiTap,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _buildMetricCard({
    required String title,
    required String subtitle,
    required String statText,
    String? statTotal,
    String? badgeText,
    Color? badgeColor,
    bool hasProgressBar = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.userCardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.userCardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 10.5, color: AppColors.userTextMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.open_in_new_rounded, size: 14, color: AppColors.userTextMuted),
              ],
            ),
            const SizedBox(height: 10),

            if (badgeText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? AppColors.userLimeAccent).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor ?? AppColors.userLimeAccent,
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],

            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: statText,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                  ),
                  if (statTotal != null)
                    TextSpan(
                      text: ' $statTotal',
                      style: const TextStyle(fontSize: 12, color: AppColors.userTextMuted),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            if (hasProgressBar) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: const LinearProgressIndicator(
                  value: 1.0,
                  backgroundColor: AppColors.userCardSubtle,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.userLimeAccent),
                  minHeight: 4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 8. AKSI CEPAT / PINTASAN MENU (GAMBAR 1 & 2)
  // ===========================================================================
  static Widget buildAksiCepatCard({
    required VoidCallback onPresensi,
    required VoidCallback onLogbook,
    required VoidCallback onCuti,
    required VoidCallback onAduan,
    required VoidCallback onNilai,
    required VoidCallback onPanduan,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aksi Cepat',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 2),
          const Text('pintasan menu', style: TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
          const SizedBox(height: 12),

          _buildQuickActionItem(
            icon: Icons.qr_code_scanner_rounded,
            iconBg: const Color(0xFF2E3820),
            iconColor: AppColors.userLimeAccent,
            title: 'Presensi Kehadiran',
            desc: 'Check-in & check-out GPS',
            onTap: onPresensi,
          ),
          _buildQuickActionItem(
            icon: Icons.edit_note_rounded,
            iconBg: const Color(0xFF2E3820),
            iconColor: AppColors.userLimeAccent,
            title: 'Logbook Harian',
            desc: 'Catat aktivitas & bukti',
            onTap: onLogbook,
          ),
          _buildQuickActionItem(
            icon: Icons.calendar_month_outlined,
            iconBg: const Color(0xFF202A38),
            iconColor: const Color(0xFF60A5FA),
            title: 'Cuti / Izin',
            desc: 'Sakit, kampus, atau cuti',
            onTap: onCuti,
          ),
          _buildQuickActionItem(
            icon: Icons.chat_bubble_outline_rounded,
            iconBg: const Color(0xFF382020),
            iconColor: const Color(0xFFF87171),
            title: 'Aduan Masalah',
            desc: 'Laporkan kendala lapangan',
            onTap: onAduan,
          ),
          _buildQuickActionItem(
            icon: Icons.star_outline_rounded,
            iconBg: const Color(0xFF322038),
            iconColor: const Color(0xFFC084FC),
            title: 'Arsip Nilai',
            desc: 'Nilai & umpan balik',
            onTap: onNilai,
          ),
          _buildQuickActionItem(
            icon: Icons.menu_book_rounded,
            iconBg: const Color(0xFF383420),
            iconColor: const Color(0xFFFBBF24),
            title: 'Info & Panduan PLTU',
            desc: 'Pedoman K3 & tata tertib',
            onTap: onPanduan,
          ),
        ],
      ),
    );
  }

  static Widget _buildQuickActionItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String desc,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                  ),
                  Text(
                    desc,
                    style: const TextStyle(fontSize: 10.5, color: AppColors.userTextMuted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.userTextMuted),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 9. AKTIVITAS & NOTIFIKASI TERBARU (GAMBAR 1 & 2)
  // ===========================================================================
  static Widget buildAktivitasNotifikasiCard({required VoidCallback onTapDetail}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aktivitas & Notifikasi',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                  ),
                  SizedBox(height: 2),
                  Text('terbaru', style: TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.open_in_new_rounded, size: 16, color: AppColors.userTextMuted),
                onPressed: onTapDetail,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Item 1: Presensi Masuk Berhasil
          _buildNotifItem(
            icon: Icons.info_outline_rounded,
            iconColor: AppColors.userLimeAccent,
            title: 'Presensi Masuk Berhasil',
            desc: 'Check-in hari ini berhasil tercatat pada pukul 07:45 WIB. Selamat bertugas.',
            time: '1 hari yang lalu',
          ),
          const Divider(height: 16, color: AppColors.userCardBorder),

          // Item 2: Logbook Harian Disetujui
          _buildNotifItem(
            icon: Icons.check_circle_outline_rounded,
            iconColor: const Color(0xFF60A5FA),
            title: 'Logbook Harian Disetujui',
            desc: 'Logbook tanggal 02 Nov 2026 telah disetujui oleh pembimbing Kang Cihuy.',
            time: '1 hari yang lalu',
          ),
        ],
      ),
    );
  }

  static Widget _buildNotifItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
    required String time,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: iconColor.withValues(alpha: 0.18),
          child: Icon(icon, color: iconColor, size: 14),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted, height: 1.3),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: const TextStyle(fontSize: 9.5, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 10. FLOATING CHATBOT BUTTON "TANYA KAMI" (GAMBAR 1 & 2)
  // ===========================================================================
  static Widget buildFloatingChatbot({required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF00A2B9).withValues(alpha: 0.6), width: 1.2),
        boxShadow: const [
          BoxShadow(color: Color(0x3300A2B9), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.smart_toy_rounded, color: Color(0xFF38BDF8), size: 18),
                SizedBox(width: 8),
                Text(
                  'Tanya Kami',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
