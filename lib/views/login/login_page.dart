import 'package:flutter/material.dart';
import '../admin/admin_dashboard_page.dart';
import '../admin/admin_kelola_akun_page.dart';
import '../dashboard/dashboard_page.dart';
import '../register/register_page.dart';
import '../pembimbing/dashboard/pembimbing_dashboard_page.dart';
import '../user/dashboard/user_dashboard_page.dart';
import 'login_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final inputUser = _emailController.text.trim().toLowerCase();
    final inputPassword = _passwordController.text.trim();

    if (inputUser.isEmpty || inputPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap masukkan Email/NIM dan Password'),
          backgroundColor: Colors.orangeAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // 1. Akun Admin -> Mengarah ke Dashboard Admin Baru
    if ((inputUser == 'admin' ||
            inputUser == 'admin@pltu.com' ||
            inputUser.startsWith('admin@')) &&
        (inputPassword == 'admin123' || inputPassword == 'admin')) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminDashboardPage(
            nama: 'Admin PLTU',
            email: 'admin@pltu.com',
            role: 'Administrator',
          ),
        ),
      );
    }
    // 2. Akun Super Admin -> Mengarah ke Halaman Kelola Akun Awal
    else if ((inputUser == 'superadmin' ||
            inputUser == 'superadmin@pltu.com' ||
            inputUser.startsWith('superadmin@')) &&
        (inputPassword == 'admin123' || inputPassword == 'admin')) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminKelolaAkunPage(
            nama: 'Super Admin PLTU',
            email: 'superadmin@pltu.com',
            role: 'Super Admin',
          ),
        ),
      );
    }
    // 3. Akses Akun Khusus User Peserta Magang (Rian Pratama - Gambar 1 & 2)
    else if ((inputUser == 'rian.pratama@pltu.com' ||
            inputUser == 'rian' ||
            inputUser == 'rian.pratama' ||
            inputUser.startsWith('rian@')) &&
        (inputPassword == 'mhs123' || inputPassword == 'mhs123!' || inputPassword == 'mhs')) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const UserDashboardPage(
            nama: 'Rian Pratama',
            nim: '2311102001',
            kampus: 'Telkom University',
            prodi: 'Sistem Informasi',
            email: 'rian.pratama@pltu.com',
            role: 'Peserta Magang',
          ),
        ),
      );
    }
    // 4. Akses Akun Mahasiswa Magang (Nabila)
    else if (inputUser == 'nabila' ||
        inputUser == 'nabila.ayu@students.undip.ac.id') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const DashboardPage(
            nama: 'Nabila',
            email: 'nabila.ayu@students.undip.ac.id',
            role: 'Mahasiswa Magang',
          ),
        ),
      );
    }
    // 4. Akses Akun Pembimbing Lapangan (Kang Cihuy)
    else if ((inputUser == 'pembimbing' ||
            inputUser == 'pembimbing@pltu.com' ||
            inputUser.startsWith('pembimbing@')) &&
        (inputPassword == 'pembimbing123!' || inputPassword == 'pembimbing123')) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const PembimbingDashboardPage(
            nama: 'Kang Cihuy',
            email: 'pembimbing@pltu.com',
            role: 'Pembimbing Lapangan',
          ),
        ),
      );
    }
    // 4. Jika Kredensial Salah
    else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email/NIM atau Password salah'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleForgotPassword() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.lock_reset, color: Color(0xFF00A2B9)),
            SizedBox(width: 8),
            Text('Lupa Kata Sandi?', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: const Text(
          'Untuk pemulihan kata sandi, silakan hubungi tim Administrator SDM PLTU Adipala melalui menu "Tanya Kami" atau kirim email ke sdm.adipala@indonesiapower.co.id.',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF00A2B9), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Atas: Logo PLN Indonesia Power & Tombol Tanya Kami
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/logo-pln.png',
                    height: 42,
                    fit: BoxFit.contain,
                  ),
                  // Tombol Tanya Kami (sesuai tombol robot di web)
                  InkWell(
                    onTap: () => LoginWidgets.showTanyaKamiBottomSheet(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00A2B9),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00A2B9).withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.smart_toy_outlined,
                            color: Colors.white,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Tanya Kami',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.more_vert,
                            color: Colors.white70,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Banner Hero (Monitoring Mahasiswa Magang/PKL & UBP Adipala)
              LoginWidgets.buildHeroBanner(context),
              const SizedBox(height: 24),

              // Judul & Subjudul persis desain web
              const Text(
                'Masuk ke Sistem',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Gunakan email atau NIM untuk mengakses portal',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),

              // Input Email atau NIM
              LoginWidgets.buildLabel('Email atau NIM'),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textCapitalization: TextCapitalization.none,
                autocorrect: false,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                decoration: LoginWidgets.inputDecoration(
                  hint: 'pembimbing@pltu.com, admin@pltu.com, dll',
                ),
              ),
              const SizedBox(height: 16),

              // Input Password
              LoginWidgets.buildLabel('Password'),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                textCapitalization: TextCapitalization.none,
                autocorrect: false,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                decoration: LoginWidgets.inputDecoration(
                  hint: '••••••••',
                  suffixWidget: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF64748B),
                      size: 20,
                    ),
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Opsi: Ingat Saya & Lupa Kata Sandi
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: _rememberMe,
                            activeColor: const Color(0xFF00A2B9),
                            side: const BorderSide(color: Color(0xFF94A3B8)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (val) => setState(() => _rememberMe = val ?? false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Flexible(
                          child: Text(
                            'Ingat saya',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _handleForgotPassword,
                    child: const Text(
                      'Lupa kata sandi?',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00A2B9),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tombol Masuk ke Dashboard (Cyan #00A2B9)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A2B9),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Masuk ke Dashboard',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Divider "Belum terdaftar sebagai peserta?"
              LoginWidgets.buildDividerWithText('Belum terdaftar sebagai peserta?'),
              const SizedBox(height: 20),

              // Tombol Ajukan Magang Baru (Outlined Button)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterPage(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(
                      color: Color(0xFF00A2B9),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.assignment_ind_outlined,
                        size: 20,
                        color: Color(0xFF00A2B9),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Ajukan Magang Baru',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00A2B9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
