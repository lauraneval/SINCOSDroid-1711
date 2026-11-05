import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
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
  // Controller Pencarian
  final TextEditingController _searchController = TextEditingController();

  // Filter Role Terpilih (Default: 'Semua')
  String _selectedRole = 'Semua';

  // Indeks Tab Navigasi Bawah (Default: 1 = Kelola Akun)
  int _currentNavIndex = 0;

  // Set ID Akun yang Sedang Di-expand Accordion-nya
  final Set<int> _expandedIds = {};

  // Daftar Data Akun Administrator & Pengguna PKL (Sesuai Web)
  late List<AdminAccount> _accounts;

  @override
  void initState() {
    super.initState();
    _accounts = [
      const AdminAccount(
        no: 1,
        nama: 'Budi Santoso, S.T.',
        email: 'budi.santoso@pltu.com',
        username: 'budisantoso',
        divisi: 'SDM & Umum',
        role: 'Pembimbing',
        status: 'Aktif',
      ),
      const AdminAccount(
        no: 2,
        nama: 'Kang Cihuy',
        email: 'pembimbing@pltu.com',
        username: 'cihuy',
        divisi: 'Sistem Informasi',
        role: 'Pembimbing',
        status: 'Aktif',
      ),
      const AdminAccount(
        no: 3,
        nama: 'Siti Nurhaliza',
        email: 'siti.nurhaliza@pltu.com',
        username: '2311102002',
        divisi: 'Belum Diatur',
        role: 'Peserta',
        status: 'Aktif',
      ),
      const AdminAccount(
        no: 4,
        nama: 'Rian Pratama',
        email: 'rian.pratama@pltu.com',
        username: '2311102001',
        divisi: 'Belum Diatur',
        role: 'Peserta',
        status: 'Aktif',
      ),
      const AdminAccount(
        no: 5,
        nama: 'Admin Divisi PLTU',
        email: 'admin@pltu.com',
        username: 'admin',
        divisi: 'SDM & Umum',
        role: 'Admin',
        status: 'Aktif',
      ),
      const AdminAccount(
        no: 6,
        nama: 'Super Admin PLTU',
        email: 'superadmin@pltu.com',
        username: 'superadmin',
        divisi: 'Belum Diatur',
        role: 'Super Admin',
        status: 'Aktif',
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Filter Data Berdasarkan Kata Kunci & Role
  List<AdminAccount> get _filteredAccounts {
    final query = _searchController.text.toLowerCase().trim();
    return _accounts.where((account) {
      final matchesRole = _selectedRole == 'Semua' ||
          account.role.toLowerCase() == _selectedRole.toLowerCase();

      final matchesQuery = query.isEmpty ||
          account.nama.toLowerCase().contains(query) ||
          account.username.toLowerCase().contains(query) ||
          account.email.toLowerCase().contains(query) ||
          account.divisi.toLowerCase().contains(query);

      return matchesRole && matchesQuery;
    }).toList();
  }

  // Toggle Accordion Card
  void _toggleExpand(int id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  // Dialog Tambah Akun
  void _showAddAccountDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final usernameCtrl = TextEditingController();
    String selectedRole = 'Pembimbing';
    String selectedDivisi = 'SDM & Umum';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Modal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tambah Akun Baru',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 10),

                    // Input Nama Lengkap
                    _buildModalField(label: 'Nama Lengkap', controller: nameCtrl, hint: 'Budi Santoso, S.T.'),
                    const SizedBox(height: 12),

                    // Input Email
                    _buildModalField(label: 'Email', controller: emailCtrl, hint: 'budi@pltu.com'),
                    const SizedBox(height: 12),

                    // Input Username
                    _buildModalField(label: 'Username', controller: usernameCtrl, hint: 'budisantoso'),
                    const SizedBox(height: 12),

                    // Pilihan Role
                    const Text('Role', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedRole,
                      decoration: _inputDecoration(),
                      items: ['Pembimbing', 'Peserta', 'Admin', 'Super Admin']
                          .map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedRole = val);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Pilihan Divisi
                    const Text('Bagian / Divisi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedDivisi,
                      decoration: _inputDecoration(),
                      items: ['SDM & Umum', 'Sistem Informasi', 'Operasi & Pemeliharaan', 'Belum Diatur']
                          .map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedDivisi = val);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Tombol Submit
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (nameCtrl.text.isNotEmpty) {
                            setState(() {
                              _accounts.insert(
                                0,
                                AdminAccount(
                                  no: _accounts.length + 1,
                                  nama: nameCtrl.text,
                                  email: emailCtrl.text.isEmpty ? 'user@pltu.com' : emailCtrl.text,
                                  username: usernameCtrl.text.isEmpty ? 'user' : usernameCtrl.text,
                                  divisi: selectedDivisi,
                                  role: selectedRole,
                                  status: 'Aktif',
                                ),
                              );
                            });
                            Navigator.pop(ctx);
                            _showToast('Akun ${nameCtrl.text} berhasil ditambahkan!');
                          }
                        },
                        icon: const Icon(Icons.check, size: 18, color: Colors.white),
                        label: const Text('Simpan Akun', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.adminCyan,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Dialog Konfirmasi Hapus Akun
  void _confirmDelete(AdminAccount account) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun?'),
        content: Text('Apakah Anda yakin ingin menghapus akun ${account.nama}?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dangerRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              setState(() {
                _accounts.removeWhere((a) => a.no == account.no);
              });
              Navigator.pop(ctx);
              _showToast('Akun ${account.nama} telah dihapus.');
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Dialog Edit Akun
  Future<void> _showEditAccountDialog(AdminAccount account) async {
    final updatedAccount = await Navigator.push<AdminAccount>(
      context,
      MaterialPageRoute(
        builder: (_) => EditAdminPage(account: account),
      ),
    );

    if (updatedAccount != null) {
      setState(() {
        final index = _accounts.indexWhere((a) => a.no == updatedAccount.no);
        if (index != -1) {
          _accounts[index] = updatedAccount;
        }
      });
      _showToast('Data ${updatedAccount.nama} berhasil diperbarui!');
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildModalField({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 13),
          decoration: _inputDecoration(hint: hint),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: AppColors.textGrey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.adminCyan)),
    );
  }

  // Helper: Kartu Menu Cepat di Beranda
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
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.15),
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
      backgroundColor: AppColors.scaffoldBackground,

      // Body Responsif (Max-Width Centered untuk Tablet)
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              // 1. Header PLN Mobile Adaptif
              AdminKelolaAkunWidgets.buildHeader(
                context: context,
                onProfileTap: () => Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const AdminProfilePage(),
                    transitionDuration: Duration.zero,
                  ),
                ),
                onAddAccountTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahAkunPage())),
                adminName: widget.nama,
                adminRole: widget.role,
              ),

              // 2. Konten Scrollable
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth > 600 ? 24 : 16,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ringkasan Statistik (Grid 2x2 di HP, 4 Kolom di Tablet)
                      AdminKelolaAkunWidgets.buildStatGrid(context: context),

                      const SizedBox(height: 20),

                      // Menu Akses Cepat (Pembimbing & Peserta)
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
                                  pageBuilder: (_, __, ___) => const PembimbingPage(),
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
                                  pageBuilder: (_, __, ___) => const PesertaMagangPage(),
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
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const TambahAkunPage()),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Judul Seksi Daftar Akun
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

                      // Bar Pencarian & Filter Chip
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

                      // Daftar Card Akun (Pengganti Tabel Web)
                      if (filtered.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                              const SizedBox(height: 10),
                              const Text(
                                'Tidak ada akun yang sesuai pencarian',
                                style: TextStyle(fontSize: 13, color: AppColors.textGrey),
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
                            final isExpanded = _expandedIds.contains(account.no);

                            return AdminKelolaAkunWidgets.buildAccountCard(
                              account: account,
                              isExpanded: isExpanded,
                              onToggleExpand: () => _toggleExpand(account.no),
                              onEdit: () => _showEditAccountDialog(account),
                              onDelete: () => _confirmDelete(account),
                            );
                          },
                        ),

                      const SizedBox(height: 80), // Ruang aman untuk FAB
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // 3. Floating Action Button (FAB) "+ Tambah Akun"
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahAkunPage())),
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

      // 4. Bottom Navigation Bar Mobile
      bottomNavigationBar: AdminKelolaAkunWidgets.buildBottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) return;
          Widget target;
          if (index == 1) {
            target = const PembimbingPage();
          } else if (index == 2) {
            target = const PesertaMagangPage();
          } else {
            target = const AdminProfilePage();
          }
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => target,
              transitionDuration: Duration.zero,
            ),
          );
        },
      ),
    );
  }
}

