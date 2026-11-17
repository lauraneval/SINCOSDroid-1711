import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../user_common.dart';
import 'user_aduan_detail_page.dart';
import 'user_aduan_widgets.dart';

/// ============================================================================
/// FILE: user_aduan_page.dart
/// FOLDER: lib/views/user/aduan/
/// DESKRIPSI:
/// Halaman Aduan Masalah & Kendala Peserta Magang (Gambar 4 & Gambar 5).
/// Data dari API /peserta/aduan; ketuk aduan untuk melihat & membalas tanggapan petugas.
/// ============================================================================

class UserAduanPage extends StatefulWidget {
  const UserAduanPage({super.key});

  @override
  State<UserAduanPage> createState() => _UserAduanPageState();
}

class _UserAduanPageState extends State<UserAduanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scroll = ScrollController();

  final List<Aduan> _daftarAduan = [];
  int _page = 1;
  bool _adaLagi = true;
  bool _memuat = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) _muatBerikutnya();
    });
    _muatBerikutnya();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _muatBerikutnya() async {
    if (_memuat || !_adaLagi) return;
    setState(() => _memuat = true);
    try {
      final halaman = await AduanService.daftar(page: _page);
      if (!mounted) return;
      setState(() {
        _daftarAduan.addAll(halaman.items);
        _adaLagi = halaman.adaLagi;
        _page++;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _muatUlang() async {
    while (_memuat) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted) return;
    setState(() {
      _daftarAduan.clear();
      _page = 1;
      _adaLagi = true;
    });
    await _muatBerikutnya();
  }

  Future<void> _bukaModalAduan() async {
    final hasil = await UserAduanWidgets.showBuatAduanModal(context: context);
    if (hasil == null || !mounted) return;
    UserUi.pesan(context, hasil.$2);
    _muatUlang();
  }

  Future<void> _bukaDetail(Aduan aduan) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => UserAduanDetailPage(id: aduan.id)));
    if (mounted) _muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'aduan',
        onLogout: () => UserUi.keluar(context),
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserAduanWidgets.buildHeader(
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
              onRefresh: _muatUlang,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  // Header Action Box & Tombol "+ Buat Aduan Baru" (Gambar 4)
                  if (UserUi.alumni) UserUi.bannerAlumni('Pengajuan aduan'),
                  UserAduanWidgets.buildActionHeader(
                    onBuatAduan: UserUi.alumni ? null : _bukaModalAduan,
                  ),
                  const SizedBox(height: 16),

                  // List Data atau Empty State (Gambar 4)
                  if (_daftarAduan.isEmpty && _error != null)
                    UserUi.gagal(_error!, _muatUlang)
                  else if (_daftarAduan.isEmpty && !_memuat)
                    UserAduanWidgets.buildEmptyState(
                      onBuatAduan: UserUi.alumni ? null : _bukaModalAduan,
                    )
                  else
                    ..._daftarAduan.map(
                      (item) => UserAduanWidgets.buildAduanItemCard(
                        data: item,
                        onDetail: () => _bukaDetail(item),
                      ),
                    ),
                  if (_memuat) UserUi.memuat(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
