import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import 'user_cuti_izin_widgets.dart';

/// ============================================================================
/// FILE: user_cuti_izin_page.dart
/// FOLDER: lib/views/user/cuti_izin/
/// DESKRIPSI:
/// Halaman Pengajuan Cuti & Izin Peserta Magang (Gambar 1, 2, dan 3).
/// ============================================================================

class UserCutiIzinPage extends StatefulWidget {
  final String nama;

  const UserCutiIzinPage({
    super.key,
    this.nama = 'Rian Pratama',
  });

  @override
  State<UserCutiIzinPage> createState() => _UserCutiIzinPageState();
}

class _UserCutiIzinPageState extends State<UserCutiIzinPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedKategori = 'Semua Kategori';
  String _selectedStatus = 'Semua Status';

  final List<String> _listKategori = [
    'Semua Kategori',
    'Cuti Kepentingan Pribadi / Keluarga',
    'Izin Sakit',
    'Izin Kegiatan Akademik',
    'Izin Kegiatan Dinas',
    'Izin Keadaan Darurat',
    'Jenis Izin Lainnya',
  ];

  final List<String> _listStatus = [
    'Semua Status',
    'Menunggu Persetujuan',
    'Disetujui',
    'Ditolak',
  ];

  final List<Map<String, dynamic>> _daftarCuti = [];

  List<Map<String, dynamic>> get _filteredCuti {
    return _daftarCuti.where((item) {
      final query = _searchCtrl.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final alasan = (item['alasan'] as String? ?? '').toLowerCase();
        final jenis = (item['jenis'] as String? ?? '').toLowerCase();
        if (!alasan.contains(query) && !jenis.contains(query)) {
          return false;
        }
      }
      if (_selectedKategori != 'Semua Kategori') {
        final jenis = item['jenis'] as String? ?? '';
        if (!jenis.toLowerCase().contains(_selectedKategori.toLowerCase().split(' ')[0])) {
          return false;
        }
      }
      if (_selectedStatus != 'Semua Status') {
        final status = item['status'] as String? ?? '';
        if (status != _selectedStatus) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _bukaModalPengajuan() {
    UserCutiIzinWidgets.showFormModal(
      context: context,
      onSubmit: (data) {
        setState(() {
          _daftarCuti.insert(0, data);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permohonan cuti / izin berhasil diajukan ke pembimbing.'),
            backgroundColor: Color(0xFF1E293B),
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
    final listTampil = _filteredCuti;

    final int total = _daftarCuti.length;
    final int menunggu = _daftarCuti.where((e) => e['status'] == 'Menunggu Persetujuan').length;
    final int disetujui = _daftarCuti.where((e) => e['status'] == 'Disetujui').length;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'cuti_izin',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserCutiIzinWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: widget.nama,
          ),

          // 2. Konten Scrollable
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header Action Box & Tombol "+ Ajukan Izin Baru" (Gambar 1)
                UserCutiIzinWidgets.buildActionHeader(
                  onAjukan: _bukaModalPengajuan,
                ),
                const SizedBox(height: 14),

                // 3 Kartu Ringkasan (Gambar 1)
                UserCutiIzinWidgets.buildSummaryCards(
                  total: total,
                  menunggu: menunggu,
                  disetujui: disetujui,
                ),
                const SizedBox(height: 14),

                // Filter Section: Cari, Kategori, Status (Gambar 1)
                UserCutiIzinWidgets.buildFilterSection(
                  searchCtrl: _searchCtrl,
                  onSearchChanged: (_) => setState(() {}),
                  selectedKategori: _selectedKategori,
                  listKategori: _listKategori,
                  onKategoriChanged: (val) {
                    if (val != null) setState(() => _selectedKategori = val);
                  },
                  selectedStatus: _selectedStatus,
                  listStatus: _listStatus,
                  onStatusChanged: (val) {
                    if (val != null) setState(() => _selectedStatus = val);
                  },
                ),
                const SizedBox(height: 16),

                // List Data atau Empty State (Gambar 1)
                if (listTampil.isEmpty)
                  UserCutiIzinWidgets.buildEmptyState(
                    onAjukan: _bukaModalPengajuan,
                  )
                else
                  ...listTampil.map(
                    (item) => UserCutiIzinWidgets.buildCutiItemCard(
                      data: item,
                      onDetail: () {},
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
