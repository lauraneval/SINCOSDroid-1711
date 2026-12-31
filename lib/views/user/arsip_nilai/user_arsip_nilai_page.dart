import 'package:flutter/material.dart';
import '../../../utils/formatters.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../user_common.dart';
import 'user_arsip_nilai_widgets.dart';

/// Evaluation archive and score recap. As on the web, only published
/// evaluations are shown.

class UserArsipNilaiPage extends StatefulWidget {
  const UserArsipNilaiPage({super.key});

  @override
  State<UserArsipNilaiPage> createState() => _UserArsipNilaiPageState();
}

class _UserArsipNilaiPageState extends State<UserArsipNilaiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Evaluasi>? _daftarEvaluasi;
  Map<String, dynamic>? _sertifikat;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final (items, _, _, _) = await NilaiService.daftar();
      Map<String, dynamic>? sertifikat;
      try {
        sertifikat = await NilaiService.sertifikat();
      } on ApiException {
        sertifikat = null;
      }
      if (!mounted) return;
      setState(() {
        _sertifikat = sertifikat;
        _daftarEvaluasi = items;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _daftarEvaluasi ?? [];
    final adaNilai = daftar.isNotEmpty;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'arsip_nilai',
        onLogout: () => UserUi.keluar(context),
      ),
      body: Column(
        children: [
          UserArsipNilaiWidgets.buildHeader(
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
                children: [
                  // Same summary as the web: final score, grade and student status.
                  UserArsipNilaiWidgets.buildSummaryCards(
                    skorAkhir: adaNilai
                        ? Fmt.skor(daftar.first.totalNilai)
                        : '-',
                    predikat: adaNilai ? 'Grade ${daftar.first.grade}' : '-',
                    statusMagang: UserUi.alumni ? 'Alumni' : 'Sedang Magang',
                  ),
                  const SizedBox(height: 16),

                  if (_daftarEvaluasi == null)
                    _error != null
                        ? UserUi.gagal(_error!, _muat)
                        : UserUi.memuat()
                  else if (daftar.isEmpty)
                    UserArsipNilaiWidgets.buildEmptyState()
                  else ...[
                    if (_sertifikat == null && UserUi.alumni) ...[
                      UserArsipNilaiWidgets.buildSertifikatMenungguCard(),
                      const SizedBox(height: 12),
                    ],
                    if (_sertifikat != null) ...[
                      UserArsipNilaiWidgets.buildSertifikatCard(
                        data: _sertifikat!,
                        onUnduh: () => UserUi.bukaUrl(
                          context,
                          _sertifikat!['url'] as String,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    // Download the PDF transcript (as on the web).
                    Align(
                      alignment: Alignment.centerRight,
                      child: UserUi.tombolExport(
                        context,
                        pdf: ExportService.nilaiPdf,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...daftar.map(
                      (item) =>
                          UserArsipNilaiWidgets.buildEvaluasiCard(data: item),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
