import 'package:flutter/material.dart';
import '../models/akun.dart';
import '../views/admin/admin_dashboard_page.dart';
import '../views/admin/admin_kelola_akun_page.dart';
import '../views/pembimbing/dashboard/pembimbing_dashboard_page.dart';
import '../views/user/dashboard/user_dashboard_page.dart';

/// Home page for the account's role (same redirect as the web login).
class RoleRouter {
  static Widget halamanAwal(Akun akun) {
    return switch (akun.roleKey) {
      'superadmin' => AdminKelolaAkunPage(
        nama: akun.nama,
        email: akun.email,
        role: akun.role,
      ),
      'admin' => AdminDashboardPage(
        nama: akun.nama,
        email: akun.email,
        role: akun.role,
      ),
      'pembimbing' => const PembimbingDashboardPage(),
      _ => const UserDashboardPage(),
    };
  }
}
