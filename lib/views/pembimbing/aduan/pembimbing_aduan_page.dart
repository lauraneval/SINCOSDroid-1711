import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import '../pembimbing_common.dart';
import 'pembimbing_aduan_widgets.dart';

/// Complaint monitoring and responses for the supervisor's students (/pembimbing/aduan).
/// Responses can be flagged as internal notes, as on the web.
class PembimbingAduanPage extends StatefulWidget {
  const PembimbingAduanPage({super.key});

  @override
  State<PembimbingAduanPage> createState() => _PembimbingAduanPageState();
}

class _PembimbingAduanPageState extends State<PembimbingAduanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = '-- Semua Status --';
  String _selectedPrioritas = '-- Semua Prioritas --';

  // Filter label to server complaint status.
  static const Map<String, String?> _statusFilter = {
    '-- Semua Status --': null,
    'Aduan Baru': 'submitted',
    'Terverifikasi': 'verified',
    'Sedang Diproses': 'in_progress',
    'Menunggu Respon Peserta': 'waiting_for_participant',
    'Selesai': 'resolved',
    'Ditutup': 'closed',
    'Ditolak': 'rejected',
  };
  List<String> get _listStatus => _statusFilter.keys.toList();

  static const Map<String, String?> _prioritasFilter = {
    '-- Semua Prioritas --': null,
    'Rendah': 'low',
    'Sedang': 'medium',
    'Tinggi': 'high',
    'Urgent': 'urgent',
  };
  List<String> get _listPrioritas => _prioritasFilter.keys.toList();

  List<Map<String, dynamic>>? _dataAduan;
  Map<String, dynamic> _meta = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final halaman = await PembimbingService.aduan(
        status: _statusFilter[_selectedStatus],
        prioritas: _prioritasFilter[_selectedPrioritas],
      );
      if (!mounted) return;
      setState(() {
        _dataAduan = halaman.items.map(PembimbingUi.aduan).toList();
        _meta = halaman.meta;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _confirmLogout() => PembimbingUi.keluar(context);

  int get _countAduanBaru => (_meta['pending'] as num?)?.toInt() ?? 0;
  int get _countSedangDiproses => (_meta['in_progress'] as num?)?.toInt() ?? 0;
  int get _countSelesai => (_meta['resolved'] as num?)?.toInt() ?? 0;

  List<Map<String, dynamic>> get _filteredAduan => _dataAduan ?? [];

  void _bukaModalTanggapi(Map<String, dynamic> item) {
    PembimbingAduanWidgets.showTanggapiAduanModal(
      context: context,
      item: item,
      onSave: (newStatus, newTanggapan, internal) async {
        try {
          final (_, pesan) = await PembimbingService.balasAduan(
            item['id'] as int,
            pesan: newTanggapan,
            status: newStatus,
            internal: internal,
          );
          if (mounted) {
            PembimbingUi.pesan(context, '$pesan (${item['tiket']})');
            _muat();
          }
          return null;
        } on ApiException catch (e) {
          return e.message;
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listTampil = _filteredAduan;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'aduan_masalah',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          PembimbingAduanWidgets.buildHeader(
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
                  PembimbingAduanWidgets.buildStatCards(
                    aduanBaru: _countAduanBaru,
                    sedangDiproses: _countSedangDiproses,
                    selesaiDitangani: _countSelesai,
                  ),
                  const SizedBox(height: 16),

                  PembimbingAduanWidgets.buildFilterSection(
                    context: context,
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    selectedPrioritas: _selectedPrioritas,
                    listPrioritas: _listPrioritas,
                    onStatusChanged: (val) {
                      setState(
                        () => _selectedStatus = val ?? '-- Semua Status --',
                      );
                      _muat();
                    },
                    onPrioritasChanged: (val) {
                      setState(
                        () =>
                            _selectedPrioritas = val ?? '-- Semua Prioritas --',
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
                          'Daftar Tiket Kendala Mahasiswa',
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

                  if (_dataAduan == null)
                    (_error != null
                        ? PembimbingUi.gagal(_error!, _muat)
                        : PembimbingUi.memuat())
                  else if (listTampil.isEmpty)
                    PembimbingAduanWidgets.buildEmptyState()
                  else
                    ...listTampil.map((item) {
                      return PembimbingAduanWidgets.buildAduanCard(
                        context: context,
                        item: item,
                        onTanggapi: () => _bukaModalTanggapi(item),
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
