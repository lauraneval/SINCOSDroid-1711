import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import '../pembimbing_common.dart';
import 'pembimbing_cuti_izin_widgets.dart';

/// Leave and permission review for the supervisor's students (/pembimbing/cuti).
/// Approval marks attendance for the affected working days, as on the web.
class PembimbingCutiIzinPage extends StatefulWidget {
  const PembimbingCutiIzinPage({super.key});

  @override
  State<PembimbingCutiIzinPage> createState() => _PembimbingCutiIzinPageState();
}

class _PembimbingCutiIzinPageState extends State<PembimbingCutiIzinPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedMahasiswa = '-- Semua Mahasiswa --';
  String _selectedStatus = '-- Semua Status --';
  String _selectedJenis = '-- Semua Jenis --';

  List<MhsRingkas> _bimbingan = [];
  List<String> get _listMahasiswa => [
    '-- Semua Mahasiswa --',
    ..._bimbingan.map((m) => '${m.nama} (${m.nim})'),
  ];

  static const Map<String, String?> _statusFilter = {
    '-- Semua Status --': null,
    'Menunggu Review': 'submitted',
    'Disetujui': 'approved',
    'Ditolak': 'rejected',
    'Dibatalkan': 'cancelled',
  };
  List<String> get _listStatus => _statusFilter.keys.toList();

  // Same leave types as the web.
  static const Map<String, String?> _jenisFilter = {
    '-- Semua Jenis --': null,
    'Cuti Pribadi': 'personal_leave',
    'Izin Sakit': 'sick_leave',
    'Izin Kegiatan Akademik': 'academic_leave',
    'Izin Dinas / Resmi': 'official_permission',
    'Keadaan Darurat': 'emergency',
    'Lainnya': 'other',
  };
  List<String> get _listJenis => _jenisFilter.keys.toList();

  List<Map<String, dynamic>>? _dataCuti;
  Map<String, dynamic> _meta = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  int? get _mahasiswaId {
    final idx = _listMahasiswa.indexOf(_selectedMahasiswa);
    return idx > 0 ? _bimbingan[idx - 1].id : null;
  }

  Future<void> _muat() async {
    try {
      _bimbingan = (await PembimbingService.referensi()).mahasiswa;
      final halaman = await PembimbingService.cuti(
        status: _statusFilter[_selectedStatus],
        jenis: _jenisFilter[_selectedJenis],
        mahasiswaId: _mahasiswaId,
      );
      if (!mounted) return;
      setState(() {
        _dataCuti = halaman.items.map(PembimbingUi.cuti).toList();
        _meta = halaman.meta;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _confirmLogout() => PembimbingUi.keluar(context);

  // Card statistics from the server (all supervised students, as on the web).
  int get _countReview => (_meta['pending'] as num?)?.toInt() ?? 0;
  int get _countDisetujui => (_meta['approved'] as num?)?.toInt() ?? 0;
  int get _countDitolak => (_meta['rejected'] as num?)?.toInt() ?? 0;

  List<Map<String, dynamic>> get _filteredCuti => _dataCuti ?? [];

  void _bukaModalTinjau(Map<String, dynamic> item) {
    if (item['statusKey'] != 'submitted') {
      PembimbingUi.pesan(
        context,
        'Pengajuan ini sudah berstatus "${item['status']}".',
      );
      return;
    }
    PembimbingCutiIzinWidgets.showTinjauCutiModal(
      context: context,
      item: item,
      onSave: (newStatus, newCatatan) async {
        if (newStatus != 'Disetujui' && newStatus != 'Ditolak') {
          PembimbingUi.pesan(
            context,
            'Pilih Disetujui atau Ditolak terlebih dahulu.',
            error: true,
          );
          return;
        }
        try {
          final pesan = await PembimbingService.reviewCuti(
            item['id'] as int,
            setujui: newStatus == 'Disetujui',
            catatan: newCatatan,
          );
          if (!mounted) return;
          PembimbingUi.pesan(context, pesan);
          _muat();
        } on ApiException catch (e) {
          if (mounted) PembimbingUi.pesan(context, e.message, error: true);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listTampil = _filteredCuti;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'cuti_izin',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          PembimbingCutiIzinWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: PembimbingUi.namaAkun,
            role: AuthService.currentUser?.role ?? 'Pembimbing Lapangan',
          ),

          Expanded(
            child: RefreshIndicator(
              color: PembimbingUi.utama,
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                children: [
                  PembimbingCutiIzinWidgets.buildStatCards(
                    menungguReview: _countReview,
                    disetujui: _countDisetujui,
                    ditolak: _countDitolak,
                  ),
                  const SizedBox(height: 16),

                  PembimbingCutiIzinWidgets.buildFilterSection(
                    context: context,
                    selectedMahasiswa: _selectedMahasiswa,
                    listMahasiswa: _listMahasiswa,
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    selectedJenis: _selectedJenis,
                    listJenis: _listJenis,
                    onMahasiswaChanged: (val) {
                      setState(
                        () =>
                            _selectedMahasiswa = val ?? '-- Semua Mahasiswa --',
                      );
                      _muat();
                    },
                    onStatusChanged: (val) {
                      setState(
                        () => _selectedStatus = val ?? '-- Semua Status --',
                      );
                      _muat();
                    },
                    onJenisChanged: (val) {
                      setState(
                        () => _selectedJenis = val ?? '-- Semua Jenis --',
                      );
                      _muat();
                    },
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Daftar Pengajuan Cuti & Izin',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_dataCuti == null)
                    (_error != null
                        ? PembimbingUi.gagal(_error!, _muat)
                        : PembimbingUi.memuat())
                  else if (listTampil.isEmpty)
                    PembimbingCutiIzinWidgets.buildEmptyState()
                  else
                    ...listTampil.map((item) {
                      return PembimbingCutiIzinWidgets.buildCutiCard(
                        context: context,
                        item: item,
                        onTinjau: () => _bukaModalTinjau(item),
                      );
                    }),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
