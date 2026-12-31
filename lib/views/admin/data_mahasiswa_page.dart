import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'detail_verifikasi_mahasiswa_page.dart';
import 'tambah_mahasiswa_page.dart';

class DataMahasiswaPage extends StatefulWidget {
  const DataMahasiswaPage({super.key});

  @override
  State<DataMahasiswaPage> createState() => _DataMahasiswaPageState();
}

class _DataMahasiswaPageState extends State<DataMahasiswaPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter state ('' means all).
  final _searchCtrl = TextEditingController();
  String _selectedJurusan = '';
  String _selectedUniversitas = '';
  String _selectedDivisi = '';
  String _selectedJenisKelamin = '';
  DateTime? _tglMasuk;
  DateTime? _tglSelesai;
  String _selectedTahun = '';
  String _selectedStatus = '';
  String _selectedUrutan = 'terbaru';

  ReferensiAdmin? _ref;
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
    ('Menunggu Verifikasi', 'Menunggu Verifikasi'),
    ('Sedang Magang', 'Sedang Magang'),
    ('Akan Magang', 'Akan Datang'),
    ('Selesai Magang', 'Selesai'),
    ('Ditolak', 'Ditolak'),
  ];
  final List<(String, String)> _listUrutan = const [
    ('terbaru', 'Terbaru Ditambahkan'),
    ('terlama', 'Terlama Ditambahkan'),
    ('nama_asc', 'Nama (A-Z)'),
    ('nama_desc', 'Nama (Z-A)'),
    ('mulai_asc', 'Tanggal Mulai (Terdekat)'),
    ('selesai_desc', 'Tanggal Selesai (Terlama)'),
  ];

  final List<Map<String, dynamic>> _mahasiswaList = [];
  int _page = 1;
  int _total = 0;
  int _menunggu = 0;
  bool _adaLagi = false;
  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Map<String, dynamic> get _filter => {
    'search': _searchCtrl.text.trim(),
    'jurusan_id': _selectedJurusan,
    'universitas_id': _selectedUniversitas,
    'divisi_id': _selectedDivisi,
    'jenis_kelamin': _selectedJenisKelamin,
    'tahun': _selectedTahun,
    'status': _selectedStatus,
    'sort': _selectedUrutan,
    if (_tglMasuk != null)
      'tanggal_mulai': DateFormat('yyyy-MM-dd').format(_tglMasuk!),
    if (_tglSelesai != null)
      'tanggal_selesai': DateFormat('yyyy-MM-dd').format(_tglSelesai!),
  };

  Future<void> _muat({bool lanjut = false}) async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      _ref ??= await AdminService.referensi();
      final page = lanjut ? _page + 1 : 1;
      final h = await AdminService.dataMahasiswa(page: page, filter: _filter);
      if (!mounted) return;
      setState(() {
        if (!lanjut) _mahasiswaList.clear();
        _mahasiswaList.addAll(h.items.map(AdminUi.mapPengajuan));
        _page = page;
        _total = h.total;
        _menunggu = (h.meta['menunggu_verifikasi'] as num?)?.toInt() ?? 0;
        _adaLagi = h.adaLagi;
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
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'mm/dd/yyyy';
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$month/$day/$year';
  }

  Future<void> _pickDate({required bool isMasuk}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.adminCyan,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isMasuk) {
          _tglMasuk = picked;
        } else {
          _tglSelesai = picked;
        }
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _searchCtrl.clear();
      _selectedJurusan = '';
      _selectedUniversitas = '';
      _selectedDivisi = '';
      _selectedJenisKelamin = '';
      _tglMasuk = null;
      _tglSelesai = null;
      _selectedTahun = '';
      _selectedStatus = '';
      _selectedUrutan = 'terbaru';
    });
    _muat();
    AdminUi.pesan(context, 'Filter berhasil direset');
  }

  void _applyFilter() {
    FocusScope.of(context).unfocus();
    _muat();
  }

  Future<void> _hapusMahasiswa(int index) async {
    final mhs = _mahasiswaList[index];
    final ok = await AdminUi.konfirmasi(
      context,
      judul: 'Hapus Data Mahasiswa?',
      isi:
          'Seluruh arsip ${mhs['nama']} akan TERHAPUS PERMANEN: pengajuan, akun, presensi, logbook, ketidakhadiran, aduan, nilai, dan berkas. '
          'Riwayat ini tidak akan muncul lagi di rekap/statistik.\n\n'
          'Peserta yang sudah selesai magang otomatis berstatus Alumni dan arsipnya tetap tersimpan — tidak perlu dihapus. '
          'Jika hanya salah input, gunakan Edit. Hapus hanya untuk data yang benar-benar keliru/ganda.',
      tombol: 'Hapus',
    );
    if (!ok || !mounted) return;
    if (await AdminUi.jalankan(
      context,
      () => AdminService.hapusMahasiswa(mhs['id'] as int),
    )) {
      _muat();
    }
  }

  Future<void> _lihatDetailMahasiswa(
    Map<String, dynamic> mhs,
    int index,
  ) async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailVerifikasiMahasiswaPage(mahasiswa: mhs),
      ),
    );
    if (!mounted) return;
    if (updated != null && index < _mahasiswaList.length) {
      setState(() {
        _mahasiswaList[index] = updated;
      });
    }
  }

  void _confirmLogout() => AdminUi.keluar(context);

  @override
  Widget build(BuildContext context) {
    final filtered = _mahasiswaList;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(
        context,
        currentRoute: 'data_mahasiswa',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Data Mahasiswa',
            subtitle: 'Kelola, cari, dan pantau seluruh data mahasiswa magang.',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: _muat,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFilterCard(),
                    const SizedBox(height: 20),

                    _buildDataTableCard(filtered),
                    const SizedBox(height: 30),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.adminCyanLight,
                  borderRadius: BorderRadius.circular(8),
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
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    Text(
                      'Gunakan filter untuk mencari data mahasiswa berdasarkan kriteria tertentu.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildTextField(
            label: 'Pencarian',
            hint: 'Nama / NIM...',
            controller: _searchCtrl,
          ),
          const SizedBox(height: 12),

          _buildDropdownField(
            label: 'Jurusan',
            value: _selectedJurusan,
            items: _listJurusan,
            onChanged: (v) => setState(() => _selectedJurusan = v!),
          ),
          const SizedBox(height: 12),
          _buildDropdownField(
            label: 'Universitas',
            value: _selectedUniversitas,
            items: _listUniversitas,
            onChanged: (v) => setState(() => _selectedUniversitas = v!),
          ),
          const SizedBox(height: 12),

          _buildDropdownField(
            label: 'Divisi',
            value: _selectedDivisi,
            items: _listDivisi,
            onChanged: (v) => setState(() => _selectedDivisi = v!),
          ),
          const SizedBox(height: 12),
          _buildDropdownField(
            label: 'Jenis Kelamin',
            value: _selectedJenisKelamin,
            items: _listJenisKelamin,
            onChanged: (v) => setState(() => _selectedJenisKelamin = v!),
          ),
          const SizedBox(height: 12),

          _buildDatePickerField(
            label: 'Tanggal Masuk',
            date: _tglMasuk,
            onTap: () => _pickDate(isMasuk: true),
          ),
          const SizedBox(height: 12),
          _buildDatePickerField(
            label: 'Tanggal Selesai',
            date: _tglSelesai,
            onTap: () => _pickDate(isMasuk: false),
          ),
          const SizedBox(height: 12),

          _buildDropdownField(
            label: 'Tahun',
            value: _selectedTahun,
            items: _listTahun,
            onChanged: (v) => setState(() => _selectedTahun = v!),
          ),
          const SizedBox(height: 12),
          _buildDropdownField(
            label: 'Status Magang',
            value: _selectedStatus,
            items: _listStatus,
            onChanged: (v) => setState(() => _selectedStatus = v!),
          ),
          const SizedBox(height: 12),
          _buildDropdownField(
            label: 'Urutkan Berdasarkan',
            value: _selectedUrutan,
            items: _listUrutan,
            onChanged: (v) => setState(() => _selectedUrutan = v!),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: _resetFilter,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF475569),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: _applyFilter,
                icon: const Icon(Icons.filter_alt, size: 16),
                label: const Text('Terapkan Filter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.adminCyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDataTableCard(List<Map<String, dynamic>> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 10,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Data Siswa & Mahasiswa',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    'Menampilkan ${_mahasiswaList.length} dari $_total data${_menunggu > 0 ? ' • $_menunggu menunggu verifikasi' : ''}.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton.icon(
                    onPressed: () async {
                      final newMhs = await Navigator.push<Map<String, dynamic>>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TambahMahasiswaPage(),
                        ),
                      );
                      if (!mounted) return;
                      if (newMhs != null) {
                        _ref =
                            null; // newly added universities, majors and divisions also appear in the filters
                        _muat();
                      }
                    },
                    icon: const Icon(Icons.person_add_alt_1, size: 15),
                    label: const Text(
                      'Tambah Siswa',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => AdminUi.pesan(
                      context,
                      'Ekspor Excel tersedia di versi web (menu Data Mahasiswa → Export).',
                    ),
                    icon: const Icon(Icons.file_download_outlined, size: 15),
                    label: const Text(
                      'Ekspor Data',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEAB308),
                      foregroundColor: const Color(0xFF78350F),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_memuat && _mahasiswaList.isEmpty) AdminUi.memuat(),
          if (_error != null && _mahasiswaList.isEmpty)
            AdminUi.gagal(_error!, _muat),
          if (!_memuat && _error == null && _mahasiswaList.isEmpty)
            AdminUi.kosong(
              'Tidak ada data mahasiswa yang cocok dengan filter.',
            ),

          if (_mahasiswaList.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFFF8FAFC),
                ),
                horizontalMargin: 12,
                columnSpacing: 18,
                headingTextStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF475569),
                ),
                dataTextStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF1E293B),
                ),
                columns: const [
                  DataColumn(label: Text('No')),
                  DataColumn(label: Text('NIM')),
                  DataColumn(label: Text('Nama Lengkap')),
                  DataColumn(label: Text('Jenis Kelamin')),
                  DataColumn(label: Text('Universitas')),
                  DataColumn(label: Text('Jurusan')),
                  DataColumn(label: Text('Divisi')),
                  DataColumn(label: Text('Pembimbing Lapangan')),
                  DataColumn(label: Text('Periode Magang')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Aksi')),
                ],
                rows: items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final mhs = entry.value;
                  return DataRow(
                    cells: [
                      DataCell(Text('${index + 1}')),
                      DataCell(Text(mhs['nim'] ?? '')),
                      DataCell(
                        Text(
                          mhs['nama'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(Text(mhs['jenisKelamin'] ?? '')),
                      DataCell(Text(mhs['universitas'] ?? '')),
                      DataCell(Text(mhs['jurusan'] ?? '')),
                      DataCell(Text(mhs['divisi'] ?? '')),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.person,
                              color: AppColors.adminCyan,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mhs['pembimbing'] ?? '',
                              style: const TextStyle(
                                color: AppColors.adminCyan,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text(mhs['periode'] ?? '')),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AdminUi.badgeStatus(mhs['status'] ?? '').$1,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            mhs['status'] ?? '-',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AdminUi.badgeStatus(
                                mhs['status'] ?? '',
                              ).$2,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () => _lihatDetailMahasiswa(mhs, index),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2FE),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.visibility_outlined,
                                  color: Color(0xFF0284C7),
                                  size: 16,
                                ),
                              ),
                            ),
                            // Delete is only offered before the internship starts (internship archives are protected).
                            if (AdminUi.bolehDihapus(
                              mhs['status'] as String?,
                            )) ...[
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => _hapusMahasiswa(index),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFDC2626),
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          if (_adaLagi)
            Center(
              child: TextButton.icon(
                onPressed: _memuat ? null : () => _muat(lanjut: true),
                icon: const Icon(Icons.expand_more, size: 18),
                label: Text(_memuat ? 'Memuat...' : 'Muat lebih banyak'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.adminCyan,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.white,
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
              borderSide: const BorderSide(
                color: AppColors.adminCyan,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<(String, String)> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey('$label$value${items.length}'),
          initialValue: items.any((e) => e.$1 == value)
              ? value
              : items.first.$1,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.white,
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
              borderSide: const BorderSide(
                color: AppColors.adminCyan,
                width: 1.5,
              ),
            ),
          ),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e.$1,
                  child: Text(
                    e.$2,
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDatePickerField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(date),
                  style: TextStyle(
                    fontSize: 13,
                    color: date == null
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF1E293B),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
