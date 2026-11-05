import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'aduan_masalah_widgets.dart';
import '../login/login_page.dart';

class AduanMasalahPage extends StatefulWidget {
  const AduanMasalahPage({super.key});

  @override
  State<AduanMasalahPage> createState() => _AduanMasalahPageState();
}

class _AduanMasalahPageState extends State<AduanMasalahPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = 'Semua Status';
  String _selectedPrioritas = 'Semua Prioritas';
  final _searchCtrl = TextEditingController();

  final List<String> _listStatus = [
    'Semua Status',
    'Baru',
    'Sedang Ditangani',
    'Selesai',
  ];

  final List<String> _listPrioritas = [
    'Semua Prioritas',
    'Tinggi',
    'Sedang',
    'Rendah',
  ];

  late List<Map<String, dynamic>> _dataAduan;

  @override
  void initState() {
    super.initState();
    _dataAduan = [
      {
        'noAduan': 'ADU-2026-001',
        'nim': '2311102001',
        'nama': 'Rian Pratama',
        'kategori': 'Kendala Teknis',
        'prioritas': 'Tinggi',
        'judul': 'Akses VPN & Database Telemetry PLTU Terputus',
        'deskripsi': 'Tidak dapat melakukan query pada server telemetri pemantauan turbin uap saat pengujian data log.',
        'bukti': 'Screenshot_Error_VPN.png',
        'status': 'Sedang Ditangani',
        'tanggapan': 'Tim IT Helpdesk sedang melakukan reset konfigurasi IP whitelist.',
      },
      {
        'nim': '2311102002',
        'nama': 'Siti Nurhaliza',
        'kategori': 'Administrasi & K3',
        'prioritas': 'Sedang',
        'judul': 'Penggantian Safety Helmet & ID Card Baru',
        'deskripsi': 'Helm keselamatan kerja mengalami keretakan pada strap pengikat dan tali ID Card rusak.',
        'bukti': 'Foto_Helm_Rusak.jpg',
        'status': 'Baru',
        'tanggapan': '',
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

  void _bukaModalTindakLanjut(Map<String, dynamic> item) {
    String currentStatus = item['status'] ?? 'Baru';
    final tanggapanCtrl = TextEditingController(text: item['tanggapan'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.handyman_outlined, color: AppColors.adminCyan),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tindak Lanjut: ${item['noAduan']}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Pelapor: ${item['nama']} (${item['nim']}) · Kategori: ${item['kategori']}'),
              const SizedBox(height: 4),
              Text('Judul: ${item['judul']}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),

              const Text('Status Penanganan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: currentStatus,
                isExpanded: true,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(),
                ),
                items: ['Baru', 'Sedang Ditangani', 'Selesai']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setModalState(() => currentStatus = val);
                },
              ),
              const SizedBox(height: 12),

              const Text('Tanggapan Resmi / Catatan Solusi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: tanggapanCtrl,
                maxLines: 3,
                style: const TextStyle(fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Tuliskan tindakan perbaikan atau tindak lanjut yang telah dilakukan...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      item['status'] = currentStatus;
                      item['tanggapan'] = tanggapanCtrl.text.trim();
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Aduan ${item['noAduan']} berhasil diperbarui!'),
                        backgroundColor: AppColors.adminCyan,
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Simpan Tindak Lanjut'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminCyan,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataAduan.where((item) {
      final matchesSearch = q.isEmpty ||
          item['noAduan'].toString().toLowerCase().contains(q) ||
          item['judul'].toString().toLowerCase().contains(q) ||
          item['nama'].toString().toLowerCase().contains(q);
      final matchesStatus = _selectedStatus == 'Semua Status' || item['status'] == _selectedStatus;
      final matchesPrioritas = _selectedPrioritas == 'Semua Prioritas' || item['prioritas'] == _selectedPrioritas;
      return matchesSearch && matchesStatus && matchesPrioritas;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    final baruCount = _dataAduan.where((e) => e['status'] == 'Baru').length;
    final sedangCount = _dataAduan.where((e) => e['status'] == 'Sedang Ditangani').length;
    final selesaiCount = _dataAduan.where((e) => e['status'] == 'Selesai').length;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'aduan'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 1)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Penanganan Aduan Masalah',
            subtitle: 'Tindak lanjuti kendala teknis, lingkungan kerja, K3, dan administrasi dari peserta',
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
                  // 3 SUMMARY STAT CARDS (Sesuai Image 1)
                  AduanMasalahWidgets.buildStatCards(
                    aduanBaru: baruCount,
                    sedangDitangani: sedangCount,
                    aduanSelesai: selesaiCount,
                  ),
                  const SizedBox(height: 16),

                  // FILTER CARD (Status, Prioritas, Cari)
                  AduanMasalahWidgets.buildFilterCard(
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    selectedPrioritas: _selectedPrioritas,
                    listPrioritas: _listPrioritas,
                    searchCtrl: _searchCtrl,
                    onStatusChanged: (v) => setState(() => _selectedStatus = v ?? 'Semua Status'),
                    onPrioritasChanged: (v) => setState(() => _selectedPrioritas = v ?? 'Semua Prioritas'),
                    onApply: () => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  // DAFTAR LAPORAN ADUAN CARD (Sesuai Image 1)
                  AduanMasalahWidgets.buildDaftarAduanCard(
                    context: context,
                    items: filtered,
                    onTindakLanjutTap: _bukaModalTindakLanjut,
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
