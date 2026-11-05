import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../admin/admin_dashboard_page.dart';
import '../admin/admin_kelola_akun_page.dart';
import '../admin/admin_kelola_akun_widgets.dart';
import '../admin/admin_profile_page.dart';
import '../pembimbing/kelola_pembimbing/pembimbing_page.dart';
import 'detail_peserta_page.dart';
import 'edit_peserta_page.dart';
import 'peserta_magang_widgets.dart';
import 'tambah_peserta_page.dart';

class PesertaMagangPage extends StatefulWidget {
  final bool isAdmin;

  const PesertaMagangPage({
    super.key,
    this.isAdmin = false,
  });
  @override
  State<PesertaMagangPage> createState() => _PesertaMagangPageState();
}

class _PesertaMagangPageState extends State<PesertaMagangPage> {
  // Controller Pencarian
  final TextEditingController _searchCtrl = TextEditingController();

  // Filter Kategori Terpilih
  String _selectedFilter = 'Semua Divisi';

  // Indeks Tab Navigasi Bawah (3 = Peserta)
  int _currentNavIndex = 2;

  // Data Dummy Peserta Magang (Sesuai Web)
  final List<Map<String, dynamic>> _daftarPeserta = [
    {
      'nama': 'Siti Nurhaliza',
      'nim': '2311102002',
      'kampus': 'Telkom University',
      'prodi': 'S1 Sistem Informasi',
      'divisi': 'SDM & Umum',
      'pembimbing': 'Budi Santoso, S.T.',
      'nipPembimbing': 'budisantoso',
      'emailPembimbing': 'budi.santoso@pltu.com',
      'periode': '01/10/2026 s/d 31/01/2027',
      'durasi': '123 Hari',
      'status': 'Sedang Magang',
      'akunPortal': 'Aktif',
      'jenisKelamin': 'Perempuan',
      'email': 'siti.nurhaliza@pltu.com',
      'noHp': '081234567802',
      'kontakDarurat': 'Ibu Sri Wahyuni (Orang Tua)',
      'noHpDarurat': '081298765002',
      'passwordAwal': 'mhs123',
      'tglMulai': '2026-10-01',
      'tglSelesai': '2027-01-31',
    },
    {
      'nama': 'Rian Pratama',
      'nim': '2311102001',
      'kampus': 'Telkom University',
      'prodi': 'S1 Informatika',
      'divisi': 'Sistem Informasi',
      'pembimbing': 'Kang Cihuy',
      'nipPembimbing': 'cihuy',
      'emailPembimbing': 'pembimbing@pltu.com',
      'periode': '01/10/2026 s/d 31/01/2027',
      'durasi': '123 Hari',
      'status': 'Sedang Magang',
      'akunPortal': 'Aktif',
      'jenisKelamin': 'Laki-laki',
      'email': 'rian.pratama@pltu.com',
      'noHp': '081234567801',
      'kontakDarurat': 'Bapak Hendra (Orang Tua)',
      'noHpDarurat': '081298765001',
      'passwordAwal': 'mhs123',
      'tglMulai': '2026-10-01',
      'tglSelesai': '2027-01-31',
    },
  ];

  // Fungsi Navigasi ke Detail Peserta
  Future<void> _bukaDetailPeserta(Map<String, dynamic> peserta) async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPesertaPage(peserta: peserta),
      ),
    );

    if (updated != null) {
      setState(() {
        final index = _daftarPeserta.indexWhere((p) => p['nim'] == updated['nim']);
        if (index != -1) {
          _daftarPeserta[index] = updated;
        }
      });
    }
  }

  // Fungsi Navigasi ke Edit Peserta
  Future<void> _bukaEditPeserta(Map<String, dynamic> peserta) async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditPesertaPage(peserta: peserta),
      ),
    );

    if (updated != null) {
      setState(() {
        final index = _daftarPeserta.indexWhere((p) => p['nim'] == updated['nim']);
        if (index != -1) {
          _daftarPeserta[index] = updated;
        }
      });
      _showToast('Data ${updated['nama']} berhasil diperbarui!');
    }
  }

  // Dialog Konfirmasi Hapus Peserta
  void _konfirmasiHapus(Map<String, dynamic> peserta) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Peserta?'),
        content: Text('Apakah Anda yakin ingin menghapus data ${peserta['nama']}? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _daftarPeserta.removeWhere((p) => p['nim'] == peserta['nim']);
              });
              _showToast('Data ${peserta['nama']} berhasil dihapus.');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Dialog Reset Password Mahasiswa (Sesuai Mockup)
  void _bukaResetPassword(Map<String, dynamic> peserta) {
    PesertaMagangWidgets.showResetPasswordDialog(
      context: context,
      peserta: peserta,
      onPasswordSaved: (newPass) {
        setState(() {
          peserta['passwordAwal'] = newPass;
        });
        _showToast('Password untuk ${peserta['nama']} berhasil direset ke: $newPass');
      },
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
    );
  }

  // Filter Data
  List<Map<String, dynamic>> get _filteredPeserta {
    final query = _searchCtrl.text.toLowerCase().trim();
    return _daftarPeserta.where((p) {
      final matchesQuery = query.isEmpty ||
          p['nama'].toString().toLowerCase().contains(query) ||
          p['nim'].toString().toLowerCase().contains(query) ||
          p['divisi'].toString().toLowerCase().contains(query);

      final matchesFilter = _selectedFilter == 'Semua Divisi' ||
          p['divisi'].toString().toLowerCase().contains(_selectedFilter.toLowerCase()) ||
          p['status'].toString().toLowerCase().contains(_selectedFilter.toLowerCase());

      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPeserta;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,

      // AppBar Mobile
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () {
            if (widget.isAdmin) {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, _, _) => const AdminDashboardPage(),
                    transitionDuration: Duration.zero,
                  ),
                );
              }
            } else {
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, _, _) => const AdminKelolaAkunPage(),
                  transitionDuration: Duration.zero,
                ),
              );
            }
          },
        ),
        title: Row(
          children: [
            Image.asset(
              'assets/logo-pln.png',
              height: 24,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Container(
              height: 18,
              width: 1,
              color: const Color(0xFFCBD5E1),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Peserta Magang',
                    style: TextStyle(color: AppColors.textDark, fontSize: 15.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Kelola data mahasiswa (CRUD), penempatan & akun',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Konten Utama
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Kartu Statistik Atas (4 Kartu)
            PesertaMagangWidgets.buildStatCards(),
            const SizedBox(height: 16),

            // 2. Bar Pencarian & Filter Chip
            PesertaMagangWidgets.buildSearchAndFilter(
              controller: _searchCtrl,
              selectedFilter: _selectedFilter,
              onFilterChanged: (filter) => setState(() => _selectedFilter = filter),
            ),
            const SizedBox(height: 18),

            // Judul Bagian Daftar Data
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Data Peserta Magang / PKL',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                Text(
                  '${filtered.length} Mahasiswa',
                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 3. List Card Peserta Magang
            if (filtered.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text('Tidak ada data peserta ditemukan', style: TextStyle(color: AppColors.textGrey)),
                ),
              )
            else
              ...filtered.map((peserta) {
                return PesertaMagangWidgets.buildPesertaCard(
                  peserta: peserta,
                  onDetail: () => _bukaDetailPeserta(peserta),
                  onEdit: () => _bukaEditPeserta(peserta),
                  onDelete: () => _konfirmasiHapus(peserta),
                  onResetPass: () => _bukaResetPassword(peserta),
                );
              }),

            const SizedBox(height: 70), // Ruang aman FAB
          ],
        ),
      ),

      // 4. Tombol Tambah Peserta Baru (Floating Action Button)
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.adminCyan,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TambahPesertaPage()),
          );
        },
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 20),
        label: const Text(
          'Tambah Peserta',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),

      // 5. Bottom Navigation Bar Mobile
      bottomNavigationBar: widget.isAdmin
          ? null
          : AdminKelolaAkunWidgets.buildBottomNavigationBar(
              currentIndex: 2,
              onTap: (index) {
                if (index == 2) return;
                Widget target;
                if (index == 0) {
                  target = const AdminKelolaAkunPage();
                } else if (index == 1) {
                  target = const PembimbingPage();
                } else {
                  target = const AdminProfilePage();
                }
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, _, _) => target,
                    transitionDuration: Duration.zero,
                  ),
                );
              },
            ),
    );
  }
}

