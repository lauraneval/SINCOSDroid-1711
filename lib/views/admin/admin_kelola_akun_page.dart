import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import 'admin_common.dart';
import 'admin_kelola_akun_widgets.dart';
import 'admin_profile_page.dart';
import 'edit_admin_page.dart';
import 'tambah_akun_page.dart';
import '../pembimbing/kelola_pembimbing/pembimbing_page.dart';
import '../peserta_magang/peserta_magang_page.dart';

class AdminKelolaAkunPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const AdminKelolaAkunPage({
    super.key,
    this.nama = 'Super Admin PLTU',
    this.email = 'superadmin@pltu.com',
    this.role = 'Super Admin',
  });

  @override
  State<AdminKelolaAkunPage> createState() => _AdminKelolaAkunPageState();
}

class _AdminKelolaAkunPageState extends State<AdminKelolaAkunPage> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedRole = 'Semua';

  final Set<int> _expandedIds = {};

  final List<AdminAccount> _accounts = [];
  Map<String, dynamic> _meta = {};
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  static AdminAccount _keAkun(AkunSistem a) => AdminAccount(
    no: a.id,
    nama: a.nama,
    email: a.email,
    username: a.username,
    divisi: a.divisi ?? 'Belum Diatur',
    role: a.role,
    status: a.aktif ? 'Aktif' : 'Nonaktif',
  );

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final semua = <AkunSistem>[];
      Map<String, dynamic> meta = {};
      var page = 1;
      while (true) {
        final h = await SuperAdminService.akun(page: page);
        semua.addAll(h.items);
        meta = h.meta;
        if (!h.adaLagi || page >= 20) break;
        page++;
      }
      if (!mounted) return;
      setState(() {
        _accounts
          ..clear()
          ..addAll(semua.map(_keAkun));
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

  Future<void> _bukaTambah() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TambahAkunPage()),
    );
    if (ok == true) _muat();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AdminAccount> get _filteredAccounts {
    final query = _searchController.text.toLowerCase().trim();
    return _accounts.where((account) {
      final matchesRole =
          _selectedRole == 'Semua' ||
          account.role.toLowerCase() == _selectedRole.toLowerCase();

      final matchesQuery =
          query.isEmpty ||
          account.nama.toLowerCase().contains(query) ||
          account.username.toLowerCase().contains(query) ||
          account.email.toLowerCase().contains(query) ||
          account.divisi.toLowerCase().contains(query);

      return matchesRole && matchesQuery;
    }).toList();
  }

  void _toggleExpand(int id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  void _confirmDelete(AdminAccount account) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus akun ${account.nama}?',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textGrey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              if (await AdminUi.jalankan(
                context,
                () => SuperAdminService.hapusAkun(account.no),
              )) {
                _muat();
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditAccountDialog(AdminAccount account) async {
    final updatedAccount = await Navigator.push<AdminAccount>(
      context,
      MaterialPageRoute(builder: (_) => EditAdminPage(account: account)),
    );

    if (updatedAccount != null) _muat();
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final filtered = _filteredAccounts;

    return Scaffold(
      endDrawer: AdminKelolaAkunWidgets.buildDrawer(
        context,
        currentRoute: 'kelola_akun',
      ),
      backgroundColor: AppColors.scaffoldBackground,

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              AdminKelolaAkunWidgets.buildHeader(
                context: context,
                onProfileTap: () => Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, _, _) => const AdminProfilePage(),
                    transitionDuration: Duration.zero,
                  ),
                ),
                onAddAccountTap: _bukaTambah,
                adminName: AuthService.currentUser?.nama ?? widget.nama,
                adminRole: AuthService.currentUser?.role ?? widget.role,
              ),

              Expanded(
                child: RefreshIndicator(
                  color: AppColors.adminCyan,
                  onRefresh: _muat,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth > 600 ? 24 : 16,
                      vertical: 14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdminKelolaAkunWidgets.buildStatGrid(
                          context: context,
                          admin: _stat('total_admin'),
                          pembimbing: _stat('total_pembimbing'),
                          peserta: _stat('total_mahasiswa'),
                          tanpaAkun: _stat('mahasiswa_tanpa_akun'),
                        ),
                        if (_memuat && _accounts.isEmpty) AdminUi.memuat(),
                        if (_error != null && _accounts.isEmpty)
                          AdminUi.gagal(_error!, _muat),

                        const SizedBox(height: 20),

                        const Text(
                          'Menu Utama',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMenuCard(
                                icon: Icons.supervisor_account,
                                label: 'Pembimbing\nLapangan',
                                color: AppColors.adminCyan,
                                onTap: () => Navigator.pushReplacement(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, _, _) =>
                                        const PembimbingPage(),
                                    transitionDuration: Duration.zero,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMenuCard(
                                icon: Icons.school,
                                label: 'Peserta\nMagang',
                                color: const Color(0xFF7C3AED),
                                onTap: () => Navigator.pushReplacement(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, _, _) =>
                                        const PesertaMagangPage(),
                                    transitionDuration: Duration.zero,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildMenuCard(
                                icon: Icons.person_add_alt_1,
                                label: 'Tambah\nAkun',
                                color: const Color(0xFF059669),
                                onTap: _bukaTambah,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Daftar Administrator Sistem',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Menampilkan ${filtered.length} dari ${_accounts.length} akun',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        AdminKelolaAkunWidgets.buildSearchAndFilter(
                          controller: _searchController,
                          onSearchChanged: (_) => setState(() {}),
                          selectedRole: _selectedRole,
                          onRoleSelected: (role) {
                            setState(() {
                              _selectedRole = role;
                            });
                          },
                        ),

                        const SizedBox(height: 14),

                        if (filtered.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            alignment: Alignment.center,
                            child: Column(
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Tidak ada akun yang sesuai pencarian',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final account = filtered[index];
                              final isExpanded = _expandedIds.contains(
                                account.no,
                              );

                              return AdminKelolaAkunWidgets.buildAccountCard(
                                account: account,
                                isExpanded: isExpanded,
                                onToggleExpand: () => _toggleExpand(account.no),
                                onEdit: () => _showEditAccountDialog(account),
                                onDelete: () => _confirmDelete(account),
                              );
                            },
                          ),

                        const SizedBox(height: 80), // room for the FAB
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaTambah,
        backgroundColor: AppColors.adminCyan,
        elevation: 3,
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 20),
        label: const Text(
          'Tambah Akun',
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
