import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'sertifikat_pkl_widgets.dart';
import '../login/login_page.dart';

class SertifikatPklPage extends StatefulWidget {
  const SertifikatPklPage({super.key});

  @override
  State<SertifikatPklPage> createState() => _SertifikatPklPageState();
}

class _SertifikatPklPageState extends State<SertifikatPklPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter controllers & states (Sesuai Image 1)
  final _searchCtrl = TextEditingController();
  DateTime? _tglMulai;
  DateTime? _tglSelesai;
  String _selectedJurusan = 'Semua Jurusan';
  String _selectedUniversitas = 'Semua Universitas';
  String _selectedDivisi = 'Semua Divisi';
  String _selectedStatus = 'Semua Status';
  String _selectedJenisKelamin = 'Semua';
  String _selectedUrutan = 'Terbaru Ditambahkan';

  final List<String> _listJurusan = [
    'Semua Jurusan',
    'S1 Sistem Informasi',
    'S1 Informatika',
    'Teknik Elektro',
    'Teknik Mesin',
    'Manajemen SDM',
  ];

  final List<String> _listUniversitas = [
    'Semua Universitas',
    'Telkom University',
    'Universitas Diponegoro',
    'Politeknik Negeri Semarang',
    'Universitas Gadjah Mada',
  ];

  final List<String> _listDivisi = [
    'Semua Divisi',
    'SDM & Umum',
    'Sistem Informasi',
    'Pemeliharaan & Enjiniring',
    'Operasi PLTU',
    'K3 & Lingkungan',
  ];

  final List<String> _listStatus = [
    'Semua Status',
    'Sedang Magang',
    'Selesai',
  ];

  final List<String> _listJenisKelamin = [
    'Semua',
    'Laki-laki',
    'Perempuan',
  ];

  final List<String> _listUrutan = [
    'Terbaru Ditambahkan',
    'Nama (A-Z)',
    'NIM',
  ];

  // Data Sertifikat Mahasiswa Dummy (Sesuai Data PKL PLTU)
  late List<Map<String, dynamic>> _dataSertifikat;

  @override
  void initState() {
    super.initState();
    _dataSertifikat = [
      {
        'nim': '2311102001',
        'nama': 'Rian Pratama',
        'universitas': 'Telkom University',
        'jurusan': 'S1 Informatika',
        'divisi': 'Sistem Informasi',
        'statusMagang': 'Sedang Magang',
        'idCard': 'Terverifikasi',
        'fileLaporan': 'Laporan_PKL_Rian_Pratama.pdf',
        'sertifikatReady': false,
        'jenisKelamin': 'Laki-laki',
      },
      {
        'nim': '2311102002',
        'nama': 'Siti Nurhaliza',
        'universitas': 'Telkom University',
        'jurusan': 'S1 Sistem Informasi',
        'divisi': 'SDM & Umum',
        'statusMagang': 'Sedang Magang',
        'idCard': 'Terverifikasi',
        'fileLaporan': 'Laporan_PKL_Siti_Nurhaliza.pdf',
        'sertifikatReady': false,
        'jenisKelamin': 'Perempuan',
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

  Future<void> _pickDate({required bool isMulai}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
        if (isMulai) {
          _tglMulai = picked;
        } else {
          _tglSelesai = picked;
        }
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _searchCtrl.clear();
      _tglMulai = null;
      _tglSelesai = null;
      _selectedJurusan = 'Semua Jurusan';
      _selectedUniversitas = 'Semua Universitas';
      _selectedDivisi = 'Semua Divisi';
      _selectedStatus = 'Semua Status';
      _selectedJenisKelamin = 'Semua';
      _selectedUrutan = 'Terbaru Ditambahkan';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter sertifikat berhasil di-reset'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataSertifikat.where((item) {
      final matchesSearch = q.isEmpty ||
          item['nama'].toString().toLowerCase().contains(q) ||
          item['nim'].toString().toLowerCase().contains(q) ||
          item['universitas'].toString().toLowerCase().contains(q);
      final matchesJurusan = _selectedJurusan == 'Semua Jurusan' || item['jurusan'] == _selectedJurusan;
      final matchesUniv = _selectedUniversitas == 'Semua Universitas' || item['universitas'] == _selectedUniversitas;
      final matchesDivisi = _selectedDivisi == 'Semua Divisi' || item['divisi'] == _selectedDivisi;
      final matchesStatus = _selectedStatus == 'Semua Status' || item['statusMagang'] == _selectedStatus;
      final matchesJk = _selectedJenisKelamin == 'Semua' || item['jenisKelamin'] == _selectedJenisKelamin;

      return matchesSearch && matchesJurusan && matchesUniv && matchesDivisi && matchesStatus && matchesJk;
    }).toList();
  }

  void _handleDownload(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.workspace_premium_rounded, color: AppColors.adminCyan),
            SizedBox(width: 8),
            Text('Sertifikat PKL'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mahasiswa: ${item['nama']}'),
            Text('NIM: ${item['nim']}'),
            const SizedBox(height: 10),
            Text(
              item['statusMagang'] == 'Selesai'
                  ? 'Sertifikat telah diterbitkan dan siap diunduh dalam format PDF resmi PLN.'
                  : 'Mahasiswa masih berstatus Sedang Magang. Sertifikat resmi akan diterbitkan setelah masa PKL selesai dan verifikasi laporan final disetujui.',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Mengunduh Sertifikat ${item['nama']}...'),
                  backgroundColor: AppColors.adminCyan,
                ),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text('Unduh PDF'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.adminCyan),
          ),
        ],
      ),
    );
  }

  void _handleViewLaporan(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.description_outlined, color: AppColors.adminCyan),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Laporan Akhir PKL: ${item['nama']}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('File: ${item['fileLaporan']}'),
            Text('Divisi: ${item['divisi']}'),
            Text('ID Card PKL: ${item['idCard']}'),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Membuka file ${item['fileLaporan']}...')),
                  );
                },
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('Lihat Dokumen Laporan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.adminCyan,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'sertifikat'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 1)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Sertifikat Mahasiswa',
            subtitle: 'Kelola laporan, verifikasi ID Card, dan penerbitan sertifikat PKL',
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
                  // CARD 1: FILTER SERTIFIKAT
                  SertifikatPklWidgets.buildFilterCard(
                    searchCtrl: _searchCtrl,
                    tglMulai: _tglMulai,
                    tglSelesai: _tglSelesai,
                    selectedJurusan: _selectedJurusan,
                    selectedUniversitas: _selectedUniversitas,
                    selectedDivisi: _selectedDivisi,
                    selectedStatus: _selectedStatus,
                    selectedJenisKelamin: _selectedJenisKelamin,
                    selectedUrutan: _selectedUrutan,
                    listJurusan: _listJurusan,
                    listUniversitas: _listUniversitas,
                    listDivisi: _listDivisi,
                    listStatus: _listStatus,
                    listJenisKelamin: _listJenisKelamin,
                    listUrutan: _listUrutan,
                    onPickMulai: () => _pickDate(isMulai: true),
                    onPickSelesai: () => _pickDate(isMulai: false),
                    onJurusanChanged: (v) => setState(() => _selectedJurusan = v ?? 'Semua Jurusan'),
                    onUniversitasChanged: (v) => setState(() => _selectedUniversitas = v ?? 'Semua Universitas'),
                    onDivisiChanged: (v) => setState(() => _selectedDivisi = v ?? 'Semua Divisi'),
                    onStatusChanged: (v) => setState(() => _selectedStatus = v ?? 'Semua Status'),
                    onJkChanged: (v) => setState(() => _selectedJenisKelamin = v ?? 'Semua'),
                    onUrutanChanged: (v) => setState(() => _selectedUrutan = v ?? 'Terbaru Ditambahkan'),
                    onReset: _resetFilter,
                    onApply: () => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  // CARD 2: TABEL / LIST DATA SERTIFIKAT MAHASISWA
                  SertifikatPklWidgets.buildDataCard(
                    context: context,
                    items: filtered,
                    onDownload: _handleDownload,
                    onViewLaporan: _handleViewLaporan,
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
