import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import 'user_logbook_widgets.dart';

/// ============================================================================
/// FILE: user_logbook_page.dart
/// FOLDER: lib/views/user/logbook/
/// DESKRIPSI:
/// Halaman Logbook Kegiatan Harian Peserta Magang (Gambar 5 sampai 11).
/// Mendukung filter tab kategori (Semua, Draft, Menunggu Review, Perlu Revisi, Disetujui),
/// empty state untuk kategori kosong, dan input logbook modal.
/// ============================================================================

class UserLogbookPage extends StatefulWidget {
  final String nama;

  const UserLogbookPage({
    super.key,
    this.nama = 'Rian Pratama',
  });

  @override
  State<UserLogbookPage> createState() => _UserLogbookPageState();
}

class _UserLogbookPageState extends State<UserLogbookPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter Tabs (Gambar 5 - 9)
  String _activeTab = 'Disetujui';
  final List<String> _tabs = [
    'Semua Logbook',
    'Draft',
    'Menunggu Review',
    'Perlu Revisi',
    'Disetujui',
  ];

  // Data Logbook Dummy Sesuai Gambar 9
  late List<Map<String, dynamic>> _daftarLogbook;

  @override
  void initState() {
    super.initState();
    _daftarLogbook = [
      {
        'id': 'log_01',
        'tanggal': 'Senin, 02 November 2026',
        'waktu': '08:00 - 16:00 WIB',
        'judul': 'Implementasi Modul Pemantauan Jaringan & Telemetry PLTU',
        'aktivitas':
            'Mempelajari arsitektur database operasional monitoring PLTU dan konfigurasi telemetry sensor suhu boiler.',
        'hasil': 'Data telemetri berhasil terhubung dengan sistem visualisasi dashboard lokal.',
        'kendala':
            'Tidak ada kendala berarti selama kegiatan. • Melakukan koordinasi aktif bersama tim divisi.',
        'catatanPembimbing': 'Pekerjaan sangat baik dan deskriptif. Pertahankan!',
        'status': 'Disetujui Pembimbing',
      },
    ];
  }

  List<Map<String, dynamic>> get _filteredLogbook {
    if (_activeTab == 'Semua Logbook') {
      return _daftarLogbook;
    }
    return _daftarLogbook.where((item) {
      final status = (item['status'] as String? ?? '').toLowerCase();
      if (_activeTab == 'Disetujui') {
        return status.contains('disetujui');
      } else if (_activeTab == 'Draft') {
        return status.contains('draft');
      } else if (_activeTab == 'Menunggu Review') {
        return status.contains('menunggu');
      } else if (_activeTab == 'Perlu Revisi') {
        return status.contains('revisi');
      }
      return true;
    }).toList();
  }

  void _bukaModalInput() {
    UserLogbookWidgets.showIsiLogbookModal(
      context: context,
      onSubmit: (data, isDraft) {
        setState(() {
          _daftarLogbook.insert(0, data);
          _activeTab = isDraft ? 'Draft' : 'Menunggu Review';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isDraft
                ? 'Logbook berhasil disimpan sebagai Draft.'
                : 'Logbook berhasil dikirim dan menunggu review pembimbing!'),
            backgroundColor: const Color(0xFF1E293B),
          ),
        );
      },
    );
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
    final listTampil = _filteredLogbook;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'logbook',
        onLogout: _confirmLogout,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaModalInput,
        backgroundColor: AppColors.userLimeAccent,
        foregroundColor: const Color(0xFF181B20),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Buat Logbook Baru', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // 1. Topbar Header
          UserLogbookWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: widget.nama,
          ),

          // 2. Konten Scrollable
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              children: [
                // Header Action Box & Tombol Buat Logbook (Gambar 5 - 9)
                UserLogbookWidgets.buildActionHeader(
                  onBuatLogbook: _bukaModalInput,
                ),
                const SizedBox(height: 14),

                // Filter Tabs: Semua Logbook, Draft, Menunggu Review, Perlu Revisi, Disetujui (Gambar 5 - 9)
                UserLogbookWidgets.buildFilterTabs(
                  activeTab: _activeTab,
                  tabs: _tabs,
                  onTabChanged: (tab) {
                    setState(() {
                      _activeTab = tab;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Kondisi: Jika kosong tampilkan Empty State (Gambar 5-8), jika ada tampilkan Detail Card (Gambar 9)
                if (listTampil.isEmpty)
                  UserLogbookWidgets.buildEmptyState(
                    onBuatLogbook: _bukaModalInput,
                  )
                else
                  ...listTampil.map(
                    (item) => UserLogbookWidgets.buildLogbookDetailCard(
                      data: item,
                      onTapDetail: () {},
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
