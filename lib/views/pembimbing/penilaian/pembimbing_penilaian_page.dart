import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import 'pembimbing_penilaian_widgets.dart';

/// ============================================================================
/// FILE: pembimbing_penilaian_page.dart
/// DESKRIPSI:
/// Halaman utama Menu "Penilaian Akhir Magang" untuk Pembimbing Lapangan
/// (Berdasarkan Gambar 1, Gambar 2, dan Gambar 3).
///
/// PANDUAN UNTUK FRONT-END PEMULA:
/// 1. StatefulWidget digunakan karena data di halaman ini bersifat dinamis
///    (dapat difilter, ditambah nilai baru, diubah/edit, dihapus, dan dipublikasikan).
/// 2. Data dummy awal disiapkan untuk menggambarkan kondisi rekap penilaian.
///    Jika data kosong, halaman otomatis menampilkan Empty State sesuai Gambar 1.
/// 3. Halaman ini terhubung dengan drawer sidebar utama pembimbing.
/// ============================================================================

class PembimbingPenilaianPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const PembimbingPenilaianPage({
    super.key,
    this.nama = 'Kang Cihuy',
    this.email = 'pembimbing@pltu.com',
    this.role = 'Pembimbing Lapangan',
  });

  @override
  State<PembimbingPenilaianPage> createState() => _PembimbingPenilaianPageState();
}

class _PembimbingPenilaianPageState extends State<PembimbingPenilaianPage> {
  // Key Scaffold untuk membuka sidebar Drawer dari tombol Hamburger
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter State
  String _selectedStatus = 'Semua Status';
  DateTime? _selectedMonth;
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _statusList = [
    'Semua Status',
    'Draft',
    'Dipublikasikan',
  ];

  // ===========================================================================
  // DATA DUMMY EVALUASI PENILAIAN AKHIR MAGANG
  // ===========================================================================
  /// Data dummy awal berisi penilaian mahasiswa bimbingan "Rian Pratama".
  /// Pembimbing dapat mengosongkan atau menambah data baru lewat antarmuka.
  late List<Map<String, dynamic>> _allDataPenilaian;

  @override
  void initState() {
    super.initState();
    _allDataPenilaian = [
      {
        'id': 'eval_01',
        'nama': 'Rian Pratama',
        'nim': '2311102001',
        'divisi': 'Sistem Informasi',
        'tglEvaluasi': '2026-11-05',
        'penilai': 'Kang Cihuy',
        'skorAkhir': 88.50,
        'status': 'Draft', // Bisa 'Draft' atau 'Dipublikasikan'
        'nilaiKedisiplinan': 90.0,
        'nilaiTeknis': 85.0,
        'nilaiKomunikasi': 88.0,
        'nilaiKerjaSama': 92.0,
        'nilaiInisiatif': 85.0,
        'nilaiTanggungJawab': 90.0,
        'catatanPeserta':
            'Sangat aktif dalam penyelesaian proyek telemetry, pertahankan kedisiplinan dan komunikasi tim yang baik.',
        'catatanInternal':
            'Mahasiswa memiliki pemahaman cepat terhadap arsitektur database operasional monitoring PLTU.',
      },
    ];
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ===========================================================================
  // FUNGSI FILTER DATA PENILAIAN
  // ===========================================================================
  /// Menyaring data berdasarkan Status Publikasi, Bulan Evaluasi, dan Nama/NIM Mahasiswa
  List<Map<String, dynamic>> get _filteredPenilaian {
    return _allDataPenilaian.where((item) {
      // 1. Filter Status
      if (_selectedStatus != 'Semua Status' && item['status'] != _selectedStatus) {
        return false;
      }

      // 2. Filter Bulan Evaluasi
      if (_selectedMonth != null) {
        final tglStr = item['tglEvaluasi'] as String? ?? '';
        final parts = tglStr.split('-');
        if (parts.length >= 2) {
          final year = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          if (year != _selectedMonth!.year || month != _selectedMonth!.month) {
            return false;
          }
        }
      }

      // 3. Filter Pencarian Teks (Nama atau NIM)
      final query = _searchCtrl.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final nama = (item['nama'] as String? ?? '').toLowerCase();
        final nim = (item['nim'] as String? ?? '').toLowerCase();
        if (!nama.contains(query) && !nim.contains(query)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  bool get _isFiltered =>
      _selectedStatus != 'Semua Status' || _selectedMonth != null || _searchCtrl.text.isNotEmpty;

  void _resetFilter() {
    setState(() {
      _selectedStatus = 'Semua Status';
      _selectedMonth = null;
      _searchCtrl.clear();
    });
  }

  // ===========================================================================
  // DIALOG DAN PICKER
  // ===========================================================================
  Future<void> _pilihBulan() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth ?? DateTime(2026, 11),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      helpText: 'Pilih Bulan Penilaian',
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.adminCyan),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
      });
    }
  }

  // ===========================================================================
  // LOGIKA AKSI: INPUT NILAI BARU, EDIT, HAPUS, & PUBLIKASIKAN
  // ===========================================================================
  /// Membuka Modal Input Nilai Baru (Gambar 2 & 3)
  void _bukaFormInputBaru() {
    PembimbingPenilaianWidgets.showInputModal(
      context: context,
      onSave: (data, publishImmediately) {
        setState(() {
          _allDataPenilaian.insert(0, data);
        });
        _tampilkanSnackBar(
          publishImmediately
              ? 'Penilaian berhasil dipublikasikan ke mahasiswa!'
              : 'Draft penilaian berhasil disimpan.',
        );
      },
    );
  }

  /// Membuka Modal Edit Nilai (Gambar 2 & 3)
  void _bukaFormEdit(Map<String, dynamic> item) {
    PembimbingPenilaianWidgets.showInputModal(
      context: context,
      initialData: item,
      onSave: (updatedData, publishImmediately) {
        setState(() {
          final index = _allDataPenilaian.indexWhere((e) => e['id'] == item['id']);
          if (index != -1) {
            _allDataPenilaian[index] = updatedData;
          }
        });
        _tampilkanSnackBar(
          publishImmediately
              ? 'Penilaian berhasil diperbarui dan dipublikasikan!'
              : 'Perubahan draft berhasil disimpan.',
        );
      },
    );
  }

  /// Publikasikan Nilai yang Masih Berstatus Draft
  void _publikasikanPenilaian(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.send_rounded, color: AppColors.adminCyan, size: 20),
            SizedBox(width: 8),
            Text('Publikasikan Nilai', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin mempublikasikan nilai untuk ${item['nama']} (${item['nim']})? Nilai akan tampil di dashboard mahasiswa.',
          style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                item['status'] = 'Dipublikasikan';
              });
              _tampilkanSnackBar('Nilai ${item['nama']} berhasil dipublikasikan!');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.adminCyan,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Publikasikan'),
          ),
        ],
      ),
    );
  }

  /// Hapus Data Penilaian
  void _hapusPenilaian(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 22),
            SizedBox(width: 8),
            Text('Hapus Penilaian', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin menghapus arsip penilaian ${item['nama']}? Tindakan ini tidak dapat dibatalkan.',
          style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _allDataPenilaian.removeWhere((e) => e['id'] == item['id']);
              });
              _tampilkanSnackBar('Data penilaian berhasil dihapus.');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _tampilkanSnackBar(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // Konfirmasi Logout Pembimbing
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

  @override
  Widget build(BuildContext context) {
    final listTampil = _filteredPenilaian;

    String? bulanText;
    if (_selectedMonth != null) {
      final bulanNama = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember'
      ][_selectedMonth!.month - 1];
      bulanText = '$bulanNama ${_selectedMonth!.year}';
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      // Sidebar Drawer Terintegrasi dengan activeRoute: 'penilaian_magang'
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'penilaian_magang',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Header PLN & Profil Kang Cihuy
          PembimbingPenilaianWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: widget.nama,
            role: widget.role,
          ),

          // 2. Konten Halaman Penilaian (Scrollable)
          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 600));
                setState(() {});
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  // Kartu Arsip Rekap & Tombol Input Nilai Baru (Gambar 1)
                  PembimbingPenilaianWidgets.buildCardRekapHeader(
                    onInputBaru: _bukaFormInputBaru,
                  ),
                  const SizedBox(height: 14),

                  // Section Filter Data (Gambar 1)
                  PembimbingPenilaianWidgets.buildFilterSection(
                    context: context,
                    selectedStatus: _selectedStatus,
                    statusList: _statusList,
                    onStatusChanged: (val) {
                      if (val != null) setState(() => _selectedStatus = val);
                    },
                    selectedMonthText: bulanText,
                    onPickMonth: _pilihBulan,
                    searchCtrl: _searchCtrl,
                    onFilter: () => setState(() {}),
                    onReset: _resetFilter,
                    isFiltered: _isFiltered,
                  ),
                  const SizedBox(height: 16),

                  // Header List / Jumlah Data
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daftar Penilaian (${listTampil.length})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      if (listTampil.isNotEmpty)
                        Text(
                          'Geser opsi',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Kondisi: Jika kosong tampilkan Empty State (Gambar 1), jika ada tampilkan Kartu
                  if (listTampil.isEmpty)
                    PembimbingPenilaianWidgets.buildEmptyState(
                      onInputBaru: _bukaFormInputBaru,
                    )
                  else
                    ...listTampil.map((item) {
                      return PembimbingPenilaianWidgets.buildPenilaianCard(
                        context: context,
                        data: item,
                        onDetail: () {
                          PembimbingPenilaianWidgets.showDetailModal(
                            context: context,
                            data: item,
                          );
                        },
                        onEdit: () => _bukaFormEdit(item),
                        onPublish: () => _publikasikanPenilaian(item),
                        onDelete: () => _hapusPenilaian(item),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
