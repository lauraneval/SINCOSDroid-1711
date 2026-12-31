import 'package:flutter/material.dart';
import '../../admin/admin_dashboard_widgets.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import 'pembimbing_widgets.dart';
import '../../../models/admin.dart';
import '../../../services/admin_service.dart';
import '../../../services/api_client.dart';
import '../../admin/admin_common.dart';
import '../../admin/admin_dashboard_page.dart';
import '../../admin/admin_kelola_akun_page.dart';
import '../../admin/admin_kelola_akun_widgets.dart';
import '../../admin/edit_admin_page.dart';

class PembimbingPage extends StatefulWidget {
  final bool isAdmin;

  const PembimbingPage({super.key, this.isAdmin = false});

  @override
  State<PembimbingPage> createState() => _PembimbingPageState();
}

class _PembimbingPageState extends State<PembimbingPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  // Supervisors with their students, from /superadmin/pembimbing.
  final List<Map<String, dynamic>> _daftarPembimbing = [];
  Map<String, dynamic> _meta = {};
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() {}));
    _muat();
  }

  Map<String, dynamic> _baris(PembimbingSA p) => {
    'id': p.akun.id,
    'nama': p.akun.nama.isEmpty ? '-' : p.akun.nama,
    'divisi': p.akun.divisi ?? 'Belum Diatur',
    'email': p.akun.email,
    'username': p.akun.username,
    'role': p.akun.role,
    'beban': '${p.totalMahasiswa} Mahasiswa (${p.sedangMagang} Aktif)',
    'status': p.akun.aktif ? 'Aktif' : 'Nonaktif',
    'daftarMahasiswa': [
      for (final b in p.bimbingan)
        {
          'nama': b.mahasiswa?.nama ?? '-',
          'prodi': b.mahasiswa?.jurusan ?? '-',
          'nim': b.mahasiswa?.nim ?? '-',
          'kampus': b.mahasiswa?.universitas ?? '-',
          'periode':
              '${AdminUi.tanggal(b.mulai)} s/d ${AdminUi.tanggal(b.selesai)}',
          'status': b.status,
        },
    ],
  };

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final (data, meta) = await SuperAdminService.pembimbing();
      if (!mounted) return;
      setState(() {
        _daftarPembimbing
          ..clear()
          ..addAll(data.map(_baris));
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

  List<Map<String, dynamic>> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _daftarPembimbing;
    return _daftarPembimbing
        .where(
          (m) =>
              '${m['nama']} ${m['username']} ${m['email']} ${m['divisi']}'
                  .toLowerCase()
                  .contains(q) ||
              (m['daftarMahasiswa'] as List).any(
                (x) => '${x['nama']} ${x['nim']}'.toLowerCase().contains(q),
              ),
        )
        .toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _bukaEditPembimbing(
    Map<String, dynamic> mentor,
    int index,
  ) async {
    final account = AdminAccount(
      no: mentor['id'] as int,
      nama: mentor['nama'],
      email: mentor['email'] ?? '',
      username: mentor['username'] ?? '',
      divisi: mentor['divisi'] ?? 'Belum Diatur',
      role: mentor['role'] ?? 'Pembimbing',
      status: mentor['status'] ?? 'Aktif',
    );

    final updated = await Navigator.push<AdminAccount>(
      context,
      MaterialPageRoute(builder: (_) => EditAdminPage(account: account)),
    );

    if (updated != null) _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: widget.isAdmin
          ? AdminDashboardWidgets.buildDrawer(context)
          : AdminKelolaAkunWidgets.buildDrawer(
              context,
              currentRoute: 'pembimbing',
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
                      pageBuilder: (context, anim1, anim2) =>
                          const AdminDashboardPage(),
                      transitionDuration: Duration.zero,
                    ),
                  );
                }
              } else {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, anim1, anim2) =>
                        const AdminKelolaAkunPage(),
                    transitionDuration: Duration.zero,
                  ),
                );
              }
            },
            judul: 'Pembimbing Lapangan',
            deskripsi: 'Pantau beban pembimbingan dan mahasiswa',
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
                    PembimbingWidgets.buildSearchBar(controller: _searchCtrl),
                    if (_memuat && _daftarPembimbing.isEmpty) AdminUi.memuat(),
                    if (_error != null && _daftarPembimbing.isEmpty)
                      AdminUi.gagal(_error!, _muat),
                    const SizedBox(height: 14),

                    PembimbingWidgets.buildStatCards(
                      totalPembimbing: _stat('total_pembimbing'),
                      totalMahasiswa: _stat('total_mahasiswa_dibimbing'),
                      pembimbingAktif: _stat('pembimbing_aktif'),
                    ),
                    const SizedBox(height: 18),

                    const Text(
                      'Data Pembimbing & Mahasiswa',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),

                    ..._filtered.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return PembimbingWidgets.buildMentorExpansionCard(
                        mentor: item,
                        onEdit: () => _bukaEditPembimbing(item, index),
                      );
                    }),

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
