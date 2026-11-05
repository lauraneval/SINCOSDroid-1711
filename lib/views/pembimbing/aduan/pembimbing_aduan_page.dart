import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import 'pembimbing_aduan_widgets.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';

/// Halaman Monitoring Aduan & Kendala Lapangan untuk Pembimbing Lapangan (Gambar 5).
class PembimbingAduanPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const PembimbingAduanPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing Lapangan',
  });

  @override
  State<PembimbingAduanPage> createState() => _PembimbingAduanPageState();
}

class _PembimbingAduanPageState extends State<PembimbingAduanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = '-- Semua Status --';
  String _selectedPrioritas = '-- Semua Prioritas --';

  final List<String> _listStatus = [
    '-- Semua Status --',
    'Aduan Baru',
    'Sedang Diproses',
    'Selesai',
  ];

  final List<String> _listPrioritas = [
    '-- Semua Prioritas --',
    'Rendah',
    'Sedang',
    'Tinggi',
    'Urgent',
  ];

  // Default kosong persis seperti di Gambar 5 (00, 00, 00 dan Empty State)
  final List<Map<String, dynamic>> _dataAduan = [];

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

  int get _countAduanBaru => _dataAduan.where((e) => e['status'] == 'Aduan Baru').length;
  int get _countSedangDiproses => _dataAduan.where((e) => e['status'] == 'Sedang Diproses').length;
  int get _countSelesai => _dataAduan.where((e) => e['status'] == 'Selesai').length;

  List<Map<String, dynamic>> get _filteredAduan {
    return _dataAduan.where((item) {
      if (_selectedStatus != '-- Semua Status --') {
        if (!item['status'].toString().contains(_selectedStatus)) return false;
      }
      if (_selectedPrioritas != '-- Semua Prioritas --') {
        if (!item['prioritas'].toString().contains(_selectedPrioritas)) return false;
      }
      return true;
    }).toList();
  }

  // Menambahkan simulasi kendala untuk pengujian
  void _tambahContohAduan() {
    setState(() {
      _dataAduan.add({
        'tiket': 'TKT-2026-001',
        'nama': 'Rian Pratama',
        'nim': '2311102001',
        'kategori': 'Jaringan & Akses VPN',
        'prioritas': 'Tinggi',
        'subjek': 'Akses Dashboard Telemetry Terputus',
        'uraian':
            'Koneksi ke gateway SCADA telemetry di Gedung Turbin mengalami time out saat proses pengambilan log.',
        'status': 'Aduan Baru',
        'waktu': '05 Nov 2026, 09:15 WIB',
        'tanggapan': '',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Contoh laporan kendala ditambahkan untuk simulasi.'),
        backgroundColor: Color(0xFF00A2B9),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _bukaModalTanggapi(Map<String, dynamic> item) {
    PembimbingAduanWidgets.showTanggapiAduanModal(
      context: context,
      item: item,
      onSave: (newStatus, newTanggapan) {
        setState(() {
          item['status'] = newStatus;
          item['tanggapan'] = newTanggapan;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tanggapan untuk tiket ${item['tiket']} berhasil dikirim!'),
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
          // 1. Header PLN & Profil Kang Cihuy
          PembimbingAduanWidgets.buildHeader(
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
                // 3 Kartu Statistik (Aduan Baru 00, Sedang Diproses 00, Selesai 00)
                PembimbingAduanWidgets.buildStatCards(
                  aduanBaru: _countAduanBaru,
                  sedangDiproses: _countSedangDiproses,
                  selesaiDitangani: _countSelesai,
                ),
                const SizedBox(height: 16),

                // Card Filter (Status Aduan, Tingkat Prioritas)
                PembimbingAduanWidgets.buildFilterSection(
                  context: context,
                  selectedStatus: _selectedStatus,
                  listStatus: _listStatus,
                  selectedPrioritas: _selectedPrioritas,
                  listPrioritas: _listPrioritas,
                  onStatusChanged: (val) => setState(() => _selectedStatus = val ?? '-- Semua Status --'),
                  onPrioritasChanged: (val) => setState(() => _selectedPrioritas = val ?? '-- Semua Prioritas --'),
                ),
                const SizedBox(height: 16),

                // Header Bagian Hasil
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
                      TextButton.icon(
                        onPressed: _tambahContohAduan,
                        icon: const Icon(Icons.add, size: 14, color: Color(0xFF00A2B9)),
                        label: const Text(
                          'Simulasi Data',
                          style: TextStyle(fontSize: 12, color: Color(0xFF00A2B9), fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                // Tampilan Empty State Sesuai Gambar 5 atau List Kartu Aduan
                if (listTampil.isEmpty)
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
        ],
      ),
    );
  }
}
