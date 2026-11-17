import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../presensi/user_presensi_page.dart';
import '../user_common.dart';
import 'user_info_perusahaan_widgets.dart';

/// ============================================================================
/// FILE: user_info_perusahaan_page.dart
/// FOLDER: lib/views/user/info_perusahaan/
/// DESKRIPSI:
/// Halaman Informasi Perusahaan & Panduan Magang Peserta Magang (Gambar 1, 2, dan 3).
/// Profil perusahaan, penempatan, jadwal kerja, dan pengumuman diambil dari API /peserta/informasi.
/// ============================================================================

class UserInfoPerusahaanPage extends StatefulWidget {
  const UserInfoPerusahaanPage({super.key});

  @override
  State<UserInfoPerusahaanPage> createState() => _UserInfoPerusahaanPageState();
}

class _UserInfoPerusahaanPageState extends State<UserInfoPerusahaanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  InfoPerusahaan? _info;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final info = await InformasiService.semua();
      if (mounted) {
        setState(() {
          _info = info;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _unduhDokumen(String filename) {
    // Di web tautan dokumen panduan ini juga belum berisi berkas
    UserUi.pesan(context, '"$filename" belum tersedia. Silakan minta ke admin SDM.');
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    final penempatan = info?.penempatan;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'info_perusahaan',
        onLogout: () => UserUi.keluar(context),
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserInfoPerusahaanWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: AuthService.currentUser?.nama ?? '',
          ),

          // 2. Konten Scrollable
          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: info == null
                    ? [_error != null ? UserUi.gagal(_error!, _muat) : UserUi.memuat()]
                    : [
                        // 1. Profil Perusahaan (Gambar 1)
                        UserInfoPerusahaanWidgets.buildProfilPerusahaanCard(info: info, context: context),
                        const SizedBox(height: 14),

                        // 2. Penempatan & Jadwal Magang (Gambar 1)
                        UserInfoPerusahaanWidgets.buildPenempatanJadwalCard(
                          divisi: penempatan?.divisi ?? 'Belum Ditentukan',
                          pembimbing: penempatan?.namaPembimbing ?? 'Belum Diplot',
                          tglMulai: penempatan?.tanggalMulai != null ? Fmt.tanggalPendek(penempatan!.tanggalMulai!) : '-',
                          tglSelesai: penempatan?.tanggalSelesai != null ? Fmt.tanggalPendek(penempatan!.tanggalSelesai!) : '-',
                          kantor: info.kantor,
                          onBukaPresensi: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const UserPresensiPage()),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        // Pengumuman & informasi yang diterbitkan admin
                        UserInfoPerusahaanWidgets.buildInformasiCard(context: context, informasi: info.informasi),
                        const SizedBox(height: 14),

                        // 3. Tata Tertib Magang (Gambar 2)
                        UserInfoPerusahaanWidgets.buildTataTertibCard(),
                        const SizedBox(height: 14),

                        // 4. Prosedur Keselamatan Kerja (K3) (Gambar 2)
                        UserInfoPerusahaanWidgets.buildK3ProcedureCard(),
                        const SizedBox(height: 14),

                        // 5. Kontak Penting & Dokumen Panduan (Gambar 3)
                        UserInfoPerusahaanWidgets.buildKontakDokumenCard(
                          onUnduhDokumen: _unduhDokumen,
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
