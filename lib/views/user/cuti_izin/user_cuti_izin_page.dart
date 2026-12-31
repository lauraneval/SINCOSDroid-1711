import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../user_common.dart';
import 'user_cuti_izin_widgets.dart';

/// Leave and permission requests (/peserta/cuti). Requests still awaiting
/// review can be cancelled.

class UserCutiIzinPage extends StatefulWidget {
  const UserCutiIzinPage({super.key});

  @override
  State<UserCutiIzinPage> createState() => _UserCutiIzinPageState();
}

class _UserCutiIzinPageState extends State<UserCutiIzinPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedKategori = 'Semua Kategori';
  String _selectedStatus = 'Semua Status';

  // Label to server value.
  static const Map<String, String?> _kategori = {
    'Semua Kategori': null,
    'Cuti Kepentingan Pribadi / Keluarga': 'personal_leave',
    'Izin Sakit': 'sick_leave',
    'Izin Kegiatan Akademik': 'academic_leave',
    'Izin Kegiatan Dinas': 'official_permission',
    'Izin Keadaan Darurat': 'emergency',
    'Jenis Izin Lainnya': 'other',
  };

  static const Map<String, String?> _status = {
    'Semua Status': null,
    'Menunggu Review': 'submitted',
    'Sedang Diperiksa': 'under_review',
    'Disetujui': 'approved',
    'Ditolak': 'rejected',
    'Dibatalkan': 'cancelled',
  };

  List<Cuti>? _daftarCuti;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      // A participant has few leave records, so fetch them all at once to keep the
      // summary and filters accurate.
      final halaman = await CutiService.daftar(perPage: 50);
      if (mounted) {
        setState(() {
          _daftarCuti = halaman.items;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  List<Cuti> get _filteredCuti {
    final query = _searchCtrl.text.trim().toLowerCase();
    final jenis = _kategori[_selectedKategori];
    final status = _status[_selectedStatus];

    return (_daftarCuti ?? []).where((item) {
      if (query.isNotEmpty &&
          !item.alasan.toLowerCase().contains(query) &&
          !item.jenisLabel.toLowerCase().contains(query)) {
        return false;
      }
      if (jenis != null && item.jenis != jenis) return false;
      if (status != null && item.status != status) return false;
      return true;
    }).toList();
  }

  Future<void> _bukaModalPengajuan() async {
    final pesan = await UserCutiIzinWidgets.showFormModal(context: context);
    if (pesan == null || !mounted) return;
    UserUi.pesan(context, pesan);
    _muat();
  }

  Future<void> _batalkan(Cuti cuti) async {
    final ya = await UserUi.konfirmasi(
      context,
      judul: 'Batalkan pengajuan?',
      isi:
          'Pengajuan ${cuti.jenisLabel} akan dibatalkan dan tidak diproses pembimbing.',
      ya: 'Batalkan',
    );
    if (!ya) return;
    try {
      final pesan = await CutiService.batalkan(cuti.id);
      if (!mounted) return;
      UserUi.pesan(context, pesan);
      _muat();
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final semua = _daftarCuti ?? [];
    final listTampil = _filteredCuti;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'cuti_izin',
        onLogout: () => UserUi.keluar(context),
      ),
      body: Column(
        children: [
          UserCutiIzinWidgets.buildHeader(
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
                  if (UserUi.alumni)
                    UserUi.bannerAlumni('Pengajuan ketidakhadiran'),
                  UserCutiIzinWidgets.buildActionHeader(
                    onAjukan: UserUi.alumni ? null : _bukaModalPengajuan,
                  ),
                  const SizedBox(height: 14),

                  UserCutiIzinWidgets.buildSummaryCards(
                    total: semua.length,
                    menunggu: semua
                        .where(
                          (e) =>
                              e.status == 'submitted' ||
                              e.status == 'under_review',
                        )
                        .length,
                    disetujui: semua
                        .where((e) => e.status == 'approved')
                        .length,
                  ),
                  const SizedBox(height: 14),

                  UserCutiIzinWidgets.buildFilterSection(
                    searchCtrl: _searchCtrl,
                    onSearchChanged: (_) => setState(() {}),
                    selectedKategori: _selectedKategori,
                    listKategori: _kategori.keys.toList(),
                    onKategoriChanged: (val) {
                      if (val != null) setState(() => _selectedKategori = val);
                    },
                    selectedStatus: _selectedStatus,
                    listStatus: _status.keys.toList(),
                    onStatusChanged: (val) {
                      if (val != null) setState(() => _selectedStatus = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  if (_daftarCuti == null)
                    _error != null
                        ? UserUi.gagal(_error!, _muat)
                        : UserUi.memuat()
                  else if (listTampil.isEmpty)
                    UserCutiIzinWidgets.buildEmptyState(
                      onAjukan: UserUi.alumni ? null : _bukaModalPengajuan,
                    )
                  else
                    ...listTampil.map(
                      (item) => UserCutiIzinWidgets.buildCutiItemCard(
                        context: context,
                        data: item,
                        onBatalkan: () => _batalkan(item),
                      ),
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
