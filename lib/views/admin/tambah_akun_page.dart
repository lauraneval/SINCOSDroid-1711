import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';
import 'tambah_akun_widgets.dart';

const _divisiBaru = '+ Tambah divisi baru...';
const _tanpaMhs = '-- Tidak ditautkan --';

class TambahAkunPage extends StatefulWidget {
  const TambahAkunPage({super.key});

  @override
  State<TambahAkunPage> createState() => _TambahAkunPageState();
}

class _TambahAkunPageState extends State<TambahAkunPage> {
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;

  String _selectedDivisi = 'Belum Diatur';
  String? _namaDivisiBaru;
  String _selectedMhs = _tanpaMhs;
  bool _menyimpan = false;
  List<ItemRef> _divisiRef = [];
  List<Map<String, dynamic>> _mhsTanpaAkun = [];
  String _selectedRole = 'Admin';
  String _selectedStatus = 'Aktif';

  List<String> get _divisiList => [
    'Belum Diatur',
    ..._divisiRef.map((d) => d.nama),
    ?_namaDivisiBaru,
    _divisiBaru,
  ];
  final _roleList = [...SuperAdminService.roles];
  List<String> get _mhsList => [
    _tanpaMhs,
    ..._mhsTanpaAkun.map((m) => '${m['nama_lengkap']} - ${m['nim']}'),
  ];

  @override
  void initState() {
    super.initState();
    SuperAdminService.referensi()
        .then((d) {
          if (!mounted) return;
          setState(() {
            _divisiRef = daftar(d['divisi'], ItemRef.fromJson);
            _mhsTanpaAkun = ((d['mahasiswa_tanpa_akun'] as List?) ?? [])
                .cast<Map<String, dynamic>>();
          });
        })
        .catchError((e) {
          if (mounted) {
            AdminUi.pesan(context, 'Gagal memuat pilihan: $e', error: true);
          }
        });
  }

  Future<void> _pilihDivisi(String? val) async {
    if (val == _divisiBaru) {
      final n = await AdminUi.mintaTeks(
        context,
        judul: 'Nama Divisi Baru',
        tombol: 'Gunakan',
        wajib: true,
      );
      if (n != null && n.isNotEmpty) {
        setState(() => _selectedDivisi = _namaDivisiBaru = n);
      }
      return;
    }
    setState(() => _selectedDivisi = val!);
  }

  Future<void> _simpan() async {
    if (_namaCtrl.text.trim().isEmpty ||
        _usernameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty) {
      AdminUi.pesan(
        context,
        'Nama, username, dan email wajib diisi.',
        error: true,
      );
      return;
    }
    if (_passwordCtrl.text.length < 6) {
      AdminUi.pesan(context, 'Password minimal 6 karakter.', error: true);
      return;
    }
    final baru = _namaDivisiBaru != null && _selectedDivisi == _namaDivisiBaru;
    final divisi = _divisiRef
        .where((d) => d.nama == _selectedDivisi)
        .firstOrNull;
    final idx = _mhsList.indexOf(_selectedMhs) - 1;
    setState(() => _menyimpan = true);
    try {
      final (_, msg) = await SuperAdminService.simpanAkun(
        nama: _namaCtrl.text,
        username: _usernameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        role: _selectedRole,
        divisiId: baru ? 'new' : (divisi != null ? '${divisi.id}' : ''),
        divisiBaru: baru ? _namaDivisiBaru : null,
        mahasiswaId: _selectedRole == 'Peserta' && idx >= 0
            ? _mhsTanpaAkun[idx]['id'] as int
            : null,
        aktif: _selectedStatus == 'Aktif',
      );
      if (!mounted) return;
      AdminUi.pesan(context, msg);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  final _statusList = ['Aktif', 'Nonaktif'];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset('assets/logo-pln.png', height: 24, fit: BoxFit.contain),
            const SizedBox(width: 8),
            Container(height: 18, width: 1, color: const Color(0xFFCBD5E1)),
            const SizedBox(width: 8),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tambah Akun',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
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

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TambahAkunWidgets.buildHeaderInfo(),
            const SizedBox(height: 16),

            TambahAkunWidgets.buildInputField(
              label: 'Nama Lengkap Admin *',
              hint: 'Contoh: Ahmad Rizki',
              controller: _namaCtrl,
            ),
            const SizedBox(height: 12),

            TambahAkunWidgets.buildInputField(
              label: 'Username *',
              hint: 'Contoh: ahmadrizki',
              controller: _usernameCtrl,
            ),
            const SizedBox(height: 12),

            TambahAkunWidgets.buildInputField(
              label: 'Alamat Email *',
              hint: 'admin@perusahaan.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            TambahAkunWidgets.buildInputField(
              label: 'Kata Sandi (Password) *',
              hint: '••••••••',
              controller: _passwordCtrl,
              isPassword: true,
              obscureText: _obscurePassword,
              onTogglePassword: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
            ),
            const SizedBox(height: 12),

            TambahAkunWidgets.buildDropdownField(
              label: 'Bagian / Divisi Penugasan *',
              value: _selectedDivisi,
              items: _divisiList,
              onChanged: _pilihDivisi,
            ),
            const SizedBox(height: 12),

            TambahAkunWidgets.buildDropdownField(
              label: 'Hak Akses (Role) *',
              value: _selectedRole,
              items: _roleList,
              onChanged: (val) => setState(() => _selectedRole = val!),
            ),
            if (_selectedRole == 'Peserta') ...[
              const SizedBox(height: 12),
              TambahAkunWidgets.buildDropdownField(
                label: 'Tautkan ke Mahasiswa (belum punya akun)',
                value: _mhsList.contains(_selectedMhs)
                    ? _selectedMhs
                    : _tanpaMhs,
                items: _mhsList,
                onChanged: (val) =>
                    setState(() => _selectedMhs = val ?? _tanpaMhs),
              ),
            ],
            const SizedBox(height: 12),

            TambahAkunWidgets.buildDropdownField(
              label: 'Status Akun Saat Ini *',
              value: _selectedStatus,
              items: _statusList,
              onChanged: (val) => setState(() => _selectedStatus = val!),
            ),
            const SizedBox(height: 24),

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
                    onPressed: _menyimpan ? null : _simpan,
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: Text(
                      _menyimpan ? 'Menyimpan...' : 'Simpan Akun',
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
