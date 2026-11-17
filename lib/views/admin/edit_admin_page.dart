import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';
import 'admin_kelola_akun_widgets.dart';
import 'edit_admin_widgets.dart';

class EditAdminPage extends StatefulWidget {
  final AdminAccount account;

  const EditAdminPage({
    super.key,
    required this.account,
  });

  @override
  State<EditAdminPage> createState() => _EditAdminPageState();
}

class _EditAdminPageState extends State<EditAdminPage> {
  // Controller Input Formulir Akun
  late final TextEditingController _namaCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _emailCtrl;
  final TextEditingController _passwordCtrl = TextEditingController();

  // Status Sembunyikan Password
  bool _obscurePassword = true;

  // Nilai Pilihan Dropdown
  late String _selectedDivisi;
  late String _selectedRole;
  late String _selectedStatus;

  // Daftar Opsi Dropdown
  // Divisi dari referensi API ('Belum Diatur' = tanpa divisi); role sama dengan web
  final List<String> _divisiList = ['Belum Diatur'];
  List<ItemRef> _divisiRef = [];
  bool _menyimpan = false;

  final List<String> _roleList = [...SuperAdminService.roles];

  final List<String> _statusList = ['Aktif', 'Nonaktif'];

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data akun yang dipilih
    _namaCtrl = TextEditingController(text: widget.account.nama);
    _usernameCtrl = TextEditingController(text: widget.account.username);
    _emailCtrl = TextEditingController(text: widget.account.email);

    _selectedDivisi = widget.account.divisi;
    if (!_divisiList.contains(_selectedDivisi)) {
      _divisiList.add(_selectedDivisi);
    }

    _selectedRole = widget.account.role;
    if (!_roleList.contains(_selectedRole)) {
      _roleList.add(_selectedRole);
    }

    _selectedStatus = widget.account.status;
    if (!_statusList.contains(_selectedStatus)) {
      _statusList.add(_selectedStatus);
    }

    SuperAdminService.referensi().then((d) {
      if (!mounted) return;
      setState(() {
        _divisiRef = daftar(d['divisi'], ItemRef.fromJson);
        for (final e in _divisiRef) {
          if (!_divisiList.contains(e.nama)) _divisiList.add(e.nama);
        }
      });
    }).catchError((e) {
      if (mounted) AdminUi.pesan(context, 'Gagal memuat divisi: $e', error: true);
    });
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpanPerubahan() async {
    if (_namaCtrl.text.trim().isEmpty || _usernameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
      AdminUi.pesan(context, 'Nama, username, dan email wajib diisi.', error: true);
      return;
    }
    if (_passwordCtrl.text.isNotEmpty && _passwordCtrl.text.length < 6) {
      AdminUi.pesan(context, 'Password baru minimal 6 karakter.', error: true);
      return;
    }
    final divisi = _divisiRef.where((d) => d.nama == _selectedDivisi).firstOrNull;

    setState(() => _menyimpan = true);
    try {
      final (a, msg) = await SuperAdminService.simpanAkun(
        id: widget.account.no,
        nama: _namaCtrl.text,
        username: _usernameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        role: _selectedRole,
        divisiId: divisi != null ? '${divisi.id}' : '',
        aktif: _selectedStatus == 'Aktif',
      );
      if (!mounted) return;
      AdminUi.pesan(context, msg);
      Navigator.pop(
        context,
        AdminAccount(
          no: a.id,
          nama: a.nama,
          username: a.username,
          email: a.email,
          divisi: a.divisi ?? 'Belum Diatur',
          role: a.role,
          status: a.aktif ? 'Aktif' : 'Nonaktif',
        ),
      );
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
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
                    'Edit Data Admin',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Perbarui rincian akun administrator',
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
            // 1. Kotak Informasi Edit Data Admin
            EditAdminWidgets.buildHeaderInfo(),
            const SizedBox(height: 16),

            // 2. Input Nama Lengkap Admin
            EditAdminWidgets.buildInputField(
              label: 'Nama Lengkap Admin *',
              hint: 'Contoh: Budi Santoso, S.T.',
              controller: _namaCtrl,
            ),
            const SizedBox(height: 12),

            // 3. Input Username
            EditAdminWidgets.buildInputField(
              label: 'Username *',
              hint: 'budisantoso',
              controller: _usernameCtrl,
            ),
            const SizedBox(height: 12),

            // 4. Input Alamat Email
            EditAdminWidgets.buildInputField(
              label: 'Alamat Email *',
              hint: 'budi.santoso@pltu.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            // 5. Input Kata Sandi Baru (Opsional)
            EditAdminWidgets.buildInputField(
              label: 'Kata Sandi (Biarkan kosong jika tidak diubah)',
              hint: 'Masukkan kata sandi baru jika ingin mengganti',
              controller: _passwordCtrl,
              isPassword: true,
              obscureText: _obscurePassword,
              onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            const SizedBox(height: 12),

            // 6. Dropdown Bagian / Divisi Penugasan
            EditAdminWidgets.buildDropdownField(
              label: 'Bagian / Divisi *',
              value: _selectedDivisi,
              items: _divisiList,
              onChanged: (val) => setState(() => _selectedDivisi = val!),
            ),
            const SizedBox(height: 12),

            // 7. Dropdown Hak Akses (Role)
            EditAdminWidgets.buildDropdownField(
              label: 'Hak Akses (Role) *',
              value: _selectedRole,
              items: _roleList,
              onChanged: (val) => setState(() => _selectedRole = val!),
            ),
            const SizedBox(height: 12),

            // 8. Dropdown Status Akun
            EditAdminWidgets.buildDropdownField(
              label: 'Status Akun *',
              value: _selectedStatus,
              items: _statusList,
              onChanged: (val) => setState(() => _selectedStatus = val!),
            ),
            const SizedBox(height: 24),

            // 9. Tombol Aksi: Batal & Simpan Perubahan
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _menyimpan ? null : _simpanPerubahan,
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: Text(
                      _menyimpan ? 'Menyimpan...' : 'Simpan Perubahan',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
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

