import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../pembimbing_common.dart';
import 'detail_mahasiswa_bimbingan_page.dart';
import 'mahasiswa_bimbingan_widgets.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';

/// Halaman: Daftar Peserta Magang yang Dibimbing (Gambar 2)
/// Menampilkan database mahasiswa bimbingan, pencarian, filter status,
/// rincian institusi, kontak darurat wali, serta tombol aksi cepat.
class MahasiswaBimbinganPage extends StatefulWidget {
  const MahasiswaBimbinganPage({super.key});

  @override
  State<MahasiswaBimbinganPage> createState() => _MahasiswaBimbinganPageState();
}

class _MahasiswaBimbinganPageState extends State<MahasiswaBimbinganPage> {
  // Key untuk Scaffold dan Sidebar Drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Controller untuk Kolom Input Pencarian (Cari Nama atau NIM)
  final TextEditingController _searchController = TextEditingController();

  // Status Magang yang Dipilih untuk Filter
  String _selectedStatus = 'Semua Status Magang';

  // Opsi Dropdown Status Magang (Gambar 2) → nilai status pengajuan di database
  static const Map<String, String?> _statusMagang = {
    'Semua Status Magang': null,
    'Sedang Magang': 'Sedang Magang',
    'Selesai Magang': 'Selesai Magang',
    'Akan Datang': 'Akan Magang',
  };
  List<String> get _listStatus => _statusMagang.keys.toList();

  // Data mahasiswa bimbingan dari API /pembimbing/mahasiswa
  List<Map<String, dynamic>>? _semuaMahasiswa;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Pasang listener agar daftar otomatis ter-filter saat mengetik pencarian
    _searchController.addListener(() {
      setState(() {});
    });
    _muat();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final halaman = await PembimbingService.mahasiswa();
      if (!mounted) return;
      setState(() {
        _semuaMahasiswa = halaman.items.map(PembimbingUi.mahasiswa).toList();
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  // Logika Filter Mahasiswa Berdasarkan Teks Pencarian dan Pilihan Status
  List<Map<String, dynamic>> get _filteredMahasiswa {
    final query = _searchController.text.trim().toLowerCase();
    final statusDipilih = _statusMagang[_selectedStatus];
    return (_semuaMahasiswa ?? []).where((mhs) {
      final nama = (mhs['nama'] ?? '').toLowerCase();
      final nim = (mhs['nim'] ?? '').toLowerCase();
      final cocokQuery = query.isEmpty || nama.contains(query) || nim.contains(query);
      final cocokStatus = statusDipilih == null || mhs['status'] == statusDipilih;
      return cocokQuery && cocokStatus;
    }).toList();
  }

  void _confirmLogout() => PembimbingUi.keluar(context);

  void _bukaDetail(Map<String, dynamic> student, {int tab = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailMahasiswaBimbinganPage(id: student['id'] as int, tabAwal: tab)),
    );
  }

  // Fungsi Tombol Filter Ditekan
  void _handleFilterTap() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Filter diterapkan: $_selectedStatus (${_filteredMahasiswa.length} data ditemukan)',
        ),
        backgroundColor: const Color(0xFF00A2B9),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarTampil = _filteredMahasiswa;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,

      // Sidebar Drawer Menu Pembimbing
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'mahasiswa_bimbingan',
        onLogout: _confirmLogout,
      ),

      body: Column(
        children: [
          // 1. Top Bar / App Bar dengan Logo PLN & Tombol Kembali (Gambar 2)
          MahasiswaBimbinganWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: PembimbingUi.namaAkun,
            role: AuthService.currentUser?.role ?? 'Pembimbing Lapangan',
          ),

          // 2. Konten Utama Daftar Mahasiswa Bimbingan yang Bisa Di-scroll
          Expanded(
            child: RefreshIndicator(
              color: PembimbingUi.utama,
              onRefresh: _muat,
              child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kartu Filter & Pencarian: Database Mahasiswa Bimbingan (Gambar 2)
                  MahasiswaBimbinganWidgets.buildFilterCard(
                    searchController: _searchController,
                    selectedStatus: _selectedStatus,
                    statusList: _listStatus,
                    onStatusChanged: (newVal) {
                      if (newVal != null) {
                        setState(() {
                          _selectedStatus = newVal;
                        });
                      }
                    },
                    onFilterTap: _handleFilterTap,
                  ),
                  const SizedBox(height: 16),

                  // Header Jumlah Data yang Ditampilkan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Total Mahasiswa: ${daftarTampil.length}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty || _selectedStatus != 'Semua Status Magang')
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _selectedStatus = 'Semua Status Magang';
                            });
                          },
                          child: const Text(
                            'Reset Filter',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF00A2B9),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Jika Data Kosong
                  if (_semuaMahasiswa == null)
                    (_error != null ? PembimbingUi.gagal(_error!, _muat) : PembimbingUi.memuat())
                  else if (daftarTampil.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: const [
                          Icon(Icons.search_off_rounded, size: 48, color: Color(0xFF94A3B8)),
                          SizedBox(height: 12),
                          Text(
                            'Mahasiswa tidak ditemukan',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Coba gunakan kata kunci pencarian atau filter status yang berbeda.',
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    // Menampilkan Setiap Mahasiswa dalam Bentuk Kartu Detail (Gambar 2)
                    ...daftarTampil.map((student) {
                      return MahasiswaBimbinganWidgets.buildStudentCard(
                        context: context,
                        student: student,
                        onDetail: () {
                          MahasiswaBimbinganWidgets.showDetailMahasiswaBottomSheet(
                            context,
                            student,
                          );
                        },
                        onPresensi: () => _bukaDetail(student, tab: 0),
                        onLogbook: () => _bukaDetail(student, tab: 1),
                        onPenilaian: () => _bukaDetail(student, tab: 2),
                      );
                    }),

                  const SizedBox(height: 24),
                  // Footer Copyright Sesuai Gambar 1 & 2
                  const Center(
                    child: Text(
                      '© 2026 PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala.',
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }
}
