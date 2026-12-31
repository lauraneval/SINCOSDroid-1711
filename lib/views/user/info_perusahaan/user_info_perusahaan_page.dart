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

/// Company information and internship guide (/peserta/informasi): company
/// profile, placement, working hours and announcements.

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
    // The guide document links are also empty on the web for now.
    UserUi.pesan(
      context,
      '"$filename" belum tersedia. Silakan minta ke admin SDM.',
    );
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
          UserInfoPerusahaanWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: AuthService.currentUser?.nama ?? '',
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: info == null
                    ? [
                        _error != null
                            ? UserUi.gagal(_error!, _muat)
                            : UserUi.memuat(),
                      ]
                    : [
                        UserInfoPerusahaanWidgets.buildProfilPerusahaanCard(
                          info: info,
                          context: context,
                        ),
                        const SizedBox(height: 14),

                        UserInfoPerusahaanWidgets.buildPenempatanJadwalCard(
                          divisi: penempatan?.divisi ?? 'Belum Ditentukan',
                          pembimbing:
                              penempatan?.namaPembimbing ?? 'Belum Diplot',
                          tglMulai: penempatan?.tanggalMulai != null
                              ? Fmt.tanggalPendek(penempatan!.tanggalMulai!)
                              : '-',
                          tglSelesai: penempatan?.tanggalSelesai != null
                              ? Fmt.tanggalPendek(penempatan!.tanggalSelesai!)
                              : '-',
                          kantor: info.kantor,
                          onBukaPresensi: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const UserPresensiPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        UserInfoPerusahaanWidgets.buildInformasiCard(
                          context: context,
                          informasi: info.informasi,
                        ),
                        const SizedBox(height: 14),

                        UserInfoPerusahaanWidgets.buildTataTertibCard(),
                        const SizedBox(height: 14),

                        UserInfoPerusahaanWidgets.buildK3ProcedureCard(),
                        const SizedBox(height: 14),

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
