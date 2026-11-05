import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: pembimbing_profil_widgets.dart
/// DESKRIPSI:
/// Kumpulan widget untuk menu "Profil & Pengaturan Akun" versi Mobile App
/// (Berdasarkan Gambar 4).
///
/// PANDUAN UNTUK FRONT-END PEMULA:
/// 1. Widget ini memisahkan tampilan header profil (avatar, badge divisi, statistik)
///    dan form pengaturan (data diri & ubah kata sandi opsional).
/// 2. Menggunakan tema warna konsisten PLN Indonesia Power.
/// ============================================================================

class PembimbingProfilWidgets {
  // ===========================================================================
  // 1. APP BAR / HEADER (LOGO PLN, BADGE PROFIL, DRAWER)
  // ===========================================================================
  static Widget buildHeader({
    required BuildContext context,
    required GlobalKey<ScaffoldState> scaffoldKey,
    required VoidCallback onBack,
    String nama = 'Kang Cihuy',
    String role = 'Pembimbing Lapangan',
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B), size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Kembali',
                  onPressed: onBack,
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/logo-pln.png',
                  height: 24,
                  fit: BoxFit.contain,
                ),
                const Spacer(),

                // Profil Badge
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppColors.adminCyan,
                          child: Text(
                            nama.isNotEmpty ? nama[0].toUpperCase() : 'K',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            nama,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                IconButton(
                  icon: const Icon(Icons.menu, color: Color(0xFF1E293B), size: 22),
                  tooltip: 'Menu Pembimbing',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Judul & Subtitle Sesuai Gambar 4
            const Text(
              'Profil & Pengaturan Akun',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kelola data personal, informasi kontak, dan keamanan kredensial portal pembimbing Anda.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. KARTU IDENTITAS PROFIL PEMBIMBING (SESUAI KARTU KIRI GAMBAR 4)
  // ===========================================================================
  static Widget buildIdentitasCard({
    required String nama,
    required String email,
    required String role,
    required String divisi,
    required int totalBimbingan,
    required bool isAkunAktif,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar Besar dengan Inisial 'K'
          CircleAvatar(
            radius: 36,
            backgroundColor: const Color(0xFFE0F7FA),
            child: Text(
              nama.isNotEmpty ? nama[0].toUpperCase() : 'K',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.adminCyan,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Nama Lengkap
          Text(
            nama,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 3),

          // Email
          Text(
            email,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),

          // Badges: Role & Divisi
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Badge Role: Pembimbing (Amber)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_rounded, size: 14, color: Color(0xFFD97706)),
                    const SizedBox(width: 4),
                    Text(
                      role,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ],
                ),
              ),

              // Badge Divisi: Sistem Informasi (Cyan Light)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFB2EBF2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.business_rounded, size: 14, color: AppColors.adminCyan),
                    const SizedBox(width: 4),
                    Text(
                      'Divisi: $divisi',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.adminCyan,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),

          // Statistik Bawah: Jumlah Bimbingan & Status Akun Aktif
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Stat 1: Bimbingan
              Column(
                children: [
                  Text(
                    '$totalBimbingan',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.adminCyan,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'BIMBINGAN',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),

              // Stat 2: Akun Aktif
              Column(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF0F9D58),
                    size: 22,
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'AKUN AKTIF',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. KARTU FORM PENGATURAN DATA AKUN & SANDI (SESUAI KARTU KANAN GAMBAR 4)
  // ===========================================================================
  static Widget buildFormCard({
    required TextEditingController namaCtrl,
    required TextEditingController usernameCtrl,
    required TextEditingController emailCtrl,
    required TextEditingController teleponCtrl,
    required TextEditingController passwordLamaCtrl,
    required TextEditingController passwordBaruCtrl,
    required TextEditingController konfirmasiPasswordCtrl,
    required VoidCallback onSimpan,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
        children: [
          // Subheader: Perbarui Data Akun & Sandi (Gambar 4)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.manage_accounts_rounded, color: AppColors.adminCyan, size: 18),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Perbarui Data Akun & Sandi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 1. Nama Lengkap *
          _buildFieldLabel('Nama Lengkap', isRequired: true),
          const SizedBox(height: 4),
          _buildTextField(controller: namaCtrl, hintText: 'Nama lengkap'),
          const SizedBox(height: 12),

          // 2. Username / ID Karyawan (Read-Only)
          _buildFieldLabel('Username / ID Karyawan', isRequired: false),
          const SizedBox(height: 4),
          _buildTextField(
            controller: usernameCtrl,
            hintText: 'Username',
            readOnly: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
          const SizedBox(height: 4),
          const Text(
            'Username login utama tidak dapat diubah.',
            style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 12),

          // 3. Email Perusahaan / Pribadi *
          _buildFieldLabel('Email Perusahaan / Pribadi', isRequired: true),
          const SizedBox(height: 4),
          _buildTextField(
            controller: emailCtrl,
            hintText: 'email@pltu.com',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),

          // 4. Nomor Telepon / WhatsApp
          _buildFieldLabel('Nomor Telepon / WhatsApp', isRequired: false),
          const SizedBox(height: 4),
          _buildTextField(
            controller: teleponCtrl,
            hintText: '081234567891',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 20),

          // Section 2: Ganti Password Akun (Opsional) - Gambar 4
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.lock_outline_rounded, color: AppColors.adminCyan, size: 18),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Ganti Password Akun (Opsional)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Password Saat Ini
          _buildFieldLabel('Password Saat Ini (Wajib diisi jika ingin mengganti sandi baru)', isRequired: false),
          const SizedBox(height: 4),
          _buildTextField(
            controller: passwordLamaCtrl,
            hintText: '••••••••••••',
            obscureText: true,
          ),
          const SizedBox(height: 12),

          // Password Baru
          _buildFieldLabel('Password Baru', isRequired: false),
          const SizedBox(height: 4),
          _buildTextField(
            controller: passwordBaruCtrl,
            hintText: 'Minimal 6 karakter...',
            obscureText: true,
          ),
          const SizedBox(height: 12),

          // Konfirmasi Password Baru
          _buildFieldLabel('Konfirmasi Password Baru', isRequired: false),
          const SizedBox(height: 4),
          _buildTextField(
            controller: konfirmasiPasswordCtrl,
            hintText: 'Ulangi password baru...',
            obscureText: true,
          ),
          const SizedBox(height: 20),

          // Tombol Simpan Perubahan (Gambar 4)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSimpan,
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text(
                'Simpan Perubahan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.adminCyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
          ),
          if (isRequired)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }

  static Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    bool readOnly = false,
    Color? fillColor,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 12.5),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
        filled: true,
        fillColor: fillColor ?? Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
        ),
      ),
    );
  }
}
