import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import '../login/login_page.dart';

class DokumenVerifikasiPage extends StatefulWidget {
  const DokumenVerifikasiPage({super.key});

  @override
  State<DokumenVerifikasiPage> createState() => _DokumenVerifikasiPageState();
}

class _DokumenVerifikasiPageState extends State<DokumenVerifikasiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter controllers & states (Sesuai Image 1)
  final _searchCtrl = TextEditingController();
  DateTime? _tglMulai;
  DateTime? _tglSelesai;
  String _selectedStatus = 'Semua Status';
  String _selectedUniversitas = 'Semua Universitas';
  String _selectedJurusan = 'Semua Jurusan';
  String _selectedDivisi = 'Semua Divisi';
  String _selectedJenisKelamin = 'Semua';
  String _selectedUrutan = 'Terbaru Ditambahkan';

  final List<String> _listStatus = ['Semua Status', 'Pending', 'Terverifikasi', 'Ditolak'];
  final List<String> _listUniversitas = [
    'Semua Universitas',
    'Telkom University',
    'Universitas Diponegoro',
    'Politeknik Negeri Semarang',
    'Universitas Gadjah Mada',
  ];
  final List<String> _listJurusan = [
    'Semua Jurusan',
    'S1 Sistem Informasi',
    'S1 Informatika',
    'Teknik Elektro',
    'Teknik Mesin',
  ];
  final List<String> _listDivisi = [
    'Semua Divisi',
    'SDM & Umum',
    'Sistem Informasi',
    'Pemeliharaan & Enjiniring',
    'Operasi PLTU',
  ];
  final List<String> _listJenisKelamin = ['Semua', 'Laki-laki', 'Perempuan'];
  final List<String> _listUrutan = ['Terbaru Ditambahkan', 'Nama (A-Z)', 'NIM'];

  // Data Dokumen Mahasiswa (Sesuai Image 2)
  late List<Map<String, dynamic>> _dataDokumen;

  @override
  void initState() {
    super.initState();
    _dataDokumen = [
      {
        'nim': '2311102002',
        'nama': 'Siti Nurhaliza',
        'universitas': 'Telkom University',
        'prodi': 'S1 Sistem Informasi',
        'divisi': 'SDM & Umum',
        'email': 'siti.nurhaliza@pltu.com',
        'status': 'Pending',
        'suratBalasan': null,
      },
      {
        'nim': '2311102001',
        'nama': 'Rian Pratama',
        'universitas': 'Telkom University',
        'prodi': 'S1 Informatika',
        'divisi': 'Sistem Informasi',
        'email': 'rian.pratama@pltu.com',
        'status': 'Pending',
        'suratBalasan': null,
      },
    ];
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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

  String _formatDate(DateTime? d) {
    if (d == null) return 'Pilih Tanggal';
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$year-$month-$day';
  }

  Future<void> _pickDate({required bool isMulai}) async {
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
        if (isMulai) {
          _tglMulai = picked;
        } else {
          _tglSelesai = picked;
        }
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _searchCtrl.clear();
      _tglMulai = null;
      _tglSelesai = null;
      _selectedStatus = 'Semua Status';
      _selectedUniversitas = 'Semua Universitas';
      _selectedJurusan = 'Semua Jurusan';
      _selectedDivisi = 'Semua Divisi';
      _selectedJenisKelamin = 'Semua';
      _selectedUrutan = 'Terbaru Ditambahkan';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter dokumen berhasil direset'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Modal Dialog Upload Surat Balasan Sesuai Image 3
  void _bukaModalUploadBalasan(int index) {
    final mhs = _dataDokumen[index];
    String? selectedFile = mhs['suratBalasan'];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              backgroundColor: Colors.white,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Modal: Judul & Close Button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Upload Surat Balasan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20, color: AppColors.textGrey),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Student Info Box Sesuai Image 3
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceGrey,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mhs['nama'] ?? '',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              mhs['email'] ?? '',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Label Input File
                      const Text(
                        'Surat Balasan (PDF)',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Dotted Upload Box Sesuai Image 3
                      InkWell(
                        onTap: () {
                          setModalState(() {
                            selectedFile = 'Surat_Balasan_${mhs['nim']}.pdf';
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('File PDF surat balasan dipilih'),
                              duration: Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceGrey.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selectedFile != null ? AppColors.adminCyan : AppColors.cardBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.adminCyanLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.picture_as_pdf,
                                  color: AppColors.adminCyan,
                                  size: 30,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                selectedFile ?? 'Klik untuk memilih file PDF',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: selectedFile != null ? AppColors.adminCyan : AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Maksimal ukuran 4 MB',
                                style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Action Buttons Sesuai Image 3: Batal & Simpan & Kirim
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textDark,
                              side: const BorderSide(color: AppColors.cardBorder),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Batal'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _dataDokumen[index]['status'] = 'Terverifikasi';
                                _dataDokumen[index]['suratBalasan'] = selectedFile ?? 'Surat_Balasan.pdf';
                              });
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Surat balasan untuk ${mhs['nama']} berhasil dikirim!'),
                                  backgroundColor: AppColors.adminCyan,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: const Icon(Icons.send_rounded, size: 16),
                            label: const Text('Simpan & Kirim'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.adminCyan,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  int get _terverifikasiCount => _dataDokumen.where((d) => d['status'] == 'Terverifikasi').length;
  int get _pendingCount => _dataDokumen.where((d) => d['status'] == 'Pending').length;

  List<Map<String, dynamic>> get _filteredDokumen {
    final query = _searchCtrl.text.toLowerCase().trim();
    return _dataDokumen.where((d) {
      final matchesSearch = query.isEmpty ||
          d['nama'].toString().toLowerCase().contains(query) ||
          d['nim'].toString().toLowerCase().contains(query) ||
          d['universitas'].toString().toLowerCase().contains(query);
      final matchesStatus = _selectedStatus == 'Semua Status' || d['status'] == _selectedStatus;
      final matchesUniv = _selectedUniversitas == 'Semua Universitas' || d['universitas'] == _selectedUniversitas;
      final matchesJurusan = _selectedJurusan == 'Semua Jurusan' || d['prodi'] == _selectedJurusan;
      final matchesDivisi = _selectedDivisi == 'Semua Divisi' || d['divisi'] == _selectedDivisi;

      return matchesSearch && matchesStatus && matchesUniv && matchesJurusan && matchesDivisi;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredDokumen;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'dokumen_verification'),
      body: Column(
        children: [
          // 1. TopBar Presisi dengan Logo PLN Indonesia Power (Sesuai Permintaan)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Dokumen Verifikasi',
            subtitle: 'Kelola, verifikasi, dan kirim surat balasan mahasiswa PKL',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          // 2. Konten Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==========================================
                  // 3 SUMMARY STAT CARDS (Sesuai Image 1)
                  // ==========================================
                  _buildSummaryCards(),
                  const SizedBox(height: 16),

                  // ==========================================
                  // CARD: FILTER DOKUMEN (Sesuai Image 1)
                  // ==========================================
                  _buildFilterCard(),
                  const SizedBox(height: 18),

                  // ==========================================
                  // CARD: DATA DOKUMEN MAHASISWA (Sesuai Image 2)
                  // ==========================================
                  _buildDataDokumenTableCard(filtered),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 650;
        final countVerif = _terverifikasiCount.toString().padLeft(2, '0');
        final countPending = _pendingCount.toString().padLeft(2, '0');
        final countTotal = _dataDokumen.length.toString().padLeft(2, '0');

        final cards = [
          _statCard(
            title: 'Dokumen Terverifikasi',
            value: countVerif,
            subtitle: 'Mahasiswa telah diverifikasi',
            icon: Icons.check_circle_outline,
            iconColor: const Color(0xFF10B981),
            iconBg: const Color(0xFFECFDF5),
          ),
          _statCard(
            title: 'Belum Terverifikasi',
            value: countPending,
            subtitle: 'Menunggu surat balasan',
            icon: Icons.warning_amber_rounded,
            iconColor: const Color(0xFFF59E0B),
            iconBg: const Color(0xFFFFFBEB),
          ),
          _statCard(
            title: 'Total Mahasiswa',
            value: countTotal,
            subtitle: 'Data mahasiswa ditampilkan',
            icon: Icons.groups_outlined,
            iconColor: AppColors.adminCyan,
            iconBg: AppColors.adminCyanLight,
          ),
        ];

        if (isWide) {
          return Row(
            children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 5), child: c))).toList(),
          );
        }
        return Column(
          children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c)).toList(),
        );
      },
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(color: Color(0x04000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textGrey),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor, size: 26),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(color: Color(0x04000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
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
                child: const Icon(Icons.filter_alt_outlined, color: AppColors.adminCyan, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Dokumen',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    Text(
                      'Saring data mahasiswa berdasarkan kriteria verifikasi',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Pencarian
          _buildInputLabel('Pencarian'),
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(fontSize: 13),
            decoration: _inputDecoration(hint: 'Nama, NIM, Kampus...'),
          ),
          const SizedBox(height: 12),

          // Tanggal Mulai & Tanggal Selesai
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInputLabel('Tanggal Mulai'),
                    InkWell(
                      onTap: () => _pickDate(isMulai: true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatDate(_tglMulai), style: const TextStyle(fontSize: 12, color: AppColors.textDark)),
                            const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textGrey),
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
                    _buildInputLabel('Tanggal Selesai'),
                    InkWell(
                      onTap: () => _pickDate(isMulai: false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatDate(_tglSelesai), style: const TextStyle(fontSize: 12, color: AppColors.textDark)),
                            const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textGrey),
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

          // Status Verifikasi & Universitas
          _buildDropdown('Status Verifikasi', _selectedStatus, _listStatus, (v) => setState(() => _selectedStatus = v!)),
          const SizedBox(height: 12),
          _buildDropdown('Universitas', _selectedUniversitas, _listUniversitas, (v) => setState(() => _selectedUniversitas = v!)),
          const SizedBox(height: 12),
          _buildDropdown('Jurusan', _selectedJurusan, _listJurusan, (v) => setState(() => _selectedJurusan = v!)),
          const SizedBox(height: 12),
          _buildDropdown('Divisi', _selectedDivisi, _listDivisi, (v) => setState(() => _selectedDivisi = v!)),
          const SizedBox(height: 12),
          _buildDropdown('Jenis Kelamin', _selectedJenisKelamin, _listJenisKelamin, (v) => setState(() => _selectedJenisKelamin = v!)),
          const SizedBox(height: 12),
          _buildDropdown('Urutkan Berdasarkan', _selectedUrutan, _listUrutan, (v) => setState(() => _selectedUrutan = v!)),
          const SizedBox(height: 18),

          // Buttons Reset & Terapkan Filter Sesuai Image 1
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: _resetFilter,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Reset Filter'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textDark,
                  side: const BorderSide(color: AppColors.cardBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Filter dokumen diterapkan'),
                      backgroundColor: AppColors.adminCyan,
                      duration: Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.filter_alt, size: 16),
                label: const Text('Terapkan Filter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.adminCyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDataDokumenTableCard(List<Map<String, dynamic>> items) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(color: Color(0x04000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Data Dokumen Mahasiswa',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
          ),
          const SizedBox(height: 2),
          Text(
            '${items.length} mahasiswa ditampilkan',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
          ),
          const SizedBox(height: 14),

          // Horizontal DataTable Sesuai Image 2
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.surfaceGrey),
              horizontalMargin: 12,
              columnSpacing: 18,
              headingTextStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
              dataTextStyle: const TextStyle(fontSize: 12, color: AppColors.textDark),
              columns: const [
                DataColumn(label: Text('No')),
                DataColumn(label: Text('Mahasiswa & NIM')),
                DataColumn(label: Text('Universitas & Prodi')),
                DataColumn(label: Text('Divisi')),
                DataColumn(label: Text('Email')),
                DataColumn(label: Text('Status Dokumen')),
                DataColumn(label: Text('Aksi Dokumen')),
              ],
              rows: items.asMap().entries.map((entry) {
                final idx = entry.key;
                final d = entry.value;
                final isPending = d['status'] == 'Pending';

                return DataRow(
                  cells: [
                    DataCell(Text('${idx + 1}')),
                    // Mahasiswa & NIM
                    DataCell(Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d['nama'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('NIM: ${d['nim'] ?? ''}', style: const TextStyle(fontSize: 11, color: AppColors.adminCyan, fontWeight: FontWeight.w600)),
                      ],
                    )),
                    // Universitas & Prodi
                    DataCell(Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d['universitas'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(d['prodi'] ?? '', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                      ],
                    )),
                    // Divisi
                    DataCell(Text(
                      d['divisi'] ?? '',
                      style: const TextStyle(color: AppColors.adminCyan, fontWeight: FontWeight.bold),
                    )),
                    // Email
                    DataCell(Text(d['email'] ?? '')),
                    // Status Dokumen (Pending / Terverifikasi) Sesuai Image 2
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPending ? const Color(0xFFFEF3C7) : AppColors.activeGreenBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isPending ? const Color(0xFFFDE68A) : AppColors.activeGreen.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isPending ? Icons.access_time : Icons.check_circle_outline,
                            size: 13,
                            color: isPending ? const Color(0xFFD97706) : AppColors.activeGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            d['status'] ?? 'Pending',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isPending ? const Color(0xFFD97706) : AppColors.activeGreen,
                            ),
                          ),
                        ],
                      ),
                    )),
                    // Aksi Dokumen [Upload Balasan] Sesuai Image 2
                    DataCell(ElevatedButton.icon(
                      onPressed: () => _bukaModalUploadBalasan(idx),
                      icon: const Icon(Icons.file_upload_outlined, size: 15),
                      label: const Text('Upload Balasan', style: TextStyle(fontSize: 11.5)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.adminCyan,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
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

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark)),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel(label),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          decoration: _inputDecoration(),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: AppColors.textLightGrey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5)),
    );
  }
}
