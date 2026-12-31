import 'dart:async';
import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import '../pembimbing_common.dart';
import 'pembimbing_logbook_widgets.dart';

/// Daily logbook review for the supervisor's students (/pembimbing/logbook).
class PembimbingLogbookPage extends StatefulWidget {
  const PembimbingLogbookPage({super.key});

  @override
  State<PembimbingLogbookPage> createState() => _PembimbingLogbookPageState();
}

class _PembimbingLogbookPageState extends State<PembimbingLogbookPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedMahasiswa = '-- Semua Mahasiswa --';
  String _selectedStatus = '-- Semua Status --';
  DateTime? _selectedDate;
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  List<MhsRingkas> _bimbingan = [];
  List<String> get _listMahasiswa => [
    '-- Semua Mahasiswa --',
    ..._bimbingan.map((m) => '${m.nama} (${m.nim})'),
  ];

  // Filter label to server logbook status.
  static const Map<String, String?> _statusFilter = {
    '-- Semua Status --': null,
    'Disetujui': 'approved',
    'Menunggu Validasi': 'submitted',
    'Perlu Revisi': 'revision_required',
    'Ditolak': 'rejected',
  };
  List<String> get _listStatus => _statusFilter.keys.toList();

  List<Map<String, dynamic>>? _dataLogbook;
  Map<String, dynamic> _meta = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), _muat);
    });
    _muat();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  int? get _mahasiswaId {
    final idx = _listMahasiswa.indexOf(_selectedMahasiswa);
    return idx > 0 ? _bimbingan[idx - 1].id : null;
  }

  Future<void> _muat() async {
    try {
      final ref = await PembimbingService.referensi();
      _bimbingan = ref.mahasiswa;
      final halaman = await PembimbingService.logbook(
        status: _statusFilter[_selectedStatus],
        mahasiswaId: _mahasiswaId,
        cari: _searchCtrl.text.trim(),
        tanggal: _selectedDate,
      );
      if (!mounted) return;
      setState(() {
        _dataLogbook = halaman.items.map(PembimbingUi.logbook).toList();
        _meta = halaman.meta;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _confirmLogout() => PembimbingUi.keluar(context);

  List<Map<String, dynamic>> get _filteredLogbook => _dataLogbook ?? [];

  int get _countMenunggu => (_meta['pending'] as num?)?.toInt() ?? 0;
  int get _countDisetujui => (_meta['approved'] as num?)?.toInt() ?? 0;
  int get _countRevisi => (_meta['revision'] as num?)?.toInt() ?? 0;

  void _handleSearchTap() {
    _muat().then((_) {
      if (mounted) {
        PembimbingUi.pesan(
          context,
          'Pencarian dijalankan (${_filteredLogbook.length} data ditemukan)',
        );
      }
    });
  }

  void _bukaModalTinjau(Map<String, dynamic> item) {
    PembimbingLogbookWidgets.showTinjauValidasiModal(
      context: context,
      item: item,
      onSave: (newStatus, newCatatan) async {
        final status = newStatus.contains('Revisi')
            ? 'revision_required'
            : newStatus.contains('Ditolak')
            ? 'rejected'
            : 'approved';
        try {
          final (_, pesan) = await PembimbingService.reviewLogbook(
            item['id'] as int,
            status: status,
            catatan: newCatatan,
          );
          if (mounted) {
            PembimbingUi.pesan(context, '$pesan (${item['nama']})');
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
    final listTampil = _filteredLogbook;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'logbook_pkl',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          PembimbingLogbookWidgets.buildHeader(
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
                  PembimbingLogbookWidgets.buildStatCards(
                    menungguValidasi: _countMenunggu,
                    telahDisetujui: _countDisetujui,
                    perluRevisi: _countRevisi,
                  ),
                  const SizedBox(height: 16),

                  PembimbingLogbookWidgets.buildFilterSection(
                    context: context,
                    selectedMahasiswa: _selectedMahasiswa,
                    listMahasiswa: _listMahasiswa,
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    selectedDate: _selectedDate,
                    searchCtrl: _searchCtrl,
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
                    onDateChanged: (val) {
                      setState(() => _selectedDate = val);
                      _muat();
                    },
                    onSearchTap: _handleSearchTap,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Daftar Laporan Logbook',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F7FA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${listTampil.length} Logbook',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A2B9),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_dataLogbook == null)
                    (_error != null
                        ? PembimbingUi.gagal(_error!, _muat)
                        : PembimbingUi.memuat())
                  else if (listTampil.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Center(
                        child: Text(
                          'Tidak ada laporan logbook yang sesuai dengan filter.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    )
                  else
                    ...listTampil.map((item) {
                      return PembimbingLogbookWidgets.buildLogbookCard(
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
