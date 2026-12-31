import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';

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

  // Filter state ('' means all).
  final TextEditingController _searchController = TextEditingController();
  String _selectedJurusan = '';
  String _selectedUniversitas = '';
  String _selectedDivisi = '';
  String _selectedJenisKelamin = '';
  DateTime? _tanggalMasuk;
  DateTime? _tanggalSelesai;
  String _selectedTahun = '';
  String _selectedStatus = '';
  bool _isFilterExpanded = false;

  ReferensiAdmin? _ref;
  DashboardAdmin? _data;
  String? _error;
  bool _memuat = true;

  List<(String, String)> _opsi(List<ItemRef>? data, String semua) => [
    ('', semua),
    ...?data?.map((e) => ('${e.id}', e.nama)),
  ];
  List<(String, String)> get _listJurusan =>
      _opsi(_ref?.jurusan, 'Semua Jurusan');
  List<(String, String)> get _listUniversitas =>
      _opsi(_ref?.universitas, 'Semua Universitas');
  List<(String, String)> get _listDivisi => _opsi(_ref?.divisi, 'Semua Divisi');
  final List<(String, String)> _listJenisKelamin = const [
    ('', 'Semua Jenis Kelamin'),
    ('Laki-laki', 'Laki-laki'),
    ('Perempuan', 'Perempuan'),
  ];
  List<(String, String)> get _listTahun => [
    ('', 'Semua Tahun'),
    for (var t = DateTime.now().year + 1; t >= 2023; t--) ('$t', '$t'),
  ];
  final List<(String, String)> _listStatus = const [
    ('', 'Semua Status'),
    ('Sedang Magang', 'Aktif'),
    ('Akan Magang', 'Akan Datang'),
    ('Selesai Magang', 'Selesai'),
    ('Menunggu Verifikasi', 'Menunggu Verifikasi'),
  ];

  Map<String, dynamic> get _filter => {
    'search': _searchController.text.trim(),
    'jurusan_id': _selectedJurusan,
    'universitas_id': _selectedUniversitas,
    'divisi_id': _selectedDivisi,
    'jenis_kelamin': _selectedJenisKelamin,
    'tahun': _selectedTahun,
    'status': _selectedStatus,
    if (_tanggalMasuk != null)
      'tanggal_mulai': DateFormat('yyyy-MM-dd').format(_tanggalMasuk!),
    if (_tanggalSelesai != null)
      'tanggal_selesai': DateFormat('yyyy-MM-dd').format(_tanggalSelesai!),
  };

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final ref = _ref ?? await AdminService.referensi();
      final data = await AdminService.dashboard(filter: _filter);
      if (!mounted) return;
      setState(() {
        _ref = ref;
        _data = data;
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _memuat = false;
      });
    }
  }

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
      _selectedJurusan = '';
      _selectedUniversitas = '';
      _selectedDivisi = '';
      _selectedJenisKelamin = '';
      _tanggalMasuk = null;
      _tanggalSelesai = null;
      _selectedTahun = '';
      _selectedStatus = '';
    });
    _muat();
    AdminUi.pesan(context, 'Filter berhasil direset');
  }

  void _applyFilter() {
    FocusScope.of(context).unfocus();
    _muat();
  }

  void _confirmLogout() => AdminUi.keluar(context);

  Widget _konten() {
    if (_memuat && _data == null) return AdminUi.memuat();
    if (_error != null && _data == null) return AdminUi.gagal(_error!, _muat);
    final d = _data!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_memuat)
          const LinearProgressIndicator(
            color: AppColors.adminCyan,
            minHeight: 2,
          ),
        if (d.angka('menunggu_verifikasi') > 0) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFCD34D)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.pending_actions_rounded,
                  color: Color(0xFFD97706),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${d.angka('menunggu_verifikasi')} pendaftaran menunggu verifikasi. Buka menu Data Mahasiswa untuk menerima atau menolak.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF92400E),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        AdminDashboardWidgets.buildStatCards(
          magangHariIni: d.angka('magang_hari_ini'),
          totalMahasiswa: d.angka('total_mahasiswa'),
          akanDatang: d.angka('akan_datang'),
          divisiTerlibat: d.angka('divisi_terlibat'),
          belumSelesai: d.angka('belum_selesai'),
        ),
        const SizedBox(height: 16),

        AdminDashboardWidgets.buildDivisiBarChartCard(data: d.chartDivisi),
        const SizedBox(height: 16),

        AdminDashboardWidgets.buildStatusDonutChartCard(
          aktif: d.angka('magang_hari_ini'),
          akanDatang: d.angka('akan_datang'),
          selesai: d.angka('selesai'),
        ),
        const SizedBox(height: 16),

        AdminDashboardWidgets.buildUniversitasBarChartCard(
          data: d.chartUniversitas,
        ),
        const SizedBox(height: 24),
      ],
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
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: _muat,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 16.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AdminDashboardWidgets.buildTitleCard(),
                    const SizedBox(height: 14),

                    _buildFilterCard(),
                    const SizedBox(height: 16),

                    _konten(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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

            _buildFieldLabel('Jurusan'),
            _buildDropdown(
              value: _selectedJurusan,
              items: _listJurusan,
              onChanged: (val) => setState(() => _selectedJurusan = val!),
            ),
            const SizedBox(height: 12),

            _buildFieldLabel('Universitas'),
            _buildDropdown(
              value: _selectedUniversitas,
              items: _listUniversitas,
              onChanged: (val) => setState(() => _selectedUniversitas = val!),
            ),
            const SizedBox(height: 12),

            _buildFieldLabel('Divisi'),
            _buildDropdown(
              value: _selectedDivisi,
              items: _listDivisi,
              onChanged: (val) => setState(() => _selectedDivisi = val!),
            ),
            const SizedBox(height: 12),

            _buildFieldLabel('Jenis Kelamin'),
            _buildDropdown(
              value: _selectedJenisKelamin,
              items: _listJenisKelamin,
              onChanged: (val) => setState(() => _selectedJenisKelamin = val!),
            ),
            const SizedBox(height: 12),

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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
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
                                  color: _tanggalMasuk != null
                                      ? const Color(0xFF1E293B)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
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
                                  color: _tanggalSelesai != null
                                      ? const Color(0xFF1E293B)
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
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
                        onChanged: (val) =>
                            setState(() => _selectedTahun = val!),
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
                        onChanged: (val) =>
                            setState(() => _selectedStatus = val!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: _resetFilter,
                  icon: const Icon(
                    Icons.refresh,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  label: const Text(
                    'Reset',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _applyFilter,
                  icon: const Icon(Icons.filter_alt, size: 16),
                  label: const Text(
                    'Terapkan Filter',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminCyan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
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
    required List<(String, String)> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$value${items.length}'),
      initialValue: items.any((e) => e.$1 == value) ? value : '',
      isExpanded: true,
      decoration: _inputDecoration(),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item.$1,
          child: Text(
            item.$2,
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
      suffixIcon: suffixIcon != null
          ? Icon(suffixIcon, size: 18, color: const Color(0xFF64748B))
          : null,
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
