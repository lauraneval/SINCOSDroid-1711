import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/peserta.dart';
import '../../services/api_client.dart';
import '../../services/pembimbing_service.dart';
import '../../utils/formatters.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'presensi_koreksi_widgets.dart';

/// Attendance monitoring for all students (/admin/absensi) and review of correction
/// requests. As on the web, admins never edit attendance directly; changes go
/// through the participant's correction request.
class PresensiKoreksiPage extends StatefulWidget {
  const PresensiKoreksiPage({super.key});

  @override
  State<PresensiKoreksiPage> createState() => _PresensiKoreksiPageState();
}

class _PresensiKoreksiPageState extends State<PresensiKoreksiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late DateTime _selectedDate;
  String _selectedStatus = 'Semua Status';
  final _searchCtrl = TextEditingController();

  // Display label to API attendance status.
  static const Map<String, List<String>?> _statusFilter = {
    'Semua Status': null,
    'Hadir Tepat': ['present'],
    'Terlambat': ['late'],
    'Izin / Sakit': ['leave', 'sick'],
    'Tidak Hadir': ['absent'],
  };
  List<String> get _listStatus => _statusFilter.keys.toList();

  List<Absensi>? _dataPresensi;
  Map<String, dynamic> _meta = {};
  List<KoreksiAbsensi> _koreksiMenunggu = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    final h = Fmt.nowWib();
    _selectedDate = DateTime(h.year, h.month, h.day);
    _muat();
  }

  Future<void> _muat() async {
    try {
      final hasil = await Future.wait([
        PembimbingService.presensi(tanggal: _selectedDate),
        PembimbingService.koreksi(status: 'submitted'),
      ]);
      if (!mounted) return;
      final presensi = hasil[0] as Halaman<Absensi>;
      setState(() {
        _dataPresensi = presensi.items;
        _meta = presensi.meta;
        _koreksiMenunggu = (hasil[1] as Halaman<KoreksiAbsensi>).items;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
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
      initialDate: _selectedDate,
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
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dataPresensi = null;
      });
      _muat();
    }
  }

  static String _label(String status) => switch (status) {
    'present' => 'Hadir Tepat',
    'late' => 'Terlambat',
    'leave' || 'sick' => 'Izin / Sakit',
    'absent' => 'Tidak Hadir',
    _ => status,
  };

  Map<String, dynamic> _baris(Absensi a) {
    final jam = a.totalMenitKerja;
    return {
      'id': a.id,
      'mahasiswaId': a.pemilik?.id,
      'nim': a.pemilik?.nim ?? '-',
      'nama': a.pemilik?.nama ?? '-',
      'jamMasuk': a.checkInAt != null
          ? '${Fmt.jam(a.checkInAt!)} WIB'
          : '--:--',
      'jamPulang': a.checkOutAt != null
          ? '${Fmt.jam(a.checkOutAt!)} WIB'
          : '--:--',
      'buktiSelfie': a.selfieMasukUrl ?? '-',
      'status': _label(a.status),
      'keterlambatan': a.menitTerlambat > 0 ? '${a.menitTerlambat} menit' : '-',
      'jamKerja': jam > 0 ? '${jam ~/ 60}j ${jam % 60}m' : '-',
      'geofence': a.jarakMasuk != null ? '${a.jarakMasuk!.round()} m' : '-',
      'catatan': (a.catatan ?? '').isEmpty ? a.statusLabel : a.catatan,
    };
  }

  /// The row's "Koreksi" button opens that participant's correction request, if any.
  void _bukaModalKoreksi(Map<String, dynamic> item) {
    final milik = _koreksiMenunggu
        .where((k) => k.pemilik?.id == item['mahasiswaId'])
        .toList();
    if (milik.isEmpty) {
      AdminUi.pesan(
        context,
        'Tidak ada pengajuan koreksi menunggu dari ${item['nama']}. Koreksi presensi diajukan peserta melalui menu Presensi.',
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.edit_calendar_rounded,
                    color: AppColors.adminCyan,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Koreksi Presensi: ${item['nama']}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...milik.map(
                (k) => AdminUi.kartuKoreksi(ctx, k, (setujui) {
                  Navigator.pop(ctx);
                  _reviewKoreksi(k, setujui);
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _reviewKoreksi(KoreksiAbsensi k, bool setujui) async {
    final catatan = await AdminUi.mintaTeks(
      context,
      judul: setujui ? 'Setujui koreksi presensi?' : 'Tolak koreksi presensi?',
      tombol: setujui ? 'Setujui' : 'Tolak',
      warna: setujui ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
    );
    if (catatan == null || !mounted) return;
    if (await AdminUi.jalankan(
      context,
      () => PembimbingService.reviewKoreksi(
        k.id,
        setujui: setujui,
        catatan: catatan,
      ),
    )) {
      _muat();
    }
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    final status = _statusFilter[_selectedStatus];
    return (_dataPresensi ?? [])
        .where((a) => status == null || status.contains(a.status))
        .map(_baris)
        .where(
          (item) =>
              q.isEmpty ||
              item['nama'].toString().toLowerCase().contains(q) ||
              item['nim'].toString().toLowerCase().contains(q),
        )
        .toList();
  }

  int _stat(String kunci) => (_meta[kunci] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final dateStr = Fmt.tanggalPanjang(_selectedDate);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(
        context,
        currentRoute: 'presensi',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Monitoring Presensi (Kehadiran)',
            subtitle:
                'Pantau kehadiran harian dan validasi pengajuan koreksi absensi mahasiswa',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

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
                    PresensiKoreksiWidgets.buildStatCards(
                      hadirTepat: _stat('hadir'),
                      terlambat: _stat('terlambat'),
                      izinSakitCuti: _stat('izin'),
                      totalMahasiswa: _stat('total_mahasiswa'),
                    ),
                    const SizedBox(height: 16),

                    // Correction requests awaiting review.
                    if (_koreksiMenunggu.isNotEmpty) ...[
                      Text(
                        'Pengajuan Koreksi Menunggu Review (${_koreksiMenunggu.length})',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._koreksiMenunggu.map(
                        (k) => AdminUi.kartuKoreksi(
                          context,
                          k,
                          (setujui) => _reviewKoreksi(k, setujui),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    PresensiKoreksiWidgets.buildFilterCard(
                      selectedDate: _selectedDate,
                      selectedStatus: _selectedStatus,
                      listStatus: _listStatus,
                      searchCtrl: _searchCtrl,
                      onPickDate: _pickDate,
                      onStatusChanged: (v) =>
                          setState(() => _selectedStatus = v ?? 'Semua Status'),
                      onApply: () {
                        FocusScope.of(context).unfocus();
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_dataPresensi == null && _error == null)
                      AdminUi.memuat(),
                    if (_error != null && _dataPresensi == null)
                      AdminUi.gagal(_error!, _muat),

                    if (_dataPresensi != null)
                      PresensiKoreksiWidgets.buildDaftarKehadiranCard(
                        context: context,
                        tanggalJudul: dateStr,
                        items: filtered,
                        onKoreksiTap: _bukaModalKoreksi,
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
