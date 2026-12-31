import 'package:flutter/material.dart';
import '../admin/admin_dashboard_widgets.dart';
import '../common/app_header_bar.dart';
import '../../constants/app_colors.dart';
import '../admin/admin_dashboard_page.dart';
import '../admin/admin_kelola_akun_page.dart';
import '../admin/admin_kelola_akun_widgets.dart';
import 'detail_peserta_page.dart';
import 'edit_peserta_page.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import '../admin/admin_common.dart';
import 'peserta_magang_widgets.dart';
import 'tambah_peserta_page.dart';

class PesertaMagangPage extends StatefulWidget {
  final bool isAdmin;

  const PesertaMagangPage({super.key, this.isAdmin = false});
  @override
  State<PesertaMagangPage> createState() => _PesertaMagangPageState();
}

class _PesertaMagangPageState extends State<PesertaMagangPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  String _selectedFilter = 'Semua Divisi';

  // Participants from /superadmin/peserta.
  final List<Map<String, dynamic>> _daftarPeserta = [];
  Map<String, dynamic> _meta = {};
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() {}));
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final semua = <PesertaSA>[];
      Map<String, dynamic> meta = {};
      var page = 1;
      while (true) {
        final h = await SuperAdminService.peserta(page: page);
        semua.addAll(h.items);
        meta = h.meta;
        if (!h.adaLagi || page >= 20) break;
        page++;
      }
      if (!mounted) return;
      setState(() {
        _daftarPeserta
          ..clear()
          ..addAll(semua.map(AdminUi.mapPeserta));
        _meta = meta;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _memuat = false;
      });
    }
  }

  int _stat(String k) => (_meta[k] as num?)?.toInt() ?? 0;

  /// Filter chips: divisions (from the data), 'Aktif' for active interns, and
  /// 'Belum Ada Akun' for participants without a portal account.
  List<String> get _filters => [
    'Semua Divisi',
    ...{
      for (final p in _daftarPeserta)
        if (p['divisi'] != '-') p['divisi'] as String,
    },
    'Aktif',
    'Belum Ada Akun',
  ];

  Future<void> _bukaDetailPeserta(Map<String, dynamic> peserta) async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => DetailPesertaPage(peserta: peserta)),
    );

    if (updated != null || mounted) _muat();
  }

  Future<void> _bukaEditPeserta(Map<String, dynamic> peserta) async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => EditPesertaPage(peserta: peserta)),
    );

    if (updated != null) _muat();
  }

  void _konfirmasiHapus(Map<String, dynamic> peserta) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Peserta?'),
        content: Text(
          'Seluruh arsip ${peserta['nama']} akan TERHAPUS PERMANEN: pengajuan, akun, presensi, logbook, ketidakhadiran, aduan, nilai, dan berkas. '
          'Riwayat ini tidak akan muncul lagi di rekap/statistik.\n\n'
          'Peserta yang sudah selesai magang otomatis berstatus Alumni dan arsipnya tetap tersimpan — tidak perlu dihapus. '
          'Jika hanya salah input, gunakan Edit. Hapus hanya untuk data yang benar-benar keliru/ganda.',
          style: const TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (await AdminUi.jalankan(
                context,
                () => SuperAdminService.hapusPeserta(peserta['id'] as int),
              )) {
                _muat();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
            ),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _bukaResetPassword(Map<String, dynamic> peserta) async {
    // No portal account yet: create one (default password mhs123, as on the web).
    if (peserta['punyaAkun'] != true) {
      final ok = await AdminUi.konfirmasi(
        context,
        judul: 'Buat Akun Portal?',
        isi:
            '${peserta['nama']} belum memiliki akun portal. Buat akun dengan username NIM dan password awal mhs123?',
        tombol: 'Buat Akun',
        warna: AppColors.adminCyan,
      );
      if (!ok || !mounted) return;
      if (await AdminUi.jalankan(
        context,
        () => SuperAdminService.buatAkunPeserta(peserta['id'] as int),
      )) {
        _muat();
      }
      return;
    }
    PesertaMagangWidgets.showResetPasswordDialog(
      context: context,
      peserta: peserta,
      onPasswordSaved: (newPass) async {
        if (newPass.length < 6) {
          AdminUi.pesan(context, 'Password minimal 6 karakter.', error: true);
          return;
        }
        await AdminUi.jalankan(
          context,
          () => SuperAdminService.resetPasswordPeserta(
            peserta['id'] as int,
            password: newPass,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredPeserta {
    final query = _searchCtrl.text.toLowerCase().trim();
    return _daftarPeserta.where((p) {
      final matchesQuery =
          query.isEmpty ||
          p['nama'].toString().toLowerCase().contains(query) ||
          p['nim'].toString().toLowerCase().contains(query) ||
          p['divisi'].toString().toLowerCase().contains(query);

      final matchesFilter = switch (_selectedFilter) {
        'Semua Divisi' => true,
        'Aktif' => p['status'] == 'Sedang Magang',
        'Belum Ada Akun' => p['punyaAkun'] != true,
        _ => p['divisi'] == _selectedFilter,
      };

      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPeserta;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: widget.isAdmin
          ? AdminDashboardWidgets.buildDrawer(context)
          : AdminKelolaAkunWidgets.buildDrawer(
              context,
              currentRoute: 'peserta',
            ),
      body: Column(
        children: [
          AppHeader(
            onBack: () {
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
            judul: 'Peserta Magang',
            deskripsi: 'Kelola data mahasiswa (CRUD), penempatan & akun',
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: _muat,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PesertaMagangWidgets.buildStatCards(
                      total: _stat('total_peserta'),
                      sedang: _stat('sedang_magang'),
                      akan: _stat('akan_magang'),
                      tanpaAkun: _stat('belum_punya_akun'),
                    ),
                    if (_memuat && _daftarPeserta.isEmpty) AdminUi.memuat(),
                    if (_error != null && _daftarPeserta.isEmpty)
                      AdminUi.gagal(_error!, _muat),
                    const SizedBox(height: 16),

                    PesertaMagangWidgets.buildSearchAndFilter(
                      controller: _searchCtrl,
                      selectedFilter: _selectedFilter,
                      onFilterChanged: (filter) =>
                          setState(() => _selectedFilter = filter),
                      filterList: _filters,
                    ),
                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Daftar Data Peserta Magang / PKL',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          '${filtered.length} Mahasiswa',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (filtered.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'Tidak ada data peserta ditemukan',
                            style: TextStyle(color: AppColors.textGrey),
                          ),
                        ),
                      )
                    else
                      ...filtered.map((peserta) {
                        return PesertaMagangWidgets.buildPesertaCard(
                          peserta: peserta,
                          onDetail: () => _bukaDetailPeserta(peserta),
                          onEdit: () => _bukaEditPeserta(peserta),
                          onDelete:
                              AdminUi.bolehDihapus(peserta['status'] as String?)
                              ? () => _konfirmasiHapus(peserta)
                              : null,
                          onResetPass: () => _bukaResetPassword(peserta),
                        );
                      }),

                    const SizedBox(height: 70),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.adminCyan,
        onPressed: () async {
          final ok = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const TambahPesertaPage()),
          );
          if (ok == true) _muat();
        },
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 20),
        label: const Text(
          'Tambah Peserta',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
