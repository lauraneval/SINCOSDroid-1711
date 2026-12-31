import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/auth_service.dart';
import '../../../utils/formatters.dart';
import '../user_common.dart';
import '../presensi/user_presensi_page.dart';
import '../logbook/user_logbook_page.dart';
import '../cuti_izin/user_cuti_izin_page.dart';
import '../aduan/user_aduan_page.dart';
import '../arsip_nilai/user_arsip_nilai_page.dart';
import '../info_perusahaan/user_info_perusahaan_page.dart';
import '../profil/user_profil_page.dart';
import 'user_dashboard_page.dart';

/// Widgets for the participant dashboard.

class UserDashboardWidgets {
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
          children: [const AppHeaderBar()],
        ),
      ),
    );
  }

  static Widget buildDrawer({
    required BuildContext context,
    required String activeRoute,
    required VoidCallback onLogout,
  }) {
    final akun = AuthService.currentUser;

    return Drawer(
      backgroundColor: AppColors.userCardBg,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.userCardBorder),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.userLimeAccent,
                    child: Text(
                      akun?.inisial ?? '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          akun?.nama ?? '-',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextWhite,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Peserta Magang • ${akun?.mahasiswa?.nim ?? akun?.username ?? ''}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.userLimeAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.userTextMuted,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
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
                          MaterialPageRoute(
                            builder: (_) => const UserDashboardPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.location_on_outlined,
                    label: 'Presensi (Kehadiran)',
                    isActive: activeRoute == 'presensi',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'presensi') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const UserPresensiPage(),
                          ),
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
                          MaterialPageRoute(
                            builder: (_) => const UserLogbookPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.calendar_today_outlined,
                    label: 'Ketidakhadiran',
                    isActive: activeRoute == 'cuti_izin',
                    onTap: () {
                      Navigator.pop(context);
                      if (activeRoute != 'cuti_izin') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const UserCutiIzinPage(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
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
                          MaterialPageRoute(
                            builder: (_) => const UserAduanPage(),
                          ),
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
                          MaterialPageRoute(
                            builder: (_) => const UserArsipNilaiPage(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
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
                          MaterialPageRoute(
                            builder: (_) => const UserInfoPerusahaanPage(),
                          ),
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
                          MaterialPageRoute(
                            builder: (_) => const UserProfilPage(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 12),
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
                : (isActive
                      ? AppColors.userTextWhite
                      : const Color(0xFF334155)),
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

  static Widget buildGreetingBanner({
    required String nama,
    required String nim,
    required String kampus,
    required String prodi,
    String jamKerja = '08:00 - 16:00',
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

          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.userCardSubtle,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.userCardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: AppColors.userTextMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      Fmt.tanggalPanjang(Fmt.nowWib()),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.userCardSubtle,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.userCardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 13,
                      color: AppColors.userTextMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$jamKerja WIB',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                  ],
                ),
              ),

              ElevatedButton.icon(
                onPressed: onPresensiTap,
                icon: const Icon(Icons.location_on_rounded, size: 14),
                label: const Text(
                  'Presensi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userLimeAccent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildStatusKegiatanCard({
    required DashboardPeserta data,
    required VoidCallback onCheckInTap,
    required VoidCallback onLogbookTap,
  }) {
    final absen = data.absensiHariIni;
    final logbook = data.logbookHariIni;
    final penempatan = data.mahasiswa?.penempatan;

    final (badgeTeks, badgeWarna, badgeIcon) = data.cutiAktif != null
        ? (
            data.cutiAktif!.jenisLabel,
            const Color(0xFF2563EB),
            Icons.event_busy_rounded,
          )
        : absen?.checkOutAt != null
        ? (
            'Selesai Hari Ini',
            const Color(0xFF16A34A),
            Icons.check_circle_outline_rounded,
          )
        : absen?.checkInAt != null
        ? (
            absen!.terlambat ? 'Terlambat' : 'Sedang Bertugas',
            absen.terlambat
                ? const Color(0xFFD97706)
                : AppColors.userLimeAccent,
            Icons.work_outline_rounded,
          )
        : (
            'Belum Presensi',
            const Color(0xFFD97706),
            Icons.hourglass_empty_rounded,
          );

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status Kegiatan Hari Ini',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Fmt.tanggalPendek(Fmt.nowWib()),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.userTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.userCardSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.userCardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 11, color: badgeWarna),
                    const SizedBox(width: 4),
                    Text(
                      badgeTeks,
                      style: TextStyle(
                        fontSize: 11,
                        color: badgeWarna,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onCheckInTap,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.userLimeAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CHECK-IN MASUK',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userLimeAccent,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          absen?.checkInAt != null
                              ? '${Fmt.jam(absen!.checkInAt!)} WIB'
                              : 'Belum Check-in',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextWhite,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          absen?.checkInAt != null
                              ? (absen!.terlambat
                                    ? 'Terlambat ${absen.menitTerlambat} menit'
                                    : 'Tepat waktu')
                              : 'Toleransi: ${data.kantor.batasTerlambat} WIB',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.userTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: InkWell(
                  onTap: onCheckInTap,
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
                          'CHECK-OUT PULANG',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextMuted,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          absen?.checkOutAt != null
                              ? '${Fmt.jam(absen!.checkOutAt!)} WIB'
                              : 'Belum Pulang',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextWhite,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          absen?.checkOutAt != null
                              ? 'Total ${absen!.totalKerja}'
                              : 'Mulai pukul ${data.kantor.jamSelesai} WIB',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.userTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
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
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextMuted,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (logbook == null
                                        ? const Color(0xFFEF4444)
                                        : UserUi.warnaStatus(logbook.status))
                                    .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            logbook == null
                                ? 'Belum Diisi'
                                : logbook.statusLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: logbook == null
                                  ? const Color(0xFFEF4444)
                                  : UserUi.warnaStatus(logbook.status),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          logbook == null
                              ? 'Wajib diisi sblm 17:00'
                              : logbook.judul,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.userTextMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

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
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextMuted,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        penempatan?.namaPembimbing ?? 'Belum ditentukan',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.business_rounded,
                            size: 10,
                            color: AppColors.userLimeAccent,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              penempatan?.divisi ?? '-',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade400,
                              ),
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

  static Widget buildRekapKehadiranCard({
    required RingkasanPeserta ringkasan,
    required VoidCallback onTapDetail,
  }) {
    final hadirTepat = (ringkasan.totalHadir - ringkasan.totalTerlambat).clamp(
      0,
      ringkasan.totalHadir,
    );
    final tertinggi = [
      hadirTepat,
      ringkasan.totalTerlambat,
      ringkasan.totalIzin,
      1,
    ].reduce((a, b) => a > b ? a : b);
    double tinggi(int n) => 12 + 40 * (n / tertinggi);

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
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'total hari',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: AppColors.userTextMuted,
                ),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${ringkasan.totalHadir}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  const Text(
                    'hadir',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),

              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildBarItem(
                      label: 'Tepat',
                      count: hadirTepat,
                      color: AppColors.userLimeAccent,
                      height: tinggi(hadirTepat),
                    ),
                    _buildBarItem(
                      label: 'Telat',
                      count: ringkasan.totalTerlambat,
                      color: const Color(0xFFD97706),
                      height: tinggi(ringkasan.totalTerlambat),
                    ),
                    _buildBarItem(
                      label: 'Izin',
                      count: ringkasan.totalIzin,
                      color: const Color(0xFF2563EB),
                      height: tinggi(ringkasan.totalIzin),
                    ),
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
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.userTextWhite,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.userTextMuted),
        ),
      ],
    );
  }

  static Widget buildPengumumanCard({
    required List<Informasi> pengumuman,
    required VoidCallback onTapDetail,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengumuman',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'dari perusahaan',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: AppColors.userTextMuted,
                ),
                onPressed: onTapDetail,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (pengumuman.isEmpty)
            UserUi.kosong(
              'Belum ada pengumuman terbaru.',
              icon: Icons.campaign_outlined,
            ),
          for (final (i, info) in pengumuman.indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            InkWell(
              onTap: onTapDetail,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.userCardSubtle,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.userCardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.judul,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info.konten,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.userTextMuted,
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      info.terbitAt != null ? Fmt.relatif(info.terbitAt!) : '',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static Widget buildMetricCardsGrid({
    required RingkasanPeserta ringkasan,
    required VoidCallback onLogbookTap,
    required VoidCallback onAduanTap,
    required VoidCallback onNilaiTap,
    required VoidCallback onCutiTap,
  }) {
    final persenLogbook = ringkasan.totalLogbook == 0
        ? 0.0
        : ringkasan.logbookDisetujui / ringkasan.totalLogbook;
    final adaNilai = ringkasan.rataRataNilai > 0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Logbook',
                subtitle: 'disetujui',
                badgeText: ringkasan.logbookRevisi > 0
                    ? '! ${ringkasan.logbookRevisi} perlu revisi'
                    : '✓ ${(persenLogbook * 100).round()}%',
                badgeColor: ringkasan.logbookRevisi > 0
                    ? const Color(0xFFD97706)
                    : const Color(0xFF0F9D58),
                statText: '${ringkasan.logbookDisetujui}',
                statTotal: '/ ${ringkasan.totalLogbook}',
                progress: persenLogbook,
                onTap: onLogbookTap,
              ),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: _buildMetricCard(
                title: 'Aduan Aktif',
                subtitle: 'sedang diproses',
                badgeText: ringkasan.aduanAktif == 0
                    ? '✓ Tidak ada'
                    : '● Diproses',
                badgeColor: ringkasan.aduanAktif == 0
                    ? const Color(0xFF0F9D58)
                    : const Color(0xFF2563EB),
                statText: '${ringkasan.aduanAktif}',
                onTap: onAduanTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Nilai Akhir',
                subtitle: 'penilaian magang',
                statText: adaNilai ? Fmt.skor(ringkasan.rataRataNilai) : '-',
                statTotal: '/ 100',
                badgeText: adaNilai
                    ? 'Predikat ${Evaluasi.predikat(ringkasan.rataRataNilai)}'
                    : 'Belum dinilai',
                badgeColor: adaNilai
                    ? AppColors.userLimeAccent
                    : AppColors.userTextMuted,
                onTap: onNilaiTap,
              ),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: _buildMetricCard(
                title: 'Izin / Sakit / Cuti',
                subtitle: 'disetujui',
                statText: '${ringkasan.totalIzin}',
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
    double? progress,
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
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.userTextMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.open_in_new_rounded,
                  size: 14,
                  color: AppColors.userTextMuted,
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (badgeText != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? AppColors.userLimeAccent).withValues(
                    alpha: 0.15,
                  ),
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
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  if (statTotal != null)
                    TextSpan(
                      text: ' $statTotal',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.userTextMuted,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            if (progress != null) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.userCardSubtle,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.userLimeAccent,
                  ),
                  minHeight: 4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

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
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'pintasan menu',
            style: TextStyle(fontSize: 11, color: AppColors.userTextMuted),
          ),
          const SizedBox(height: 12),

          _buildQuickActionItem(
            icon: Icons.qr_code_scanner_rounded,
            iconBg: const Color(0xFFE6F4EA),
            iconColor: AppColors.userLimeAccent,
            title: 'Presensi (Kehadiran)',
            desc: 'Check-in & check-out GPS',
            onTap: onPresensi,
          ),
          _buildQuickActionItem(
            icon: Icons.edit_note_rounded,
            iconBg: const Color(0xFFE6F4EA),
            iconColor: AppColors.userLimeAccent,
            title: 'Logbook Harian',
            desc: 'Catat aktivitas & bukti',
            onTap: onLogbook,
          ),
          _buildQuickActionItem(
            icon: Icons.calendar_month_outlined,
            iconBg: const Color(0xFFE0F2FE),
            iconColor: const Color(0xFF2563EB),
            title: 'Ketidakhadiran',
            desc: 'Sakit, kampus, atau cuti',
            onTap: onCuti,
          ),
          _buildQuickActionItem(
            icon: Icons.chat_bubble_outline_rounded,
            iconBg: const Color(0xFFFEE2E2),
            iconColor: const Color(0xFFDC2626),
            title: 'Aduan Masalah',
            desc: 'Laporkan kendala lapangan',
            onTap: onAduan,
          ),
          _buildQuickActionItem(
            icon: Icons.star_outline_rounded,
            iconBg: const Color(0xFFF3E8FF),
            iconColor: const Color(0xFF9333EA),
            title: 'Arsip Nilai',
            desc: 'Nilai & umpan balik',
            onTap: onNilai,
          ),
          _buildQuickActionItem(
            icon: Icons.menu_book_rounded,
            iconBg: const Color(0xFFFEF9C3),
            iconColor: const Color(0xFFD97706),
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
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  Text(
                    desc,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.userTextMuted,
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildAktivitasNotifikasiCard({
    required List<Notifikasi> notifikasi,
    required VoidCallback onTapDetail,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aktivitas & Notifikasi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'terbaru',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: AppColors.userTextMuted,
                ),
                onPressed: onTapDetail,
                constraints: const BoxConstraints(),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (notifikasi.isEmpty)
            UserUi.kosong(
              'Belum ada aktivitas.',
              icon: Icons.notifications_none_rounded,
            ),
          for (final (i, n) in notifikasi.take(3).indexed) ...[
            if (i > 0)
              const Divider(height: 16, color: AppColors.userCardBorder),
            _buildNotifItem(
              icon: ikonNotifikasi(n),
              iconColor: warnaNotifikasi(n.type),
              title: n.judul,
              desc: n.pesan,
              time: n.waktu != null ? Fmt.relatif(n.waktu!) : '',
            ),
          ],
        ],
      ),
    );
  }

  /// Notification icon colour by type (success, info, warning or danger, as on the web).
  static Color warnaNotifikasi(String type) => switch (type) {
    'success' => AppColors.userLimeAccent,
    'warning' => const Color(0xFFD97706),
    'danger' || 'error' => const Color(0xFFDC2626),
    _ => const Color(0xFF2563EB),
  };

  static IconData ikonNotifikasi(Notifikasi n) => switch (n.target) {
    'absensi' => Icons.location_on_outlined,
    'logbook' => Icons.edit_note_rounded,
    'cuti' => Icons.calendar_month_outlined,
    'aduan' => Icons.chat_bubble_outline_rounded,
    'nilai' => Icons.star_outline_rounded,
    'informasi' => Icons.campaign_outlined,
    _ =>
      n.type == 'success'
          ? Icons.check_circle_outline_rounded
          : Icons.info_outline_rounded,
  };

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
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.userTextWhite,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.userTextMuted,
                  height: 1.3,
                ),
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

  static Widget buildFloatingChatbot({required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF00A2B9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFF00A2B9).withValues(alpha: 0.6),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3300A2B9),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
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
                Icon(Icons.smart_toy_rounded, color: Colors.white, size: 18),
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
