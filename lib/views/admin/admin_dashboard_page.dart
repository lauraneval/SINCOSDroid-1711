import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import '../login/login_page.dart';

class AdminDashboardPage extends StatefulWidget {
  final String nama;
  final String email;
  final String role;

  const AdminDashboardPage({
    super.key,
    this.nama = 'Admin PLTU',
    this.email = 'admin@pltu.com',
    this.role = 'Administrator',
  });

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter State Controller & Variabel Sesuai Image 1
  final TextEditingController _searchController = TextEditingController();
  String _selectedJurusan = 'Semua Jurusan';
  String _selectedUniversitas = 'Semua Universitas';
  String _selectedDivisi = 'Semua Divisi';
  String _selectedJenisKelamin = 'Semua Jenis Kelamin';
  DateTime? _tanggalMasuk;
  DateTime? _tanggalSelesai;
  String _selectedTahun = 'Semua Tahun';
  String _selectedStatus = 'Semua Status';
  bool _isFilterExpanded = true;

  // Daftar Pilihan Dropdown
  final List<String> _listJurusan = [
    'Semua Jurusan',
    'Sistem Informasi',
    'Teknik Informatika',
    'Teknik Elektro',
    'Teknik Mesin',
    'Manajemen SDM',
  ];

  final List<String> _listUniversitas = [
    'Semua Universitas',
    'Telkom University',
    'Universitas Diponegoro',
    'Politeknik Negeri Semarang',
    'Universitas Gadjah Mada',
  ];

  final List<String> _listDivisi = [
    'Semua Divisi',
    'SDM & Umum',
    'Sistem Informasi',
    'Pemeliharaan & Enjiniring',
    'Operasi PLTU',
  ];

  final List<String> _listJenisKelamin = [
    'Semua Jenis Kelamin',
    'Laki-laki',
    'Perempuan',
  ];

  final List<String> _listTahun = [
    'Semua Tahun',
    '2026',
    '2025',
    '2024',
    '2023',
  ];

  final List<String> _listStatus = [
    'Semua Status',
    'Aktif',
    'Akan Datang',
    'Selesai',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'mm/dd/yyyy';
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$month/$day/$year';
  }

  Future<void> _pickDate({required bool isMasuk}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.adminCyan,
              onPrimary: Colors.white,
              onSurface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isMasuk) {
          _tanggalMasuk = picked;
        } else {
          _tanggalSelesai = picked;
        }
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _searchController.clear();
      _selectedJurusan = 'Semua Jurusan';
      _selectedUniversitas = 'Semua Universitas';
      _selectedDivisi = 'Semua Divisi';
      _selectedJenisKelamin = 'Semua Jenis Kelamin';
      _tanggalMasuk = null;
      _tanggalSelesai = null;
      _selectedTahun = 'Semua Tahun';
      _selectedStatus = 'Semua Status';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter berhasil direset'),
        backgroundColor: AppColors.adminCyan,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _applyFilter() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Filter diterapkan: ${_searchController.text.isNotEmpty ? _searchController.text : "Semua Data"}',
        ),
        backgroundColor: AppColors.adminCyan,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Konfirmasi Keluar', style: TextStyle(fontSize: 18)),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari Panel Administrator PLTU?',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context),
      body: Column(
        children: [
          // 1. Header Hijau Teal Monitoring Mahasiswa PKL
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
          ),

          // 2. Konten Utama Dashboard yang Dapat Di-scroll
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Card: Dashboard Admin
                  AdminDashboardWidgets.buildTitleCard(),
                  const SizedBox(height: 14),

                  // Filter Data Mahasiswa Card (Sesuai Image 1)
                  _buildFilterCard(),
                  const SizedBox(height: 16),

                  // 4 Summary Stat Cards (Magang Hari Ini, Total Mahasiswa, Akan Datang, Divisi)
                  AdminDashboardWidgets.buildStatCards(
                    magangHariIni: 2,
                    totalMahasiswa: 2,
                    akanDatang: 0,
                    divisiTerlibat: 2,
                  ),
                  const SizedBox(height: 16),

                  // Grafik 1: Jumlah Mahasiswa per Divisi (Image 2)
                  AdminDashboardWidgets.buildDivisiBarChartCard(),
                  const SizedBox(height: 16),

                  // Grafik 2: Status Magang (Donut Chart - Image 2)
                  AdminDashboardWidgets.buildStatusDonutChartCard(),
                  const SizedBox(height: 16),

                  // Grafik 3: Sebaran Mahasiswa per Universitas (Image 3)
                  AdminDashboardWidgets.buildUniversitasBarChartCard(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),

    );
  }

  // ==========================================
  // KARTU FILTER DATA MAHASISWA (Sesuai Image 1)
  // ==========================================
  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kartu Filter dengan Toggle Expand
          InkWell(
            onTap: () => setState(() => _isFilterExpanded = !_isFilterExpanded),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.adminCyanLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.filter_alt_outlined,
                    color: AppColors.adminCyan,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter Data Mahasiswa',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Gunakan filter untuk mencari data mahasiswa.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _isFilterExpanded ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0xFF64748B),
                ),
              ],
            ),
          ),

          if (_isFilterExpanded) ...[
            const SizedBox(height: 16),
            const Divider(color: Color(0xFFE2E8F0)),
            const SizedBox(height: 12),

            // 1. Pencarian
            _buildFieldLabel('Pencarian'),
            TextField(
              controller: _searchController,
              style: const TextStyle(fontSize: 13),
              decoration: _inputDecoration(
                hint: 'Nama / NIM...',
                suffixIcon: Icons.search,
              ),
            ),
            const SizedBox(height: 12),

            // 2. Jurusan
            _buildFieldLabel('Jurusan'),
            _buildDropdown(
              value: _selectedJurusan,
              items: _listJurusan,
              onChanged: (val) => setState(() => _selectedJurusan = val!),
            ),
            const SizedBox(height: 12),

            // 3. Universitas
            _buildFieldLabel('Universitas'),
            _buildDropdown(
              value: _selectedUniversitas,
              items: _listUniversitas,
              onChanged: (val) => setState(() => _selectedUniversitas = val!),
            ),
            const SizedBox(height: 12),

            // 4. Divisi
            _buildFieldLabel('Divisi'),
            _buildDropdown(
              value: _selectedDivisi,
              items: _listDivisi,
              onChanged: (val) => setState(() => _selectedDivisi = val!),
            ),
            const SizedBox(height: 12),

            // 5. Jenis Kelamin
            _buildFieldLabel('Jenis Kelamin'),
            _buildDropdown(
              value: _selectedJenisKelamin,
              items: _listJenisKelamin,
              onChanged: (val) => setState(() => _selectedJenisKelamin = val!),
            ),
            const SizedBox(height: 12),

            // 6. Tanggal Masuk & Tanggal Selesai
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Tanggal Masuk'),
                      InkWell(
                        onTap: () => _pickDate(isMasuk: true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDate(_tanggalMasuk),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _tanggalMasuk != null ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
                                ),
                              ),
                              const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF64748B)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Tanggal Selesai'),
                      InkWell(
                        onTap: () => _pickDate(isMasuk: false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDate(_tanggalSelesai),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _tanggalSelesai != null ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
                                ),
                              ),
                              const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF64748B)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 7. Tahun & Status Magang
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Tahun'),
                      _buildDropdown(
                        value: _selectedTahun,
                        items: _listTahun,
                        onChanged: (val) => setState(() => _selectedTahun = val!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Status Magang'),
                      _buildDropdown(
                        value: _selectedStatus,
                        items: _listStatus,
                        onChanged: (val) => setState(() => _selectedStatus = val!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Tombol Aksi: Reset & Terapkan Filter
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: _resetFilter,
                  icon: const Icon(Icons.refresh, size: 16, color: Color(0xFF64748B)),
                  label: const Text('Reset', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _applyFilter,
                  icon: const Icon(Icons.filter_alt, size: 16),
                  label: const Text('Terapkan Filter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminCyan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: _inputDecoration(),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            style: const TextStyle(fontSize: 12.5),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  InputDecoration _inputDecoration({String? hint, IconData? suffixIcon}) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
      suffixIcon: suffixIcon != null ? Icon(suffixIcon, size: 18, color: const Color(0xFF64748B)) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
      ),
    );
  }
}
