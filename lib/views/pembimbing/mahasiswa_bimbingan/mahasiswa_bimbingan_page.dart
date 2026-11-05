import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import 'mahasiswa_bimbingan_widgets.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';

/// Halaman: Daftar Peserta Magang yang Dibimbing (Gambar 2)
/// Menampilkan database mahasiswa bimbingan, pencarian, filter status,
/// rincian institusi, kontak darurat wali, serta tombol aksi cepat.
class MahasiswaBimbinganPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const MahasiswaBimbinganPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing Lapangan',
  });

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

  // Opsi Dropdown Status Magang (Gambar 2)
  final List<String> _listStatus = [
    'Semua Status Magang',
    'Sedang Magang',
    'Selesai Magang',
    'Akan Datang',
  ];

  // Data Dummy Mahasiswa Bimbingan (Sesuai Gambar 2: Rian Pratama & Tambahan)
  final List<Map<String, dynamic>> _semuaMahasiswa = [
    {
      'nama': 'Rian Pratama',
      'nim': '2311102001',
      'kampus': 'Telkom University',
      'prodi': 'S1 Informatika',
      'divisi': 'Sistem Informasi',
      'telepon': '081234567801',
      'email': 'rian.pratama@pltu.com',
      'wali': 'Wali (Bapak Joko Pratama (Orang Tua)): 081298765001',
      'periode': '01 Oct 2026 s/d 31 Jan 2027',
      'status': 'Sedang Magang',
    },
    {
      'nama': 'Siti Nurhaliza',
      'nim': '2311102002',
      'kampus': 'Universitas Diponegoro',
      'prodi': 'S1 Teknik Elektro',
      'divisi': 'Pemeliharaan & Enjiniring',
      'telepon': '081234567802',
      'email': 'siti.nurhaliza@pltu.com',
      'wali': 'Wali (Ibu Siti Aminah (Orang Tua)): 081298765002',
      'periode': '01 Oct 2026 s/d 31 Jan 2027',
      'status': 'Sedang Magang',
    },
  ];

  @override
  void initState() {
    super.initState();
    // Pasang listener agar daftar otomatis ter-filter saat mengetik pencarian
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Logika Filter Mahasiswa Berdasarkan Teks Pencarian dan Pilihan Status
  List<Map<String, dynamic>> get _filteredMahasiswa {
    final query = _searchController.text.trim().toLowerCase();
    return _semuaMahasiswa.where((mhs) {
      final nama = (mhs['nama'] ?? '').toLowerCase();
      final nim = (mhs['nim'] ?? '').toLowerCase();
      final cocokQuery = query.isEmpty || nama.contains(query) || nim.contains(query);

      final status = mhs['status'] ?? '';
      final cocokStatus = _selectedStatus == 'Semua Status Magang' || status == _selectedStatus;

      return cocokQuery && cocokStatus;
    }).toList();
  }

  // Fungsi Konfirmasi Logout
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
            nama: widget.nama,
            role: widget.role,
          ),

          // 2. Konten Utama Daftar Mahasiswa Bimbingan yang Bisa Di-scroll
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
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
                  if (daftarTampil.isEmpty)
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
                        onPresensi: () {
                          MahasiswaBimbinganWidgets.showPresensiBottomSheet(
                            context,
                            student,
                          );
                        },
                        onLogbook: () {
                          MahasiswaBimbinganWidgets.showLogbookBottomSheet(
                            context,
                            student,
                          );
                        },
                        onPenilaian: () {
                          MahasiswaBimbinganWidgets.showPenilaianBottomSheet(
                            context,
                            student,
                          );
                        },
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
        ],
      ),
    );
  }
}
