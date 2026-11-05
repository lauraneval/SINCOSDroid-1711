import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'tambah_akun_widgets.dart';

class TambahAkunPage extends StatefulWidget {
  const TambahAkunPage({super.key});

  @override
  State<TambahAkunPage> createState() => _TambahAkunPageState();
}

class _TambahAkunPageState extends State<TambahAkunPage> {
  // Controller Input Formulir Akun
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController(text: 'superadmin@pltu.com');
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  // Status Sembunyikan Password
  bool _obscurePassword = true;

  // Nilai Pilihan Dropdown
  String _selectedDivisi = 'SDM & Umum';
  String _selectedRole = 'Admin';
  String _selectedStatus = 'Aktif';

  // Daftar Opsi Dropdown
  final _divisiList = ['SDM & Umum', 'Sistem Informasi', 'Operasi & Pemeliharaan', 'Belum Diatur'];
  final _roleList = ['Super Admin', 'Admin', 'Pembimbing', 'Peserta'];
  final _statusList = ['Aktif', 'Nonaktif'];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,

      // Bagian AppBar Mobile
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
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
                    'Tambah Akun',
                    style: TextStyle(color: AppColors.textDark, fontSize: 15.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Kontrol Akses Administrator PLTU',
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

      // Form Utama yang Dapat Di-scroll
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Kotak Informasi Tambah Akun Baru
            TambahAkunWidgets.buildHeaderInfo(),
            const SizedBox(height: 16),

            // 2. Input Nama Lengkap Admin
            TambahAkunWidgets.buildInputField(
              label: 'Nama Lengkap Admin *',
              hint: 'Contoh: Ahmad Rizki',
              controller: _namaCtrl,
            ),
            const SizedBox(height: 12),

            // 3. Input Username
            TambahAkunWidgets.buildInputField(
              label: 'Username *',
              hint: 'superadmin@pltu.com',
              controller: _usernameCtrl,
            ),
            const SizedBox(height: 12),

            // 4. Input Alamat Email
            TambahAkunWidgets.buildInputField(
              label: 'Alamat Email *',
              hint: 'admin@perusahaan.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            // 5. Input Kata Sandi (Password) dengan Toggle Sembunyikan
            TambahAkunWidgets.buildInputField(
              label: 'Kata Sandi (Password) *',
              hint: '••••••••',
              controller: _passwordCtrl,
              isPassword: true,
              obscureText: _obscurePassword,
              onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            const SizedBox(height: 12),

            // 6. Dropdown Bagian / Divisi Penugasan
            TambahAkunWidgets.buildDropdownField(
              label: 'Bagian / Divisi Penugasan *',
              value: _selectedDivisi,
              items: _divisiList,
              onChanged: (val) => setState(() => _selectedDivisi = val!),
            ),
            const SizedBox(height: 12),

            // 7. Dropdown Hak Akses (Role)
            TambahAkunWidgets.buildDropdownField(
              label: 'Hak Akses (Role) *',
              value: _selectedRole,
              items: _roleList,
              onChanged: (val) => setState(() => _selectedRole = val!),
            ),
            const SizedBox(height: 12),

            // 8. Dropdown Status Akun Saat Ini
            TambahAkunWidgets.buildDropdownField(
              label: 'Status Akun Saat Ini *',
              value: _selectedStatus,
              items: _statusList,
              onChanged: (val) => setState(() => _selectedStatus = val!),
            ),
            const SizedBox(height: 24),

            // 9. Tombol Aksi: Batal & Simpan Akun
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text('Batal', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showToast('Akun administrator berhasil disimpan!');
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: const Text('Simpan Akun', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

