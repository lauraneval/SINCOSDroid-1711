import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import 'pembimbing_presensi_widgets.dart';

/// Halaman Monitoring Presensi & Validasi untuk Pembimbing Lapangan (Gambar 1).
class PembimbingPresensiPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const PembimbingPresensiPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing Lapangan',
  });

  @override
  State<PembimbingPresensiPage> createState() => _PembimbingPresensiPageState();
}

class _PembimbingPresensiPageState extends State<PembimbingPresensiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter tanggal, mahasiswa, dan status
  DateTime _selectedDate = DateTime(2026, 11, 5);
  String _selectedMahasiswa = 'Semua Bimbingan';
  String _selectedStatus = 'Semua Status';

  final List<String> _listMahasiswa = [
    'Semua Bimbingan',
    'Rian Pratama (2311102001)',
  ];

  final List<String> _listStatus = [
    'Semua Status',
    'Hadir Tepat',
    'Terlambat',
    'Izin / Sakit',
    'Tidak Hadir',
  ];

  // Data Presensi Dummy Sesuai Gambar 1
  final List<Map<String, dynamic>> _dataPresensi = [
    {
      'nama': 'Rian Pratama',
      'nim': '2311102001',
      'tanggal': '02 Nov 2026',
      'jamMasuk': '07:45',
      'jamPulang': '16:05',
      'status': 'Hadir Tepat',
      'jarak': '📍 20m dari area',
      'catatan': 'Hadir tepat waktu di PLTU Adipala.',
    },
  ];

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

  void _handleFilterTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Filter diterapkan: $_selectedStatus | $_selectedMahasiswa',
        ),
        backgroundColor: const Color(0xFF00A2B9),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredData {
    return _dataPresensi.where((item) {
      if (_selectedMahasiswa != 'Semua Bimbingan') {
        if (!item['nama'].toString().contains('Rian Pratama')) return false;
      }
      if (_selectedStatus != 'Semua Status') {
        if (!item['status'].toString().contains(_selectedStatus)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final listTampil = _filteredData;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'presensi_koreksi',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Header PLN & Profil Kang Cihuy
          PembimbingPresensiWidgets.buildHeader(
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
                // 4 Kartu Statistik (Total 01, Hadir 00, Terlambat 00, Izin/Sakit 00)
                PembimbingPresensiWidgets.buildStatCards(
                  totalBimbingan: 1,
                  hadirTepat: 0,
                  terlambat: 0,
                  izinSakit: 0,
                ),
                const SizedBox(height: 16),

                // Card Filter Tanggal, Mahasiswa, Status (Gambar 1)
                PembimbingPresensiWidgets.buildFilterSection(
                  context: context,
                  selectedDate: _selectedDate,
                  selectedMahasiswa: _selectedMahasiswa,
                  listMahasiswa: _listMahasiswa,
                  selectedStatus: _selectedStatus,
                  listStatus: _listStatus,
                  onDateChanged: (val) => setState(() => _selectedDate = val),
                  onMahasiswaChanged: (val) => setState(() => _selectedMahasiswa = val ?? 'Semua Bimbingan'),
                  onStatusChanged: (val) => setState(() => _selectedStatus = val ?? 'Semua Status'),
                  onFilterTap: _handleFilterTap,
                ),
                const SizedBox(height: 16),

                // Bagian Judul Daftar Hasil
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Data Presensi Bimbingan',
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
                        '${listTampil.length} Data',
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

                // List Data Presensi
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
                        'Tidak ada data presensi yang sesuai dengan filter.',
                        style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                      ),
                    ),
                  )
                else
                  ...listTampil.map((item) {
                    return PembimbingPresensiWidgets.buildPresensiCard(
                      context: context,
                      item: item,
                      onTapDetail: () => PembimbingPresensiWidgets.showDetailPresensiModal(context, item),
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
