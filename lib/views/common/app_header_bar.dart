import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../services/peserta_service.dart';
import '../admin/admin_profile_page.dart';
import '../pembimbing/profil/pembimbing_profil_page.dart';
import '../user/notifikasi/user_notifikasi_page.dart';
import '../user/profil/user_profil_page.dart';

/// Shared header row for every role (participant, supervisor, admin, super admin):
/// optional back button, PLN logo, notification bell, profile avatar and the
/// drawer menu button. Sign-out lives in the drawer, not in the header.
class AppHeaderBar extends StatelessWidget {
  const AppHeaderBar({super.key, this.onBack});

  /// When set, a back button is shown to the left of the logo.
  final VoidCallback? onBack;

  static const _warnaIkon = Color(0xFF1E293B);

  /// Profile page for the signed-in role.
  static Widget? _halamanProfil() => switch (AuthService.currentUser?.roleKey) {
    'peserta' => const UserProfilPage(),
    'pembimbing' => const PembimbingProfilPage(),
    'admin' => const AdminProfilePage(isAdmin: true),
    'superadmin' => const AdminProfilePage(),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final akun = AuthService.currentUser;
    return Row(
      children: [
        if (onBack != null) ...[
          IconButton(
            icon: const Icon(Icons.arrow_back, color: _warnaIkon, size: 22),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Kembali',
            onPressed: onBack,
          ),
          const SizedBox(width: 10),
        ],
        Image.asset('assets/logo-pln.png', height: 28, fit: BoxFit.contain),
        const Spacer(),
        const TombolNotifikasi(),
        const SizedBox(width: 10),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            final halaman = _halamanProfil();
            if (halaman != null) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => halaman),
              );
            }
          },
          child: CircleAvatar(
            radius: 15,
            backgroundColor: AppColors.adminCyan,
            child: Text(
              akun?.inisial ?? '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          icon: const Icon(Icons.menu_rounded, color: _warnaIkon, size: 24),
          tooltip: 'Menu',
          onPressed: () => Scaffold.maybeOf(context)?.openEndDrawer(),
        ),
      ],
    );
  }
}

/// Full white header: [AppHeaderBar] followed by the page title and description.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.onBack, this.judul, this.deskripsi});

  final VoidCallback? onBack;
  final String? judul;
  final String? deskripsi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(onBack: onBack),
            if (judul != null) ...[
              const SizedBox(height: 10),
              Text(
                judul!,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (deskripsi != null) ...[
              const SizedBox(height: 3),
              Text(
                deskripsi!,
                style: const TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 12,
                  height: 1.3,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Notification bell with the unread count (all roles, from /api/notifikasi).
class TombolNotifikasi extends StatelessWidget {
  const TombolNotifikasi({super.key});

  @override
  Widget build(BuildContext context) {
    if (NotifikasiService.belumDibaca.value == null) {
      NotifikasiService.perbaruiJumlah();
    }
    return ValueListenableBuilder<int?>(
      valueListenable: NotifikasiService.belumDibaca,
      builder: (context, jumlah, _) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UserNotifikasiPage()),
          );
          NotifikasiService.perbaruiJumlah();
        },
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                color: AppHeaderBar._warnaIkon,
                size: 19,
              ),
              if ((jumlah ?? 0) > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      jumlah! > 99 ? '99+' : '$jumlah',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
