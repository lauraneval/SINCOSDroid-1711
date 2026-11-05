import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import 'pembimbing_cuti_izin_widgets.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';

/// Halaman Pengajuan Cuti & Izin Bimbingan untuk Pembimbing Lapangan (Gambar 4).
class PembimbingCutiIzinPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const PembimbingCutiIzinPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing Lapangan',
  });

  @override
  State<PembimbingCutiIzinPage> createState() => _PembimbingCutiIzinPageState();
}

class _PembimbingCutiIzinPageState extends State<PembimbingCutiIzinPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedMahasiswa = '-- Semua Mahasiswa --';
  String _selectedStatus = '-- Semua Status --';
  String _selectedJenis = '-- Semua Jenis --';

  final List<String> _listMahasiswa = [
    '-- Semua Mahasiswa --',
    'Rian Pratama (2311102001)',
  ];

  final List<String> _listStatus = [
    '-- Semua Status --',
    'Menunggu Review',
    'Disetujui',
    'Ditolak',
  ];

  final List<String> _listJenis = [
    '-- Semua Jenis --',
    'Izin Sakit',
    'Izin Kuliah / Kampus',
    'Cuti Keperluan Keluarga',
  ];

  // Default kosong persis seperti di Gambar 4 (00, 00, 00 dan Empty State)
  final List<Map<String, dynamic>> _dataCuti = [];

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

  // Menghitung statistik kartu
  int get _countReview => _dataCuti.where((e) => e['status'].toString().contains('Menunggu')).length;
  int get _countDisetujui => _dataCuti.where((e) => e['status'].toString().contains('Disetujui')).length;
  int get _countDitolak => _dataCuti.where((e) => e['status'].toString().contains('Ditolak')).length;

  List<Map<String, dynamic>> get _filteredCuti {
    return _dataCuti.where((item) {
      if (_selectedMahasiswa != '-- Semua Mahasiswa --') {
        if (!item['nama'].toString().contains('Rian Pratama')) return false;
      }
      if (_selectedStatus != '-- Semua Status --') {
        if (!item['status'].toString().contains(_selectedStatus)) return false;
      }
      if (_selectedJenis != '-- Semua Jenis --') {
        if (!item['jenis'].toString().contains(_selectedJenis)) return false;
      }
      return true;
    }).toList();
  }

  // Fungsi menambah contoh permohonan untuk demonstrasi fitur
  void _tambahContohCuti() {
    setState(() {
      _dataCuti.add({
        'nama': 'Rian Pratama',
        'nim': '2311102001',
        'jenis': 'Izin Kuliah / Kampus',
        'periode': '06 Nov 2026 s/d 07 Nov 2026 (2 Hari)',
        'alasan': 'Menghadiri ujian praktikum susulan di kampus Telkom University.',
        'status': 'Menunggu Review',
        'catatan': '',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Contoh permohonan izin ditambahkan untuk pengujian.'),
        backgroundColor: Color(0xFF00A2B9),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _bukaModalTinjau(Map<String, dynamic> item) {
    PembimbingCutiIzinWidgets.showTinjauCutiModal(
      context: context,
      item: item,
      onSave: (newStatus, newCatatan) {
        setState(() {
          item['status'] = newStatus;
          item['catatan'] = newCatatan;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status pengajuan diperbarui menjadi "$newStatus"!'),
            backgroundColor: newStatus == 'Disetujui' ? const Color(0xFF0F9D58) : const Color(0xFFEF4444),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listTampil = _filteredCuti;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'cuti_izin',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Header PLN & Profil Kang Cihuy
          PembimbingCutiIzinWidgets.buildHeader(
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
                // 3 Kartu Statistik (Menunggu 00, Disetujui 00, Ditolak 00)
                PembimbingCutiIzinWidgets.buildStatCards(
                  menungguReview: _countReview,
                  disetujui: _countDisetujui,
                  ditolak: _countDitolak,
                ),
                const SizedBox(height: 16),

                // Card Filter (Pilih Mahasiswa, Status Permohonan, Jenis Izin/Cuti)
                PembimbingCutiIzinWidgets.buildFilterSection(
                  context: context,
                  selectedMahasiswa: _selectedMahasiswa,
                  listMahasiswa: _listMahasiswa,
                  selectedStatus: _selectedStatus,
                  listStatus: _listStatus,
                  selectedJenis: _selectedJenis,
                  listJenis: _listJenis,
                  onMahasiswaChanged: (val) => setState(() => _selectedMahasiswa = val ?? '-- Semua Mahasiswa --'),
                  onStatusChanged: (val) => setState(() => _selectedStatus = val ?? '-- Semua Status --'),
                  onJenisChanged: (val) => setState(() => _selectedJenis = val ?? '-- Semua Jenis --'),
                ),
                const SizedBox(height: 16),

                // Header Bagian Daftar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Daftar Pengajuan Cuti & Izin',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                      TextButton.icon(
                        onPressed: _tambahContohCuti,
                        icon: const Icon(Icons.add, size: 14, color: Color(0xFF00A2B9)),
                        label: const Text(
                          'Simulasi Data',
                          style: TextStyle(fontSize: 12, color: Color(0xFF00A2B9), fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                // Tampilan Empty State Sesuai Gambar 4 atau List Kartu Cuti
                if (listTampil.isEmpty)
                  PembimbingCutiIzinWidgets.buildEmptyState()
                else
                  ...listTampil.map((item) {
                    return PembimbingCutiIzinWidgets.buildCutiCard(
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
