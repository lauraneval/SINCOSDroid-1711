import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'logbook_pkl_widgets.dart';
import '../login/login_page.dart';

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

  final List<String> _listStatus = [
    'Semua Status',
    'Menunggu Review',
    'Disetujui',
    'Perlu Revisi',
  ];

  // Data Logbook Mahasiswa Dummy (Sesuai Image 3 & Image 4)
  late List<Map<String, dynamic>> _dataLogbook;

  @override
  void initState() {
    super.initState();
    _dataLogbook = [
      {
        'nim': '2311102001',
        'nama': 'Rian Pratama',
        'tanggal': '02/11/2026',
        'waktu': '08:00 - 16:00',
        'tanggalIso': '2026-11-01T17:00:00.000000Z',
        'judul': 'Implementasi Modul Pemantauan Jaringan & Telemetry PLTU',
        'aktivitas': 'Mempelajari arsitektur database operasional monitoring PLTU dan konfigurasi telemetry sensor suhu boiler.',
        'hasil': 'Data telemetri berhasil terhubung dengan sistem visualisasi dashboard lokal.',
        'kendala': 'Tidak ada kendala berarti selama kegiatan.',
        'solusi': 'Melakukan koordinasi aktif bersama tim divisi.',
        'lampiran': '-',
        'status': 'Disetujui',
        'catatanResmi': 'Pekerjaan sangat baik dan deskriptif. Pertahankan!',
        'komentarTambahan': '',
      },
      {
        'nim': '2311102002',
        'nama': 'Siti Nurhaliza',
        'tanggal': '02/11/2026',
        'waktu': '07:45 - 16:05',
        'tanggalIso': '2026-11-01T17:00:00.000000Z',
        'judul': 'Test',
        'aktivitas': 'Cuman sekedar test apapun',
        'hasil': 'Test',
        'kendala': 'Test',
        'solusi': 'Koordinasi dengan pembimbing',
        'lampiran': '-',
        'status': 'Menunggu Review',
        'catatanResmi': '',
        'komentarTambahan': '',
      },
    ];
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun admin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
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
      setState(() => _selectedDate = picked);
    }
  }

  void _bukaReviewModal(Map<String, dynamic> item) {
    LogbookPklWidgets.showReviewModal(
      context: context,
      item: item,
      onSave: (keputusan, catatan, komentar) {
        setState(() {
          if (keputusan.contains('Approved') || keputusan.contains('Setujui')) {
            item['status'] = 'Disetujui';
          } else if (keputusan.contains('Revisi')) {
            item['status'] = 'Perlu Revisi';
          } else {
            item['status'] = 'Ditolak';
          }
          item['catatanResmi'] = catatan;
          item['komentarTambahan'] = komentar;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Review logbook ${item['nama']} berhasil disimpan!'),
            backgroundColor: AppColors.adminCyan,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataLogbook.where((item) {
      final matchesSearch = q.isEmpty ||
          item['nama'].toString().toLowerCase().contains(q) ||
          item['nim'].toString().toLowerCase().contains(q) ||
          item['judul'].toString().toLowerCase().contains(q);
      final matchesStatus = _selectedStatus == 'Semua Status' || item['status'] == _selectedStatus;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    // Hitung statistik
    final menungguCount = _dataLogbook.where((e) => e['status'] == 'Menunggu Review').length;
    final disetujuiCount = _dataLogbook.where((e) => e['status'] == 'Disetujui').length;
    final revisiCount = _dataLogbook.where((e) => e['status'] == 'Perlu Revisi').length;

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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 3 SUMMARY STAT CARDS (Sesuai Image 3)
                  LogbookPklWidgets.buildStatCards(
                    menungguPeninjauan: menungguCount,
                    logbookDisetujui: disetujuiCount,
                    perluRevisi: revisiCount,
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
                    onApply: () => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  // DAFTAR LOGBOOK MAHASISWA CARD (Sesuai Image 3 & Image 4)
                  LogbookPklWidgets.buildDaftarLogbookCard(
                    context: context,
                    items: filtered,
                    onReviewTap: _bukaReviewModal,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
