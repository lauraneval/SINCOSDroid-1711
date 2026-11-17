import 'package:flutter/material.dart';
import '../common/app_header_bar.dart';
import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../pembimbing/kelola_pembimbing/pembimbing_page.dart';
import '../peserta_magang/peserta_magang_page.dart';
import 'admin_common.dart';
import 'admin_kelola_akun_page.dart';
import 'admin_profile_page.dart';

/// Model Data untuk Akun Administrator & Pengguna PKL
class AdminAccount {
  final int no;
  final String nama;
  final String email;
  final String username;
  final String divisi;
  final String role;
  final String status;

  const AdminAccount({
    required this.no,
    required this.nama,
    required this.email,
    required this.username,
    required this.divisi,
    required this.role,
    required this.status,
  });
}

class AdminKelolaAkunWidgets {
  // ==========================================
  // 1. HEADER SECTION (Mobile-Adapted)
  // ==========================================
  /// Header mobile dengan branding PLN Indonesia Power dan info profil Super Admin
  static Widget buildHeader({
    required BuildContext context,
    required VoidCallback onProfileTap,
    required VoidCallback onAddAccountTap,
    String adminName = 'Super Admin PLTU',
    String adminRole = 'Super Admin',
  }) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Branding PLN & Profil Super Admin
            const AppHeaderBar(),

            const SizedBox(height: 16),

            // Judul Halaman & Sub-judul
            const Text(
              'Kelola Akun',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Sistem Pengelolaan & Kontrol Akses Administrator PLTU',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 2. STATISTIK RINGKASAN (Grid 2x2 Adaptif)
  // ==========================================
  /// Grid Statistik: 2x2 di Smartphone, 4 Kolom di Tablet (>600px)
  static Widget buildStatGrid({required BuildContext context, int admin = 0, int pembimbing = 0, int peserta = 0, int tanpaAkun = 0}) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth >= 600;

    final stats = [
      {
        'title': 'Admin Sistem',
        'value': '$admin',
        'icon': Icons.shield_outlined,
        'bgColor': const Color(0xFFE0F2FE),
        'iconColor': const Color(0xFF0284C7),
      },
      {
        'title': 'Pembimbing Lapangan',
        'value': '$pembimbing',
        'icon': Icons.person_outline,
        'bgColor': AppColors.accentAmber,
        'iconColor': AppColors.accentAmberText,
      },
      {
        'title': 'Total Peserta Magang',
        'value': '$peserta',
        'icon': Icons.school_outlined,
        'bgColor': AppColors.activeGreenBg,
        'iconColor': AppColors.activeGreen,
      },
      {
        'title': 'Peserta Belum Ada Akun',
        'value': '$tanpaAkun',
        'icon': Icons.group_add_outlined,
        'bgColor': AppColors.mintLight,
        'iconColor': AppColors.primaryTeal,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 4 : 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: isTablet ? 1.8 : 1.55,
      ),
      itemBuilder: (context, index) {
        final item = stats[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Header Card: Judul dan Ikon Berwarna
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item['title'] as String,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textGrey,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: item['bgColor'] as Color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      color: item['iconColor'] as Color,
                      size: 18,
                    ),
                  ),
                ],
              ),

              // Angka Statistik Besar
              Text(
                item['value'] as String,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // 3. PENCARIAN & FILTER ROLE
  // ==========================================
  /// Search bar full-width dan filter role chips horizontal
  static Widget buildSearchAndFilter({
    required TextEditingController controller,
    required ValueChanged<String> onSearchChanged,
    required String selectedRole,
    required ValueChanged<String> onRoleSelected,
  }) {
    final roles = ['Semua', 'Pembimbing', 'Peserta', 'Admin', 'Super Admin'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Bar Full-Width
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: TextField(
            controller: controller,
            onChanged: onSearchChanged,
            style: const TextStyle(fontSize: 13, color: AppColors.textDark),
            decoration: const InputDecoration(
              hintText: 'Cari admin, username, divisi...',
              hintStyle: TextStyle(fontSize: 12, color: AppColors.textGrey),
              prefixIcon: Icon(Icons.search, color: AppColors.textGrey, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Filter Chips Horisontal
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: roles.map((role) {
              final isSelected = selectedRole == role;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(role),
                  selected: isSelected,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                  selectedColor: AppColors.adminCyan,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.adminCyan
                          : AppColors.cardBorder,
                    ),
                  ),
                  onSelected: (_) => onRoleSelected(role),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // 4. CARD AKUN ADMINISTRATOR (Pengganti Tabel)
  // ==========================================
  /// Card interaktif dengan accordion expand untuk melihat data sekunder & aksi
  static Widget buildAccountCard({
    required AdminAccount account,
    required bool isExpanded,
    required VoidCallback onToggleExpand,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    // Warna badge role
    Color roleBg = AppColors.surfaceGrey;
    Color roleText = AppColors.textDark;

    if (account.role.toLowerCase().contains('pembimbing')) {
      roleBg = AppColors.accentAmber;
      roleText = AppColors.accentAmberText;
    } else if (account.role.toLowerCase().contains('peserta')) {
      roleBg = const Color(0xFFFEF3C7);
      roleText = const Color(0xFFB45309);
    } else if (account.role.toLowerCase().contains('admin')) {
      roleBg = AppColors.adminCyanLight;
      roleText = AppColors.adminCyan;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isExpanded ? AppColors.adminCyan : AppColors.cardBorder,
          width: isExpanded ? 1.5 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Baris Utama Card (Selalu Terlihat)
          InkWell(
            onTap: onToggleExpand,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar Inisial
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.adminCyan,
                    child: Text(
                      account.nama.isNotEmpty
                          ? account.nama.substring(0, 1).toUpperCase()
                          : 'A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Info Utama: Nama, Divisi, dan Badge Role
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: onEdit,
                          borderRadius: BorderRadius.circular(4),
                          child: Text(
                            account.nama,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          account.divisi,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 5),

                        // Baris Badge: Role dan Status Aktif
                        Row(
                          children: [
                            // Badge Role
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: roleBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.shield_outlined,
                                    size: 10,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    account.role,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: roleText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),

                            // Badge Status Aktif
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.activeGreenBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.circle,
                                    size: 6,
                                    color: AppColors.activeGreen,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    account.status,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.activeGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Tombol Ikon Edit di samping nama
                  IconButton(
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.adminCyan,
                    ),
                    onPressed: onEdit,
                    tooltip: 'Edit Data Admin',
                    visualDensity: VisualDensity.compact,
                  ),

                  // Ikon Accordion Indikator
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textGrey,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Area Ekspansi (Data Sekunder & Tombol Aksi)
          if (isExpanded) ...[
            const Divider(height: 1, color: AppColors.cardBorder),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Detail Username & Email
                  _buildSecondaryInfoRow(
                    icon: Icons.account_circle_outlined,
                    label: 'Username',
                    value: account.username,
                  ),
                  const SizedBox(height: 6),
                  _buildSecondaryInfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: account.email,
                  ),
                  const SizedBox(height: 12),

                  // Baris Tombol Aksi (Edit & Hapus)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Tombol Edit
                      OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 15,
                          color: AppColors.adminCyan,
                        ),
                        label: const Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.adminCyan,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          side: const BorderSide(color: AppColors.adminCyan),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Tombol Hapus
                      OutlinedButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 15,
                          color: AppColors.dangerRed,
                        ),
                        label: const Text(
                          'Hapus',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dangerRed,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          side: const BorderSide(color: AppColors.dangerRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static Widget _buildSecondaryInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textGrey),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // 5. BOTTOM NAVIGATION BAR ADMIN
  // ==========================================
  /// 4 Tab Navigasi Admin (Beranda, Kelola Akun, Pembimbing, Peserta, Profil)
  static Widget buildBottomNavigationBar({
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                currentIndex: currentIndex,
                icon: Icons.dashboard_outlined,
                activeIcon: Icons.dashboard,
                label: 'Beranda',
                onTap: () => onTap(0),
              ),
              _buildNavItem(
                index: 1,
                currentIndex: currentIndex,
                icon: Icons.supervisor_account_outlined,
                activeIcon: Icons.supervisor_account,
                label: 'Pembimbing',
                onTap: () => onTap(1),
              ),
              _buildNavItem(
                index: 2,
                currentIndex: currentIndex,
                icon: Icons.school_outlined,
                activeIcon: Icons.school,
                label: 'Peserta',
                onTap: () => onTap(2),
              ),
              _buildNavItem(
                index: 3,
                currentIndex: currentIndex,
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profil',
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildNavItem({
    required int index,
    required int currentIndex,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required VoidCallback onTap,
  }) {
    final bool isSelected = index == currentIndex;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.adminCyanLight : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? AppColors.adminCyan : AppColors.textGrey,
                size: 20,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.adminCyan : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 6. MENU SAMPING (DRAWER) SUPER ADMIN — sama dengan role lain: navigasi + Keluar
  // ==========================================
  /// [currentRoute]: kelola_akun | pembimbing | peserta | profil | notifikasi
  static Widget buildDrawer(BuildContext context, {String currentRoute = 'kelola_akun'}) {
    final akun = AuthService.currentUser;

    void buka(String route, Widget halaman) {
      Navigator.pop(context);
      if (route == currentRoute) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(pageBuilder: (_, __, ___) => halaman, transitionDuration: Duration.zero),
      );
    }

    Widget item(IconData icon, String label, String route, Widget halaman) {
      final aktif = route == currentRoute;
      return Container(
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: aktif ? AppColors.adminCyanLight : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: ListTile(
          dense: true,
          visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          leading: Icon(icon, color: aktif ? AppColors.adminCyan : const Color(0xFF475569), size: 22),
          title: Text(
            label,
            style: TextStyle(
              color: aktif ? AppColors.adminCyan : const Color(0xFF1E293B),
              fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
              fontSize: 13.5,
            ),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          onTap: () => buka(route, halaman),
        ),
      );
    }

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.adminCyan,
                    child: Text(akun?.inisial ?? 'SA', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(akun?.nama ?? 'Super Admin', maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)),
                        Text(akun?.role ?? 'Super Admin', style: const TextStyle(fontSize: 11.5, color: AppColors.adminCyan)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF475569), size: 22),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 6, bottom: 8),
                    child: Text('MENU UTAMA',
                        style: TextStyle(color: AppColors.adminCyan, fontWeight: FontWeight.bold, fontSize: 11.5, letterSpacing: 0.5)),
                  ),
                  item(Icons.manage_accounts_outlined, 'Kelola Akun', 'kelola_akun', const AdminKelolaAkunPage()),
                  item(Icons.supervisor_account_outlined, 'Pembimbing Lapangan', 'pembimbing', const PembimbingPage()),
                  item(Icons.school_outlined, 'Peserta Magang', 'peserta', const PesertaMagangPage()),
                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 6),
                  item(Icons.account_circle_outlined, 'Profil Saya', 'profil', const AdminProfilePage()),
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    leading: const Icon(Icons.logout, color: AppColors.dangerRed, size: 22),
                    title: const Text('Keluar (Logout)',
                        style: TextStyle(color: AppColors.dangerRed, fontWeight: FontWeight.w500, fontSize: 13.5)),
                    onTap: () {
                      Navigator.pop(context);
                      AdminUi.keluar(context, superAdmin: true);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
