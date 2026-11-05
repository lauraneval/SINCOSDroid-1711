import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'detail_verifikasi_mahasiswa_page.dart';
import 'tambah_mahasiswa_page.dart';
import '../login/login_page.dart';
class DataMahasiswaPage extends StatefulWidget {
  const DataMahasiswaPage({super.key});

  @override
  State<DataMahasiswaPage> createState() => _DataMahasiswaPageState();
}

class _DataMahasiswaPageState extends State<DataMahasiswaPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter Controllers & States
  final _searchCtrl = TextEditingController();
  String _selectedJurusan = 'Semua Jurusan';
  String _selectedUniversitas = 'Semua Universitas';
  String _selectedDivisi = 'Semua Divisi';
  String _selectedJenisKelamin = 'Semua Jenis Kelamin';
  DateTime? _tglMasuk;
  DateTime? _tglSelesai;
  String _selectedTahun = 'Semua Tahun';
  String _selectedStatus = 'Semua Status';
  String _selectedUrutan = 'Terbaru Ditambahkan';

  final List<String> _listJurusan = [
    'Semua Jurusan',
    'S1 Sistem Informasi',
    'S1 Informatika',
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
  ];
  final List<String> _listStatus = [
    'Semua Status',
    'Sedang Magang',
    'Selesai',
    'Akan Datang',
  ];
  final List<String> _listUrutan = [
    'Terbaru Ditambahkan',
    'Nama (A-Z)',
    'Nama (Z-A)',
    'NIM',
  ];

  // Data List Mahasiswa (Sesuai Image 2)
  late List<Map<String, dynamic>> _mahasiswaList;

  @override
  void initState() {
    super.initState();
    _mahasiswaList = [
      {
        'nim': '2311102002',
        'nama': 'Siti Nurhaliza',
        'jenisKelamin': 'Perempuan',
        'universitas': 'Telkom University',
        'jurusan': 'S1 Sistem Informasi',
        'divisi': 'SDM & Umum',
        'pembimbing': 'Budi Santoso, S.T.',
        'periode': '01 Oct 2026 s.d. 31 Jan 2027',
        'status': 'Sedang Magang',
        'email': 'siti.nurhaliza@pltu.com',
        'noHp': '081234567802',
        'kontakDarurat': 'Ibu Sri Wahyuni (Orang Tua)',
        'noHpDarurat': '081298765002',
        'tglMulai': '2026-10-01',
        'tglSelesai': '2027-01-31',
        'suratPengantar': 'Belum dilampirkan',
        'proposal': 'Belum dilampirkan',
        'cv': 'Belum dilampirkan',
      },
      {
        'nim': '2311102001',
        'nama': 'Rian Pratama',
        'jenisKelamin': 'Laki-laki',
        'universitas': 'Telkom University',
        'jurusan': 'S1 Informatika',
        'divisi': 'Sistem Informasi',
        'pembimbing': 'Kang Cihuy',
        'periode': '01 Oct 2026 s.d. 31 Jan 2027',
        'status': 'Sedang Magang',
        'email': 'rian.pratama@pltu.com',
        'noHp': '081234567801',
        'kontakDarurat': 'Bpk. Bambang Pratama (Orang Tua)',
        'noHpDarurat': '081298765001',
        'tglMulai': '2026-10-01',
        'tglSelesai': '2027-01-31',
        'suratPengantar': 'Belum dilampirkan',
        'proposal': 'Belum dilampirkan',
        'cv': 'Belum dilampirkan',
      },
    ];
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
      _selectedJurusan = 'Semua Jurusan';
      _selectedUniversitas = 'Semua Universitas';
      _selectedDivisi = 'Semua Divisi';
      _selectedJenisKelamin = 'Semua Jenis Kelamin';
      _tglMasuk = null;
      _tglSelesai = null;
      _selectedTahun = 'Semua Tahun';
      _selectedStatus = 'Semua Status';
      _selectedUrutan = 'Terbaru Ditambahkan';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter berhasil direset'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _applyFilter() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter data mahasiswa diterapkan'),
        backgroundColor: AppColors.adminCyan,
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _hapusMahasiswa(int index) {
    final mhs = _mahasiswaList[index];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Mahasiswa?'),
        content: Text('Apakah Anda yakin ingin menghapus data ${mhs['nama']}? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _mahasiswaList.removeAt(index);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Data ${mhs['nama']} berhasil dihapus'),
                  backgroundColor: AppColors.dangerRed,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _lihatDetailMahasiswa(Map<String, dynamic> mhs, int index) async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailVerifikasiMahasiswaPage(mahasiswa: mhs),
      ),
    );
    if (!mounted) return;
    if (updated != null) {
      setState(() {
        _mahasiswaList[index] = updated;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredMahasiswa {
    final query = _searchCtrl.text.toLowerCase().trim();
    return _mahasiswaList.where((mhs) {
      final matchesSearch = query.isEmpty ||
          mhs['nama'].toString().toLowerCase().contains(query) ||
          mhs['nim'].toString().toLowerCase().contains(query);
      final matchesJurusan = _selectedJurusan == 'Semua Jurusan' || mhs['jurusan'] == _selectedJurusan;
      final matchesUniversitas = _selectedUniversitas == 'Semua Universitas' || mhs['universitas'] == _selectedUniversitas;
      final matchesDivisi = _selectedDivisi == 'Semua Divisi' || mhs['divisi'] == _selectedDivisi;
      final matchesJenisKelamin = _selectedJenisKelamin == 'Semua Jenis Kelamin' || mhs['jenisKelamin'] == _selectedJenisKelamin;
      final matchesStatus = _selectedStatus == 'Semua Status' || mhs['status'] == _selectedStatus;

      return matchesSearch && matchesJurusan && matchesUniversitas && matchesDivisi && matchesJenisKelamin && matchesStatus;
    }).toList();
  }
  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredMahasiswa;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'data_mahasiswa'),
      body: Column(
        children: [
          // TopBar dengan Logo PLN Indonesia Power (Sesuai Dashboard)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Data Mahasiswa',
            subtitle: 'Kelola, cari, dan pantau seluruh data mahasiswa magang.',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          // Konten Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CARD 1: Filter Data Mahasiswa (Sesuai Image 2)
                  _buildFilterCard(),
                  const SizedBox(height: 20),

                  // CARD 2: Tabel Data Mahasiswa (Sesuai Image 2)
                  _buildDataTableCard(filtered),
                  const SizedBox(height: 30),
                ],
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
          // Filter Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.adminCyanLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.filter_alt_outlined, color: AppColors.adminCyan, size: 20),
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
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Baris 1: Pencarian
          _buildTextField(
            label: 'Pencarian',
            hint: 'Nama / NIM...',
            controller: _searchCtrl,
          ),
          const SizedBox(height: 12),

          // Baris 2: Jurusan & Universitas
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

          // Baris 3: Divisi & Jenis Kelamin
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

          // Baris 4: Tanggal Masuk & Tanggal Selesai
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

          // Baris 5: Tahun, Status Magang & Urutkan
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

          // Tombol Reset & Terapkan Filter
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
          // Header Card Tabel dengan Tombol Tambah & Ekspor
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 10,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Data Siswa & Mahasiswa',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    'Menampilkan data siswa / mahasiswa yang terdaftar dalam sistem.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
              // Tombol Tambah Siswa (Teal)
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
                    setState(() {
                      _mahasiswaList.insert(0, {
                        'nim': newMhs['nim'],
                        'nama': newMhs['nama'],
                        'jenisKelamin': newMhs['jenisKelamin'],
                        'universitas': newMhs['kampus'],
                        'jurusan': newMhs['prodi'],
                        'divisi': newMhs['divisi'],
                        'pembimbing': newMhs['pembimbing'],
                        'periode': newMhs['periode'],
                        'status': newMhs['status'],
                        'email': newMhs['email'],
                        'noHp': newMhs['noHp'],
                      });
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Siswa ${newMhs['nama']} berhasil ditambahkan!'),
                        backgroundColor: AppColors.adminCyan,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.person_add_alt_1, size: 15),
                label: const Text('Tambah Siswa', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.adminCyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 8),
              // Tombol Ekspor Data (Kuning Amber)
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Mengekspor data mahasiswa ke format Excel/CSV...'),
                      backgroundColor: Color(0xFFD97706),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.file_download_outlined, size: 15),
                label: const Text('Ekspor Data', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAB308),
                  foregroundColor: const Color(0xFF78350F),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 16),

          // Tabel Scrollable Horizontal
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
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
                    DataCell(Text(
                      mhs['nama'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    )),
                    DataCell(Text(mhs['jenisKelamin'] ?? '')),
                    DataCell(Text(mhs['universitas'] ?? '')),
                    DataCell(Text(mhs['jurusan'] ?? '')),
                    DataCell(Text(mhs['divisi'] ?? '')),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person, color: AppColors.adminCyan, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          mhs['pembimbing'] ?? '',
                          style: const TextStyle(
                            color: AppColors.adminCyan,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )),
                    DataCell(Text(mhs['periode'] ?? '')),
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        mhs['status'] ?? 'Sedang Magang',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF166534),
                        ),
                      ),
                    )),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tombol Lihat Detail (Eye Icon dalam kotak biru muda)
                        InkWell(
                          onTap: () => _lihatDetailMahasiswa(mhs, index),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F2FE),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.visibility_outlined, color: Color(0xFF0284C7), size: 16),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Tombol Hapus (Trash Icon dalam kotak merah muda)
                        InkWell(
                          onTap: () => _hapusMahasiswa(index),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 16),
                          ),
                        ),
                      ],
                    )),
                  ],
                );
              }).toList(),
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
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
            ),
          ),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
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
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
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
                    color: date == null ? const Color(0xFF94A3B8) : const Color(0xFF1E293B),
                  ),
                ),
                const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF64748B)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
