import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../common/app_header_bar.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_page.dart';
import 'data_mahasiswa_page.dart';
import 'dokumen_verifikasi_page.dart';
import 'sertifikat_pkl_page.dart';
import 'presensi_koreksi_page.dart';
import 'logbook_pkl_page.dart';
import 'cuti_izin_page.dart';
import 'aduan_masalah_page.dart';
import 'nilai_harian_page.dart';
import 'info_pengumuman_page.dart';
import 'chatbot_faq_page.dart';
import 'admin_profile_page.dart';
import 'admin_common.dart';

class AdminDashboardWidgets {
  static Widget buildHeader({
    required BuildContext context,
    required VoidCallback onLogoutTap,
    required GlobalKey<ScaffoldState> scaffoldKey,
    String title = 'Monitoring Mahasiswa PKL',
    String subtitle =
        'Kelola dan pantau data mahasiswa PKL dengan mudah dan efisien.',
    bool showBackButton = false,
    VoidCallback? onBackTap,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              onBack: showBackButton
                  ? (onBackTap ?? () => Navigator.pop(context))
                  : null,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textGrey,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildTitleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.adminCyanLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: AppColors.adminCyan,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard Admin',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Ringkasan statistik mahasiswa PKL, status magang, divisi, dan sebaran universitas.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textGrey,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildStatCards({
    required int magangHariIni,
    required int totalMahasiswa,
    required int akanDatang,
    required int divisiTerlibat,
    int? belumSelesai,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.adminCyan,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.adminCyan.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Magang Hari Ini',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.calendar_today_outlined,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      magangHariIni.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Mahasiswa aktif saat ini',
                      style: TextStyle(color: Colors.white70, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Mahasiswa',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.adminCyanLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.people_outline,
                            color: AppColors.adminCyan,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      totalMahasiswa.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        color: AppColors.adminCyan,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${belumSelesai ?? totalMahasiswa} mahasiswa belum selesai',
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 10.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Akan Datang',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.adminCyanLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.schedule_outlined,
                            color: AppColors.adminCyan,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      akanDatang.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        color: AppColors.adminCyan,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Belum memulai magang',
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Divisi Terlibat',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.adminCyanLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.domain_outlined,
                            color: AppColors.adminCyan,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      divisiTerlibat.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        color: AppColors.adminCyan,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Divisi penempatan aktif',
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget buildDivisiBarChartCard({List<(String, int)> data = const []}) {
    final maks = data.fold<int>(0, (m, e) => math.max(m, e.$2));
    final skala = math.max(maks, 1);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jumlah Mahasiswa per Divisi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Total mahasiswa magang pada setiap divisi penempatan.',
            style: TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 20),
          if (data.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Belum ada data divisi.',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            )
          else
            SizedBox(
              height: 220,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 150,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$skala',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const Text(
                          '0',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: math.max(0, 260 - 30),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final e in data)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: SizedBox(
                                  width: 76,
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 150,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${e.$2}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.adminCyan,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              width: 36,
                                              height: 130 * e.$2 / skala,
                                              decoration: BoxDecoration(
                                                color: AppColors.adminCyan,
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                      top: Radius.circular(8),
                                                    ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppColors.adminCyan
                                                        .withValues(
                                                          alpha: 0.25,
                                                        ),
                                                    blurRadius: 4,
                                                    offset: const Offset(0, -2),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: 1,
                                        color: const Color(0xFFCBD5E1),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        e.$1,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static Widget buildStatusDonutChartCard({
    int aktif = 0,
    int akanDatang = 0,
    int selesai = 0,
  }) {
    final total = aktif + akanDatang + selesai;
    final persenAktif = total == 0 ? 0 : (aktif * 100 / total).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Magang',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Proporsi mahasiswa berdasarkan status magang.',
            style: TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(
                painter: _DonutChartPainter([
                  (aktif, AppColors.adminCyan),
                  (akanDatang, const Color(0xFF38BDF8)),
                  (selesai, const Color(0xFF64748B)),
                ]),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$persenAktif%',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.adminCyan,
                        ),
                      ),
                      const Text(
                        'Aktif',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: [
              _buildLegendItem(
                color: AppColors.adminCyan,
                label: 'Aktif ($aktif)',
              ),
              _buildLegendItem(
                color: const Color(0xFF38BDF8),
                label: 'Akan Datang ($akanDatang)',
              ),
              _buildLegendItem(
                color: const Color(0xFF64748B),
                label: 'Selesai ($selesai)',
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildLegendItem({
    required Color color,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
        ),
      ],
    );
  }

  static Widget buildUniversitasBarChartCard({
    List<(String, int)> data = const [],
  }) {
    final skala = math.max(data.fold<int>(0, (m, e) => math.max(m, e.$2)), 1);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sebaran Mahasiswa per Universitas',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Jumlah mahasiswa PKL berdasarkan institusi pendidikan.',
            style: TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
          const SizedBox(height: 20),
          if (data.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Belum ada data universitas.',
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            ),
          for (final e in data) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    e.$1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
                Text(
                  '${e.$2}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.adminCyan,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 18,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: e.$2 / skala,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF22D3EE), AppColors.adminCyan],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          if (data.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '0',
                  style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
                Text(
                  '$skala',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  static Widget buildDrawer(
    BuildContext context, {
    String currentRoute = 'dashboard',
  }) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/logo-pln.png',
                    height: 30,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Color(0xFF475569),
                      size: 22,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 6, bottom: 8),
                    child: Text(
                      'MENU UTAMA',
                      style: TextStyle(
                        color: AppColors.adminCyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  _buildDrawerItem(
                    context: context,
                    icon: Icons.dashboard_outlined,
                    label: 'Dashboard',
                    isSelected: currentRoute == 'dashboard',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'dashboard') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminDashboardPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.person_outline_rounded,
                    label: 'Data Mahasiswa',
                    isSelected: currentRoute == 'data_mahasiswa',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'data_mahasiswa') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DataMahasiswaPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.description_outlined,
                    label: 'Dokumen Verification',
                    isSelected: currentRoute == 'dokumen_verification',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'dokumen_verification') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DokumenVerifikasiPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.badge_outlined,
                    label: 'Sertifikat',
                    isSelected: currentRoute == 'sertifikat',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'sertifikat') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SertifikatPklPage(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 18),

                  const Padding(
                    padding: EdgeInsets.only(left: 6, bottom: 8),
                    child: Text(
                      'MONITORING & EVALUASI',
                      style: TextStyle(
                        color: AppColors.adminCyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  _buildDrawerItem(
                    context: context,
                    icon: Icons.location_on_outlined,
                    label: 'Presensi (Kehadiran)',
                    isSelected: currentRoute == 'presensi',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'presensi') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PresensiKoreksiPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.fact_check_outlined,
                    label: 'Logbook PKL',
                    isSelected: currentRoute == 'logbook',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'logbook') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LogbookPklPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.calendar_today_outlined,
                    label: 'Ketidakhadiran',
                    isSelected: currentRoute == 'cuti_izin',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'cuti_izin') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CutiIzinPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.help_outline_rounded,
                    label: 'Aduan Masalah',
                    isSelected: currentRoute == 'aduan',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'aduan') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AduanMasalahPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.star_outline_rounded,
                    label: 'Penilaian Akhir',
                    isSelected: currentRoute == 'nilai_harian',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'nilai_harian') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NilaiHarianPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.apartment_rounded,
                    label: 'Info & Pengumuman',
                    isSelected: currentRoute == 'pengumuman',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'pengumuman') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const InfoPengumumanPage(),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.smart_toy_outlined,
                    label: 'Chatbot FAQ',
                    isSelected: currentRoute == 'chatbot',
                    onTap: () {
                      Navigator.pop(context);
                      if (currentRoute != 'chatbot') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChatbotFaqPage(),
                          ),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 6),

                  _buildDrawerItem(
                    context: context,
                    icon: Icons.account_circle_outlined,
                    label: 'Profil Saya',
                    isSelected: currentRoute == 'profil',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminProfilePage(isAdmin: true),
                        ),
                      );
                    },
                  ),

                  _buildDrawerItem(
                    context: context,
                    icon: Icons.logout,
                    label: 'Keluar (Logout)',
                    isSelected: false,
                    isDanger: true,
                    onTap: () {
                      Navigator.pop(context);
                      // Confirm, then revoke the token on the server before returning to login.
                      AdminUi.keluar(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.adminCyanLight : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        leading: Icon(
          icon,
          color: isDanger
              ? AppColors.dangerRed
              : (isSelected ? AppColors.adminCyan : const Color(0xFF475569)),
          size: 22,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isDanger
                ? AppColors.dangerRed
                : (isSelected ? AppColors.adminCyan : const Color(0xFF1E293B)),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13.5,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onTap: onTap,
      ),
    );
  }
}

/// Donut chart of internship statuses. Each segment is (count, colour); an
/// empty dataset renders a grey ring.
class _DonutChartPainter extends CustomPainter {
  final List<(int, Color)> segmen;

  _DonutChartPainter(this.segmen);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 24.0;
    final rect = Rect.fromCircle(
      center: center,
      radius: radius - strokeWidth / 2,
    );
    final total = segmen.fold<int>(0, (t, e) => t + e.$1);

    Paint cat(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    if (total == 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, cat(const Color(0xFFE2E8F0)));
      return;
    }

    var mulai = -math.pi / 2;
    for (final (jumlah, warna) in segmen) {
      if (jumlah == 0) continue;
      final sudut = 2 * math.pi * jumlah / total;
      canvas.drawArc(rect, mulai, sudut, false, cat(warna));
      mulai += sudut;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.segmen != segmen;
}
