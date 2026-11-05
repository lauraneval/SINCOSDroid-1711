import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import 'user_presensi_widgets.dart';

/// ============================================================================
/// FILE: user_presensi_page.dart
/// FOLDER: lib/views/user/presensi/
/// DESKRIPSI:
/// Halaman Presensi & Kehadiran / Koreksi Peserta Magang (Gambar 1, 2, 3, dan 4).
/// ============================================================================

class UserPresensiPage extends StatefulWidget {
  final String nama;
  final String role;

  const UserPresensiPage({
    super.key,
    this.nama = 'Rian Pratama',
    this.role = 'Peserta Magang',
  });

  @override
  State<UserPresensiPage> createState() => _UserPresensiPageState();
}

class _UserPresensiPageState extends State<UserPresensiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isCheckedIn = false;

  // Filter State (Gambar 1)
  String _selectedStatus = 'Semua Status';
  DateTime? _selectedTanggal;

  final List<String> _statusList = [
    'Semua Status',
    'Hadir',
    'Terlambat',
    'Izin / Sakit',
    'Tanpa Keterangan',
  ];

  // Data Riwayat Presensi (Gambar 1 & 3)
  late List<Map<String, dynamic>> _riwayatPresensi;

  @override
  void initState() {
    super.initState();
    _riwayatPresensi = [
      {
        'id': 'pres_01',
        'tanggal': 'Senin, 02 Nov 2026',
        'jamMasuk': '07:45 WIB',
        'jamPulang': '16:05 WIB',
        'totalJam': '8j 20m',
        'status': 'Hadir',
        'statusMasuk': 'Tepat Waktu',
        'statusPulang': 'Tepat Waktu',
        'lokasi': '📍 -7.6892, 109.1023 (Kantor Utama PLTU Adipala)',
      },
    ];
  }

  List<Map<String, dynamic>> get _filteredRiwayat {
    return _riwayatPresensi.where((item) {
      if (_selectedStatus != 'Semua Status') {
        final itemStatus = item['status'] as String? ?? '';
        if (!itemStatus.toLowerCase().contains(_selectedStatus.toLowerCase())) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _handleCheckIn() {
    setState(() {
      _isCheckedIn = true;
      _riwayatPresensi.insert(0, {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'tanggal': 'Kamis, 05 Nov 2026',
        'jamMasuk': '07:50 WIB',
        'jamPulang': '--:--',
        'totalJam': 'Sedang Berjalan',
        'status': 'Hadir',
        'statusMasuk': 'Tepat Waktu',
        'statusPulang': 'Belum Pulang',
        'lokasi': '📍 -7.6892, 109.1023 (Kantor Utama PLTU Adipala)',
      });
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Check-In Masuk berhasil tercatat pada 07:50 WIB!'),
        backgroundColor: Color(0xFF1E293B),
      ),
    );
  }

  void _handleCheckOut() {
    setState(() {
      _isCheckedIn = false;
      if (_riwayatPresensi.isNotEmpty) {
        _riwayatPresensi.first['jamPulang'] = '16:02 WIB';
        _riwayatPresensi.first['totalJam'] = '8j 12m';
        _riwayatPresensi.first['statusPulang'] = 'Tepat Waktu';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Check-Out Pulang berhasil tercatat pada 16:02 WIB.'),
        backgroundColor: Color(0xFF1E293B),
      ),
    );
  }

  void _bukaModalKoreksi() {
    UserPresensiWidgets.showAjukanKoreksiModal(
      context: context,
      onSubmit: (data) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengajuan koreksi presensi berhasil dikirim ke pembimbing!'),
            backgroundColor: Color(0xFF1E293B),
          ),
        );
      },
    );
  }

  void _bukaModalDetail(Map<String, dynamic> item) {
    UserPresensiWidgets.showDetailPresensiModal(
      context: context,
      data: item,
    );
  }

  void _pilihTanggalFilter() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedTanggal ?? DateTime(2026, 11, 2),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedTanggal = picked;
      });
    }
  }

  void _confirmLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final listData = _filteredRiwayat;

    String? tglText;
    if (_selectedTanggal != null) {
      tglText = '${_selectedTanggal!.day.toString().padLeft(2, '0')}/${_selectedTanggal!.month.toString().padLeft(2, '0')}/${_selectedTanggal!.year}';
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'presensi',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Topbar Header
          UserPresensiWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: widget.nama,
          ),

          // 2. Konten Scrollable
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 4 Kartu Metrik Kehadiran (Gambar 1)
                UserPresensiWidgets.buildMetricCardsGrid(
                  totalHadir: _riwayatPresensi.length,
                  terlambat: 0,
                  izinSakit: 0,
                  tanpaKeterangan: 0,
                ),
                const SizedBox(height: 14),

                // Kartu GPS Radius Check-In / Check-Out
                UserPresensiWidgets.buildGpsStatusCard(
                  isCheckedIn: _isCheckedIn,
                  onCheckIn: _handleCheckIn,
                  onCheckOut: _handleCheckOut,
                ),
                const SizedBox(height: 14),

                // Header Riwayat Presensi & Filter (Gambar 1)
                UserPresensiWidgets.buildRiwayatHeaderSection(
                  onAjukanKoreksi: _bukaModalKoreksi,
                  filterTanggal: tglText,
                  onPickTanggal: _pilihTanggalFilter,
                  selectedStatus: _selectedStatus,
                  statusList: _statusList,
                  onStatusChanged: (val) {
                    if (val != null) setState(() => _selectedStatus = val);
                  },
                ),
                const SizedBox(height: 14),

                // List Data Riwayat Presensi atau Empty State (Gambar 1 & Gambar 4)
                if (listData.isEmpty)
                  UserPresensiWidgets.buildEmptyState()
                else
                  ...listData.map(
                    (item) => UserPresensiWidgets.buildPresensiItemCard(
                      data: item,
                      onDetail: () => _bukaModalDetail(item),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
