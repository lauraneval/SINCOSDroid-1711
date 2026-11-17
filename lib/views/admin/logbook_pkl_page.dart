import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/peserta.dart';
import '../../services/api_client.dart';
import '../../services/pembimbing_service.dart';
import '../../utils/formatters.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'logbook_pkl_widgets.dart';

/// Pemeriksaan logbook seluruh mahasiswa (API /admin/logbook).
class LogbookPklPage extends StatefulWidget {
  const LogbookPklPage({super.key});

  @override
  State<LogbookPklPage> createState() => _LogbookPklPageState();
}

class _LogbookPklPageState extends State<LogbookPklPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = 'Semua Status';
  DateTime? _selectedDate;
  final _searchCtrl = TextEditingController();

  // Label tampilan → status logbook API
  static const Map<String, String?> _statusFilter = {
    'Semua Status': null,
    'Menunggu Review': 'submitted',
    'Disetujui': 'approved',
    'Perlu Revisi': 'revision_required',
    'Ditolak': 'rejected',
  };
  List<String> get _listStatus => _statusFilter.keys.toList();

  final List<Map<String, dynamic>> _dataLogbook = [];
  Map<String, dynamic> _meta = {};
  bool _memuat = true;
  bool _adaLagi = false;
  int _page = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  static String _label(String status) => switch (status) {
        'submitted' => 'Menunggu Review',
        'approved' => 'Disetujui',
        'revision_required' => 'Perlu Revisi',
        'rejected' => 'Ditolak',
        'draft' => 'Draft',
        _ => status,
      };

  Map<String, dynamic> _baris(Logbook l) => {
        'id': l.id,
        'nim': l.pemilik?.nim ?? '-',
        'nama': l.pemilik?.nama ?? '-',
        'tanggal': l.tanggal != null ? Fmt.tanggalPendek(l.tanggal!) : '-',
        'waktu': l.jamKerja,
        'tanggalIso': l.tanggal != null ? Fmt.tanggalPanjang(l.tanggal!) : '-',
        'judul': l.judul,
        'aktivitas': l.aktivitas,
        'hasil': (l.hasil ?? '').isEmpty ? '-' : l.hasil,
        'kendala': (l.kendala ?? '').isEmpty ? '-' : l.kendala,
        'solusi': (l.solusi ?? '').isEmpty ? '-' : l.solusi,
        'lampiran': l.lampiranNama ?? '-',
        'lampiranUrl': l.lampiranUrl,
        'status': _label(l.status),
        'catatanResmi': l.catatanReview ?? '',
        'komentarTambahan': '',
      };

  Future<void> _muat({bool lanjut = false}) async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final page = lanjut ? _page + 1 : 1;
      final h = await PembimbingService.logbook(
        page: page,
        status: _statusFilter[_selectedStatus],
        tanggal: _selectedDate,
        cari: _searchCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        if (!lanjut) _dataLogbook.clear();
        _dataLogbook.addAll(h.items.map(_baris));
        _meta = h.meta;
        _page = page;
        _adaLagi = h.adaLagi;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _memuat = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmLogout() => AdminUi.keluar(context);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? Fmt.nowWib(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.adminCyan,
              onPrimary: Colors.white,
              onSurface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );
    // Batal memilih = hapus filter tanggal
    setState(() => _selectedDate = picked);
  }

  void _bukaReviewModal(Map<String, dynamic> item) {
    if (item['status'] == 'Draft') {
      AdminUi.pesan(context, 'Logbook masih draft dan belum dikirim peserta.', error: true);
      return;
    }
    LogbookPklWidgets.showReviewModal(
      context: context,
      item: item,
      onSave: (keputusan, catatan, komentar) async {
        final status = keputusan.contains('Revisi')
            ? 'revision_required'
            : keputusan.contains('Tolak')
                ? 'rejected'
                : 'approved';
        final ok = await AdminUi.jalankan(context, () async {
          final (l, msg) = await PembimbingService.reviewLogbook(item['id'] as int, status: status, catatan: catatan, komentar: komentar);
          final i = _dataLogbook.indexWhere((d) => d['id'] == l.id);
          if (i >= 0 && mounted) setState(() => _dataLogbook[i] = _baris(l));
          return msg;
        });
        if (ok) _muat();
      },
    );
  }

  int _stat(String kunci) => (_meta[kunci] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'logbook'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 3)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Pemeriksaan Logbook PKL',
            subtitle: 'Tinjau laporan aktivitas harian mahasiswa magang dan berikan feedback',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          // 2. KONTEN SCROLLABLE
          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: _muat,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 3 SUMMARY STAT CARDS (statistik seluruh logbook)
                    LogbookPklWidgets.buildStatCards(
                      menungguPeninjauan: _stat('pending'),
                      logbookDisetujui: _stat('approved'),
                      perluRevisi: _stat('revision'),
                    ),
                    const SizedBox(height: 16),

                    // FILTER CARD (Status, Tanggal, Cari)
                    LogbookPklWidgets.buildFilterCard(
                      selectedStatus: _selectedStatus,
                      listStatus: _listStatus,
                      selectedDate: _selectedDate,
                      searchCtrl: _searchCtrl,
                      onStatusChanged: (v) => setState(() => _selectedStatus = v ?? 'Semua Status'),
                      onPickDate: _pickDate,
                      onApply: () {
                        FocusScope.of(context).unfocus();
                        _muat();
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_memuat && _dataLogbook.isEmpty) AdminUi.memuat(),
                    if (_error != null && _dataLogbook.isEmpty) AdminUi.gagal(_error!, _muat),

                    // DAFTAR LOGBOOK MAHASISWA CARD (Sesuai Image 3 & Image 4)
                    if (!_memuat || _dataLogbook.isNotEmpty)
                      LogbookPklWidgets.buildDaftarLogbookCard(
                        context: context,
                        items: _dataLogbook,
                        onReviewTap: _bukaReviewModal,
                      ),
                    if (_adaLagi)
                      Center(
                        child: TextButton.icon(
                          onPressed: _memuat ? null : () => _muat(lanjut: true),
                          icon: const Icon(Icons.expand_more, size: 18),
                          label: Text(_memuat ? 'Memuat...' : 'Muat lebih banyak'),
                          style: TextButton.styleFrom(foregroundColor: AppColors.adminCyan),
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
