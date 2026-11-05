import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'presensi_koreksi_widgets.dart';
import '../login/login_page.dart';

class PresensiKoreksiPage extends StatefulWidget {
  const PresensiKoreksiPage({super.key});

  @override
  State<PresensiKoreksiPage> createState() => _PresensiKoreksiPageState();
}

class _PresensiKoreksiPageState extends State<PresensiKoreksiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  DateTime _selectedDate = DateTime(2026, 11, 4);
  String _selectedStatus = 'Semua Status';
  final _searchCtrl = TextEditingController();

  final List<String> _listStatus = [
    'Semua Status',
    'Hadir Tepat',
    'Terlambat',
    'Izin / Sakit',
    'Tidak Hadir',
  ];

  // Data Presensi Dummy (Sesuai Image 2)
  late List<Map<String, dynamic>> _dataPresensi;

  @override
  void initState() {
    super.initState();
    _dataPresensi = [
      {
        'nim': '2311102001',
        'nama': 'Rian Pratama',
        'jamMasuk': '07:45 WIB',
        'jamPulang': '16:05 WIB',
        'buktiSelfie': '-',
        'status': 'Hadir Tepat',
        'keterlambatan': '-',
        'jamKerja': '8j 15m',
        'geofence': '20 m',
        'catatan': 'Hadir tepat waktu di PLTU Adipala.',
      },
      {
        'nim': '2311102002',
        'nama': 'Siti Nurhaliza',
        'jamMasuk': '07:45 WIB',
        'jamPulang': '16:05 WIB',
        'buktiSelfie': '-',
        'status': 'Hadir Tepat',
        'keterlambatan': '-',
        'jamKerja': '8j 15m',
        'geofence': '20 m',
        'catatan': 'Hadir tepat waktu di PLTU Adipala.',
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
      initialDate: _selectedDate,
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

  void _bukaModalKoreksi(Map<String, dynamic> item) {
    String statusKoreksi = item['status'] ?? 'Hadir Tepat';
    final catatanCtrl = TextEditingController(text: item['catatan'] ?? '');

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
                  const Icon(Icons.edit_calendar_rounded, color: AppColors.adminCyan),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Koreksi Presensi: ${item['nama']}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'NIM: ${item['nim']} · Jam Masuk: ${item['jamMasuk']}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 14),

              const Text(
                'Pilih Status Baru',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: statusKoreksi,
                isExpanded: true,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(),
                ),
                items: ['Hadir Tepat', 'Terlambat', 'Izin / Sakit', 'Tidak Hadir']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setModalState(() => statusKoreksi = val);
                },
              ),
              const SizedBox(height: 12),

              const Text(
                'Alasan / Catatan Koreksi',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: catatanCtrl,
                maxLines: 2,
                style: const TextStyle(fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Tuliskan catatan alasan penyesuaian...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      item['status'] = statusKoreksi;
                      item['catatan'] = catatanCtrl.text.trim();
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Presensi ${item['nama']} berhasil dikoreksi!'),
                        backgroundColor: AppColors.adminCyan,
                      ),
                    );
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Simpan Koreksi'),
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
    return _dataPresensi.where((item) {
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
    final dateStr = '${_selectedDate.day.toString().padLeft(2, '0')} November ${_selectedDate.year}';

    // Statistik
    final hadirTepatCount = _dataPresensi.where((e) => e['status'] == 'Hadir Tepat').length;
    final terlambatCount = _dataPresensi.where((e) => e['status'] == 'Terlambat').length;
    final izinCount = _dataPresensi.where((e) => e['status'] == 'Izin / Sakit').length;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'presensi'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 2)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Monitoring Presensi & Koreksi',
            subtitle: 'Pantau kehadiran harian dan validasi pengajuan koreksi absensi mahasiswa',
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
                  // 4 SUMMARY STAT CARDS (Sesuai Image 2)
                  PresensiKoreksiWidgets.buildStatCards(
                    hadirTepat: hadirTepatCount,
                    terlambat: terlambatCount,
                    izinSakitCuti: izinCount,
                    totalMahasiswa: _dataPresensi.length,
                  ),
                  const SizedBox(height: 16),

                  // FILTER CARD (Tanggal, Status, Cari)
                  PresensiKoreksiWidgets.buildFilterCard(
                    selectedDate: _selectedDate,
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    searchCtrl: _searchCtrl,
                    onPickDate: _pickDate,
                    onStatusChanged: (v) => setState(() => _selectedStatus = v ?? 'Semua Status'),
                    onApply: () => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  // DAFTAR KEHADIRAN (Sesuai Image 2)
                  PresensiKoreksiWidgets.buildDaftarKehadiranCard(
                    context: context,
                    tanggalJudul: dateStr,
                    items: filtered,
                    onKoreksiTap: _bukaModalKoreksi,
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
