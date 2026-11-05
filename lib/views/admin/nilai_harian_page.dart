import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'nilai_harian_widgets.dart';
import '../login/login_page.dart';

class NilaiHarianPage extends StatefulWidget {
  const NilaiHarianPage({super.key});

  @override
  State<NilaiHarianPage> createState() => _NilaiHarianPageState();
}

class _NilaiHarianPageState extends State<NilaiHarianPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = 'Semua Status';
  DateTime? _selectedBulan;
  final _searchCtrl = TextEditingController();

  final List<String> _listStatus = [
    'Semua Status',
    'Dipublikasikan',
    'Draf / Belum Publikasi',
  ];

  final List<String> _listMahasiswa = [
    'Rian Pratama - 2311102001 (Telkom University)',
    'Siti Nurhaliza - 2311102002 (Telkom University)',
  ];

  late List<Map<String, dynamic>> _dataNilai;

  @override
  void initState() {
    super.initState();
    _dataNilai = [
      {
        'nama': 'Rian Pratama',
        'nim': '2311102001',
        'tanggal': '03/11/2026',
        'penilai': 'Kang Cihuy',
        'skor': 90.0,
        'status': 'Dipublikasikan',
        'catatan': 'Sangat kompeten dalam konfigurasi telemetry dan jaringan PLTU.',
      },
      {
        'nama': 'Siti Nurhaliza',
        'nim': '2311102002',
        'tanggal': '03/11/2026',
        'penilai': 'Budi Santoso, S.T.',
        'skor': 88.5,
        'status': 'Draf / Belum Publikasi',
        'catatan': 'Disiplin dan aktif dalam penyusunan SOP SDM.',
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

  Future<void> _pickBulan() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBulan ?? DateTime.now(),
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
      setState(() => _selectedBulan = picked);
    }
  }

  void _bukaModalInput() {
    NilaiHarianWidgets.showInputNilaiModal(
      context: context,
      listMahasiswa: _listMahasiswa,
      onSave: (newData) {
        setState(() {
          _dataNilai.insert(0, newData);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Nilai evaluasi ${newData['nama']} berhasil disimpan!'),
            backgroundColor: AppColors.adminCyan,
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataNilai.where((item) {
      final matchesSearch = q.isEmpty ||
          item['nama'].toString().toLowerCase().contains(q) ||
          item['nim'].toString().toLowerCase().contains(q);
      final matchesStatus = _selectedStatus == 'Semua Status' || item['status'] == _selectedStatus;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'nilai_harian'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 2)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Penilaian Akhir Magang',
            subtitle: 'Input nilai evaluasi keseluruhan mahasiswa di akhir masa kontrak PKL',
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
                  // HEADER CARD: ARSIP & INPUT NILAI BARU (Sesuai Image 2)
                  NilaiHarianWidgets.buildHeaderCard(
                    onInputBaruTap: _bukaModalInput,
                  ),
                  const SizedBox(height: 16),

                  // FILTER CARD (Status, Bulan, Cari Mahasiswa)
                  NilaiHarianWidgets.buildFilterCard(
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    selectedBulan: _selectedBulan,
                    searchCtrl: _searchCtrl,
                    onStatusChanged: (v) => setState(() => _selectedStatus = v ?? 'Semua Status'),
                    onPickBulan: _pickBulan,
                    onApply: () => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  // DAFTAR PENILAIAN AKHIR CARD (Sesuai Image 2)
                  NilaiHarianWidgets.buildDaftarNilaiCard(
                    context: context,
                    items: filtered,
                    onInputBaruTap: _bukaModalInput,
                    onDetailTap: (item) {},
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
