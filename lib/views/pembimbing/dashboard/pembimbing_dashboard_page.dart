import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../pembimbing_common.dart';
import '../mahasiswa_bimbingan/mahasiswa_bimbingan_page.dart';
import 'pembimbing_dashboard_widgets.dart';

/// Halaman Utama: Dashboard Pembimbing Lapangan
/// Halaman ini menampilkan ringkasan data bimbingan sesuai Gambar 1.
class PembimbingDashboardPage extends StatefulWidget {
  const PembimbingDashboardPage({super.key});

  @override
  State<PembimbingDashboardPage> createState() => _PembimbingDashboardPageState();
}

class _PembimbingDashboardPageState extends State<PembimbingDashboardPage> {
  // Key untuk mengontrol pembukaan Sidebar Drawer dari tombol Hamburger
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Ringkasan dari API /pembimbing/dashboard
  DashboardPembimbing? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await PembimbingService.dashboard();
      if (mounted) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  int _ringkasan(String kunci) => _data?.ringkasan[kunci] ?? 0;

  // Fungsi Konfirmasi Logout (cabut token lalu kembali ke Halaman Login)
  void _confirmLogout() => PembimbingUi.keluar(context);

  // Fungsi Berpindah ke Halaman Daftar Mahasiswa Bimbingan (Gambar 2)
  Future<void> _bukaMahasiswaBimbingan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MahasiswaBimbinganPage(),
      ),
    );
    if (mounted) _muat();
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
            nama: PembimbingUi.namaAkun,
            role: AuthService.currentUser?.role ?? 'Pembimbing Lapangan',
          ),

          // 2. Konten Utama Dashboard yang Bisa Di-scroll
          Expanded(
            child: RefreshIndicator(
              color: PembimbingUi.utama,
              onRefresh: _muat,
              child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 4 Kotak Ringkasan Statistik (Gambar 1: Mahasiswa, Logbook, Koreksi, Cuti)
                  if (_data == null && _error != null) PembimbingUi.gagal(_error!, _muat),
                  PembimbingDashboardWidgets.buildStatCards(
                    mahasiswaCount: _ringkasan('total_mahasiswa'),
                    logbookPending: _ringkasan('logbook_menunggu'),
                    koreksiAbsensi: _ringkasan('koreksi_menunggu'),
                    pengajuanCuti: _ringkasan('cuti_menunggu'),
                  ),
                  const SizedBox(height: 12),
                  // Kehadiran hari ini & aduan aktif (ringkasan dashboard web)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      'Hari ini: ${_ringkasan('hadir_hari_ini')} hadir, ${_ringkasan('terlambat_hari_ini')} terlambat, '
                      '${_ringkasan('izin_hari_ini')} izin, ${_ringkasan('belum_hadir')} belum hadir · ${_ringkasan('aduan_aktif')} aduan aktif',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kartu Daftar Mahasiswa Bimbingan Aktif (Gambar 1)
                  PembimbingDashboardWidgets.buildMahasiswaBimbinganAktifCard(
                    context: context,
                    onLihatSemua: _bukaMahasiswaBimbingan,
                    mahasiswaList: (_data?.mahasiswa ?? []).map(PembimbingUi.mahasiswa).toList(),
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
          ),
        ],
      ),
    );
  }
}
