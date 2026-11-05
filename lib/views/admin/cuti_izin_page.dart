import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'cuti_izin_widgets.dart';
import '../login/login_page.dart';

class CutiIzinPage extends StatefulWidget {
  const CutiIzinPage({super.key});

  @override
  State<CutiIzinPage> createState() => _CutiIzinPageState();
}

class _CutiIzinPageState extends State<CutiIzinPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = 'Semua Status';
  String _selectedJenis = 'Semua Jenis';
  final _searchCtrl = TextEditingController();

  final List<String> _listStatus = [
    'Semua Status',
    'Menunggu Persetujuan',
    'Disetujui',
    'Ditolak',
  ];

  final List<String> _listJenis = [
    'Semua Jenis',
    'Izin Sakit',
    'Izin Akademik / Kampus',
    'Cuti Pribadi / Mendesak',
  ];

  // Data Pengajuan Dummy (Sesuai Image 5)
  late List<Map<String, dynamic>> _dataPengajuan;

  @override
  void initState() {
    super.initState();
    _dataPengajuan = [
      {
        'nim': '2311102001',
        'nama': 'Rian Pratama',
        'jenisIzin': 'Izin Akademik / Kampus',
        'periode': '05 Nov 2026 s.d. 06 Nov 2026',
        'durasi': '2 Hari',
        'alasan': 'Mengikuti Ujian Tengah Semester (UTS) di kampus Telkom University.',
        'kontakDarurat': 'Bpk. Bambang Pratama (081298765001)',
        'bukti': 'Surat_Jadwal_UTS.pdf',
        'status': 'Menunggu Persetujuan',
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

  void _bukaModalVerifikasi(Map<String, dynamic> item) {
    final catatanCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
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
                const Icon(Icons.verified_user_outlined, color: AppColors.adminCyan),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Verifikasi Pengajuan: ${item['nama']}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Jenis: ${item['jenisIzin']} · Periode: ${item['periode']}'),
            const SizedBox(height: 4),
            Text('Alasan: ${item['alasan']}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            const SizedBox(height: 14),

            const Text('Catatan Admin (Opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: catatanCtrl,
              maxLines: 2,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Tuliskan catatan verifikasi izin...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() => item['status'] = 'Ditolak');
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Pengajuan ${item['nama']} ditolak.'),
                          backgroundColor: AppColors.dangerRed,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.dangerRed,
                      side: const BorderSide(color: AppColors.dangerRed),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Tolak Izin'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => item['status'] = 'Disetujui');
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Pengajuan ${item['nama']} disetujui & presensi diperbarui.'),
                          backgroundColor: const Color(0xFF10B981),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Setujui Izin'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataPengajuan.where((item) {
      final matchesSearch = q.isEmpty ||
          item['nama'].toString().toLowerCase().contains(q) ||
          item['nim'].toString().toLowerCase().contains(q);
      final matchesStatus = _selectedStatus == 'Semua Status' || item['status'] == _selectedStatus;
      final matchesJenis = _selectedJenis == 'Semua Jenis' || item['jenisIzin'] == _selectedJenis;
      return matchesSearch && matchesStatus && matchesJenis;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    final menungguCount = _dataPengajuan.where((e) => e['status'] == 'Menunggu Persetujuan').length;
    final disetujuiCount = _dataPengajuan.where((e) => e['status'] == 'Disetujui').length;
    final ditolakCount = _dataPengajuan.where((e) => e['status'] == 'Ditolak').length;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'cuti_izin'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 5)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Pengajuan Cuti & Izin Mahasiswa',
            subtitle: 'Verifikasi permohonan izin sakit, akademik, atau cuti pribadi. Izin yang disetujui otomatis memperbarui presensi.',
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
                  // 3 SUMMARY STAT CARDS (Sesuai Image 5)
                  CutiIzinWidgets.buildStatCards(
                    menungguPersetujuan: menungguCount,
                    disetujui: disetujuiCount,
                    ditolak: ditolakCount,
                  ),
                  const SizedBox(height: 16),

                  // FILTER CARD (Status, Jenis, Cari)
                  CutiIzinWidgets.buildFilterCard(
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    selectedJenis: _selectedJenis,
                    listJenis: _listJenis,
                    searchCtrl: _searchCtrl,
                    onStatusChanged: (v) => setState(() => _selectedStatus = v ?? 'Semua Status'),
                    onJenisChanged: (v) => setState(() => _selectedJenis = v ?? 'Semua Jenis'),
                    onApply: () => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  // DAFTAR PENGAJUAN CUTI & IZIN CARD (Sesuai Image 5)
                  CutiIzinWidgets.buildDaftarPengajuanCard(
                    context: context,
                    items: filtered,
                    onAksiTap: _bukaModalVerifikasi,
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
