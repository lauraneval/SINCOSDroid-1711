import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import 'pembimbing_logbook_widgets.dart';

/// Halaman Monitoring & Validasi Logbook Harian untuk Pembimbing Lapangan (Gambar 2).
class PembimbingLogbookPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const PembimbingLogbookPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing Lapangan',
  });

  @override
  State<PembimbingLogbookPage> createState() => _PembimbingLogbookPageState();
}

class _PembimbingLogbookPageState extends State<PembimbingLogbookPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter & Pencarian
  String _selectedMahasiswa = '-- Semua Mahasiswa --';
  String _selectedStatus = '-- Semua Status --';
  DateTime? _selectedDate;
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _listMahasiswa = [
    '-- Semua Mahasiswa --',
    'Rian Pratama (2311102001)',
  ];

  final List<String> _listStatus = [
    '-- Semua Status --',
    'Disetujui',
    'Menunggu Validasi',
    'Perlu Revisi',
  ];

  // Data Logbook Dummy Sesuai Gambar 2 & Gambar 3
  late List<Map<String, dynamic>> _dataLogbook;

  @override
  void initState() {
    super.initState();
    _dataLogbook = [
      {
        'nama': 'Rian Pratama',
        'nim': '2311102001',
        'tanggal': '02 Nov 2026',
        'waktu': '08:00 - 16:00 WIB',
        'tglIso': '2026-11-01',
        'jamDetail': '08:00:00 - 16:00:00 WIB',
        'judul': 'Implementasi Modul Pemantauan Jaringan & Telemetry PLTU',
        'aktivitas':
            'Mempelajari arsitektur database operasional monitoring PLTU dan konfigurasi telemetry sensor suhu boiler.',
        'output': 'Data telemetri berhasil terhubung dengan sistem visualisasi dashboard lokal.',
        'kendala': 'Tidak ada kendala berarti selama kegiatan.',
        'solusi': 'Melakukan koordinasi aktif bersama tim divisi.',
        'rencana': 'Melanjutkan tindak lanjut kegiatan harian sesuai arahan pembimbing.',
        'status': 'Disetujui',
        'catatan': 'Pekerjaan sangat baik dan deskriptif. Pertahankan!',
      },
    ];

    _searchCtrl.addListener(() {
      setState(() {});
    });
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Konfirmasi Keluar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun Pembimbing Lapangan?',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredLogbook {
    final query = _searchCtrl.text.toLowerCase().trim();
    return _dataLogbook.where((item) {
      if (_selectedMahasiswa != '-- Semua Mahasiswa --') {
        if (!item['nama'].toString().contains('Rian Pratama')) return false;
      }
      if (_selectedStatus != '-- Semua Status --') {
        if (!item['status'].toString().contains(_selectedStatus)) return false;
      }
      if (query.isNotEmpty) {
        final j = item['judul'].toString().toLowerCase();
        final a = item['aktivitas'].toString().toLowerCase();
        if (!j.contains(query) && !a.contains(query)) return false;
      }
      return true;
    }).toList();
  }

  int get _countMenunggu => _dataLogbook.where((e) => e['status'].toString().contains('Menunggu')).length;
  int get _countDisetujui => _dataLogbook.where((e) => e['status'].toString().contains('Disetujui')).length;
  int get _countRevisi => _dataLogbook.where((e) => e['status'].toString().contains('Revisi')).length;

  void _handleSearchTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pencarian dijalankan (${_filteredLogbook.length} data ditemukan)'),
        backgroundColor: const Color(0xFF00A2B9),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _bukaModalTinjau(Map<String, dynamic> item) {
    PembimbingLogbookWidgets.showTinjauValidasiModal(
      context: context,
      item: item,
      onSave: (newStatus, newCatatan) {
        setState(() {
          item['status'] = newStatus;
          item['catatan'] = newCatatan;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Keputusan validasi untuk ${item['nama']} berhasil disimpan!'),
            backgroundColor: const Color(0xFF0F9D58),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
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
          // 1. Header PLN & Profil Pembimbing
          PembimbingLogbookWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: widget.nama,
            role: widget.role,
          ),

          // 2. Konten Scrollable
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // 3 Kartu Statistik (Menunggu Validasi 00, Telah Disetujui 01, Perlu Revisi 00)
                PembimbingLogbookWidgets.buildStatCards(
                  menungguValidasi: _countMenunggu,
                  telahDisetujui: _countDisetujui,
                  perluRevisi: _countRevisi,
                ),
                const SizedBox(height: 16),

                // Card Filter & Pencarian
                PembimbingLogbookWidgets.buildFilterSection(
                  context: context,
                  selectedMahasiswa: _selectedMahasiswa,
                  listMahasiswa: _listMahasiswa,
                  selectedStatus: _selectedStatus,
                  listStatus: _listStatus,
                  selectedDate: _selectedDate,
                  searchCtrl: _searchCtrl,
                  onMahasiswaChanged: (val) => setState(() => _selectedMahasiswa = val ?? '-- Semua Mahasiswa --'),
                  onStatusChanged: (val) => setState(() => _selectedStatus = val ?? '-- Semua Status --'),
                  onDateChanged: (val) => setState(() => _selectedDate = val),
                  onSearchTap: _handleSearchTap,
                ),
                const SizedBox(height: 16),

                // Header Hasil Logbook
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
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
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

                // List Logbook
                if (listTampil.isEmpty)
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
                        style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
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
        ],
      ),
    );
  }
}
