import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class TambahMahasiswaPage extends StatefulWidget {
  const TambahMahasiswaPage({super.key});

  @override
  State<TambahMahasiswaPage> createState() => _TambahMahasiswaPageState();
}

class _TambahMahasiswaPageState extends State<TambahMahasiswaPage> {
  // Section 1: Informasi Mahasiswa / Siswa
  final _namaCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  String? _selectedJenisKelamin = 'Laki-laki';
  final _emailCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  String? _selectedPembimbing;

  // Section 2: Informasi Akademik & Penempatan
  String? _selectedUniversitas;
  String? _selectedJurusan;
  String? _selectedDivisi;

  // Section 3: Periode Magang
  DateTime? _tglMulai;
  DateTime? _tglSelesai;

  // Section 4: Dokumen (Dummy state nama file)
  String? _fileSuratPengantar;
  String? _fileProposal;
  String? _fileCV;

  final List<String> _listJenisKelamin = ['Laki-laki', 'Perempuan'];
  final List<String> _listPembimbing = [
    'Budi Santoso, S.T.',
    'Kang Cihuy',
    'Ahmad Fauzi, M.T.',
    'Siti Rahmawati, S.Kom.',
  ];
  final List<String> _listUniversitas = [
    'SMK Negeri 1 Adipala',
    'SMK Negeri 2 Cilacap',
    'Telkom University',
    'Universitas Diponegoro',
    'Politeknik Negeri Semarang',
    'Universitas Gadjah Mada',
    'Institut Teknologi Bandung',
  ];
  final List<String> _listJurusan = [
    'Teknik Komputer & Jaringan (TKJ)',
    'Rekayasa Perangkat Lunak (RPL)',
    'Teknik Ketenagalistrikan',
    'Teknik Mesin',
    'S1 Sistem Informasi',
    'S1 Informatika',
    'Teknik Elektro',
    'Manajemen SDM',
  ];
  final List<String> _listDivisi = [
    'SDM & Umum',
    'Sistem Informasi',
    'Pemeliharaan & Enjiniring',
    'Operasi PLTU',
    'K3 & Lingkungan',
  ];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _emailCtrl.dispose();
    _teleponCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'Pilih Tanggal';
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$day/$month/$year';
  }

  String? _getDurasiMagang() {
    if (_tglMulai == null || _tglSelesai == null) return null;
    final diff = _tglSelesai!.difference(_tglMulai!).inDays;
    if (diff <= 0) return 'Tanggal selesai harus setelah tanggal mulai';
    final bulan = (diff / 30).round();
    if (bulan > 0) {
      return '$diff Hari (± $bulan Bulan)';
    }
    return '$diff Hari';
  }

  Future<void> _pickDate({required bool isMulai}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isMulai
          ? (_tglMulai ?? now)
          : (_tglSelesai ?? (_tglMulai ?? now)),
      firstDate: DateTime(2024),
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
        if (isMulai) {
          _tglMulai = picked;
        } else {
          _tglSelesai = picked;
        }
      });
    }
  }

  void _simpanData() {
    if (_namaCtrl.text.trim().isEmpty || _nimCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap lengkapi Nama Lengkap dan NISN/NIM siswa!'),
          backgroundColor: Colors.orangeAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final newMahasiswa = {
      'nama': _namaCtrl.text.trim(),
      'nim': _nimCtrl.text.trim(),
      'jenisKelamin': _selectedJenisKelamin ?? 'Laki-laki',
      'email': _emailCtrl.text.trim().isEmpty
          ? 'siswa@email.com'
          : _emailCtrl.text.trim(),
      'noHp': _teleponCtrl.text.trim().isEmpty
          ? '08123456789'
          : _teleponCtrl.text.trim(),
      'pembimbing': _selectedPembimbing ?? 'Budi Santoso, S.T.',
      'kampus': _selectedUniversitas ?? 'Telkom University',
      'prodi': _selectedJurusan ?? 'S1 Sistem Informasi',
      'divisi': _selectedDivisi ?? 'SDM & Umum',
      'periode': '${_formatDate(_tglMulai)} s.d. ${_formatDate(_tglSelesai)}',
      'status': 'Sedang Magang',
      'suratPengantar': _fileSuratPengantar ?? 'Surat_Pengantar.pdf',
      'proposal': _fileProposal ?? 'Proposal_Magang.pdf',
      'cv': _fileCV ?? 'Curriculum_Vitae.pdf',
    };

    Navigator.pop(context, newMahasiswa);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN & BRANDING INDONESIA POWER
          _buildTopBar(context),

          // 2. KONTEN FORM SCROLLABLE DENGAN LAYOUT MODULAR
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Indikator Langkah Pendaftaran (Stepper Header)
                  _buildStepIndicator(),
                  const SizedBox(height: 16),

                  // CARD 1: INFORMASI MAHASISWA / SISWA (DATA PRIBADI)
                  _buildCard(
                    stepNumber: '1',
                    stepBadge: 'Data Pribadi Siswa',
                    icon: Icons.person_outline_rounded,
                    title: 'Informasi Mahasiswa',
                    subtitle: 'Masukkan identitas dasar mahasiswa.',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputField(
                          label: 'Nama Lengkap Siswa / Mahasiswa *',
                          hint: 'Contoh: Ahmad Rizky Ramadhan',
                          controller: _namaCtrl,
                          prefixIcon: Icons.badge_outlined,
                        ),
                        const SizedBox(height: 14),
                        _buildInputField(
                          label: 'NISN / NIM *',
                          hint: 'Contoh: 2311102005 / 0054231890',
                          controller: _nimCtrl,
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.pin_outlined,
                        ),
                        const SizedBox(height: 14),
                        _buildGenderSelector(),
                        const SizedBox(height: 14),
                        _buildInputField(
                          label: 'Email Aktif',
                          hint: 'contoh: siswa.magang@email.com',
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.alternate_email_rounded,
                        ),
                        const SizedBox(height: 14),
                        _buildInputField(
                          label: 'Nomor WhatsApp / Telepon',
                          hint: 'Contoh: 081234567890',
                          controller: _teleponCtrl,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_android_rounded,
                        ),
                        const SizedBox(height: 14),
                        _buildDropdownField(
                          label: 'Pembimbing Lapangan PLN',
                          hint: 'Pilih Pembimbing Lapangan',
                          value: _selectedPembimbing,
                          items: _listPembimbing,
                          prefixIcon: Icons.supervised_user_circle_outlined,
                          onChanged: (val) =>
                              setState(() => _selectedPembimbing = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // CARD 2: INFORMASI AKADEMIK & PENEMPATAN
                  _buildCard(
                    stepNumber: '2',
                    stepBadge: 'Unit & Divisi Kerja',
                    icon: Icons.school_outlined,
                    title: 'Informasi Akademik & Penempatan',
                    subtitle:
                        'Tentukan universitas, jurusan, dan divisi mahasiswa.',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDropdownField(
                          label: 'Asal Sekolah / Universitas',
                          hint: 'Pilih Asal Sekolah / Kampus',
                          value: _selectedUniversitas,
                          items: _listUniversitas,
                          prefixIcon: Icons.account_balance_outlined,
                          onChanged: (val) =>
                              setState(() => _selectedUniversitas = val),
                        ),
                        const SizedBox(height: 14),
                        _buildDropdownField(
                          label: 'Jurusan / Program Keahlian',
                          hint: 'Pilih Jurusan',
                          value: _selectedJurusan,
                          items: _listJurusan,
                          prefixIcon: Icons.menu_book_outlined,
                          onChanged: (val) =>
                              setState(() => _selectedJurusan = val),
                        ),
                        const SizedBox(height: 14),
                        _buildDropdownField(
                          label: 'Divisi Penempatan di PLN UBP Adipala',
                          hint: 'Pilih Divisi Penempatan',
                          value: _selectedDivisi,
                          items: _listDivisi,
                          prefixIcon: Icons.apartment_outlined,
                          onChanged: (val) =>
                              setState(() => _selectedDivisi = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // CARD 3: PERIODE MAGANG / PKL
                  _buildCard(
                    stepNumber: '3',
                    stepBadge: 'Jadwal & Durasi',
                    icon: Icons.calendar_month_outlined,
                    title: 'Periode Magang',
                    subtitle: 'Tentukan periode pelaksanaan kegiatan PKL.',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth > 500) {
                              return Row(
                                children: [
                                  Expanded(
                                    child: _buildDatePickerField(
                                      label: 'Tanggal Mulai Magang',
                                      date: _tglMulai,
                                      onTap: () => _pickDate(isMulai: true),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: _buildDatePickerField(
                                      label: 'Tanggal Selesai Magang',
                                      date: _tglSelesai,
                                      onTap: () => _pickDate(isMulai: false),
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              return Column(
                                children: [
                                  _buildDatePickerField(
                                    label: 'Tanggal Mulai Magang',
                                    date: _tglMulai,
                                    onTap: () => _pickDate(isMulai: true),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildDatePickerField(
                                    label: 'Tanggal Selesai Magang',
                                    date: _tglSelesai,
                                    onTap: () => _pickDate(isMulai: false),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                        if (_getDurasiMagang() != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.adminCyanLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.adminCyan.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.timer_outlined,
                                  color: AppColors.adminCyan,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Estimasi Durasi Magang',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.adminCyan,
                                        ),
                                      ),
                                      Text(
                                        _getDurasiMagang()!,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // CARD 4: DOKUMEN PERSYARATAN MAGANG
                  _buildCard(
                    stepNumber: '4',
                    stepBadge: 'Administrasi',
                    icon: Icons.folder_open_outlined,
                    title: 'Dokumen Persyaratan Magang',
                    subtitle:
                        'Unggah dokumen dalam format PDF, DOC, atau DOCX dengan ukuran maksimal 4MB per file.',
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildUploadCard(
                          label: 'Surat Pengantar Sekolah / Kampus',
                          fileName: _fileSuratPengantar,
                          buttonLabel: 'Unggah Surat Pengantar (PDF)',
                          icon: Icons.description_outlined,
                          onPick: () {
                            setState(
                              () => _fileSuratPengantar =
                                  'Surat_Pengantar_Sekolah.pdf',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Surat Pengantar berhasil dipilih',
                                ),
                              ),
                            );
                          },
                          onClear: () =>
                              setState(() => _fileSuratPengantar = null),
                        ),
                        const SizedBox(height: 14),
                        _buildUploadCard(
                          label: 'Proposal Magang / PKL',
                          fileName: _fileProposal,
                          buttonLabel: 'Unggah Proposal Magang (PDF)',
                          icon: Icons.assignment_outlined,
                          onPick: () {
                            setState(
                              () => _fileProposal = 'Proposal_Magang_Siswa.pdf',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Proposal Magang berhasil dipilih',
                                ),
                              ),
                            );
                          },
                          onClear: () => setState(() => _fileProposal = null),
                        ),
                        const SizedBox(height: 14),
                        _buildUploadCard(
                          label: 'Curriculum Vitae (CV) / Portofolio',
                          fileName: _fileCV,
                          buttonLabel: 'Unggah CV Siswa (PDF)',
                          icon: Icons.badge_outlined,
                          onPick: () {
                            setState(
                              () => _fileCV = 'Curriculum_Vitae_Siswa.pdf',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('CV Siswa berhasil dipilih'),
                              ),
                            );
                          },
                          onClear: () => setState(() => _fileCV = null),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // KOTAK RINGKASAN PERSYARATAN & KETENTUAN
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Color(0xFF64748B),
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Pastikan data biodata siswa dan dokumen persyaratan telah sesuai dengan berkas fisik resmi sebelum menyimpan data ke dalam sistem.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF475569),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // TOMBOL AKSI: BATAL & SIMPAN DATA
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: const Text('Batal'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton.icon(
                          onPressed: _simpanData,
                          icon: const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 18,
                          ),
                          label: const Text(
                            'Simpan Data Siswa',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.adminCyan,
                            foregroundColor: Colors.white,
                            elevation: 1,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TOPBAR MODERN DENGAN LOGO PLN INDONESIA POWER
  // ==========================================
  Widget _buildTopBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Baris 1: Tombol Kembali + Logo PLN + Identitas Perusahaan
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: AppColors.textDark,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Logo PLN Indonesia Power
                  Image.asset(
                    'assets/logo-pln.png',
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),

                  // Tag Unit UBP Adipala
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.adminCyanLight,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.adminCyan.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt, color: AppColors.adminCyan, size: 13),
                        SizedBox(width: 4),
                        Text(
                          'UBP ADIPALA',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.adminCyan,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Baris 2: Judul Halaman & Deskripsi
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tambah Siswa Magang',
                          style: TextStyle(
                            color: AppColors.textDark,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Lengkapi data siswa untuk dipantau selama pelaksanaan PKL.',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 11.5,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.adminCyanLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.adminCyan.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_add_alt_1,
                          color: AppColors.adminCyan,
                          size: 14,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Baru',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.adminCyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // STEPPER PROGRESS BANNER
  // ==========================================
  Widget _buildStepIndicator() {
    final steps = [
      {'num': '1', 'title': 'Biodata'},
      {'num': '2', 'title': 'Penempatan'},
      {'num': '3', 'title': 'Periode'},
      {'num': '4', 'title': 'Berkas'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.adminCyanLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      steps[i]['num']!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.adminCyan,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      steps[i]['title']!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (i < steps.length - 1)
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: Color(0xFFCBD5E1),
              ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // CARD SECTION MODULAR
  // ==========================================
  Widget _buildCard({
    required String stepNumber,
    required String stepBadge,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget content,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.adminCyanLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.adminCyan, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            stepBadge,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 14),

          // Konten Form Field
          content,
        ],
      ),
    );
  }

  // ==========================================
  // INPUT TEXT FIELD
  // ==========================================
  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    IconData? prefixIcon,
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
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: const Color(0xFF64748B), size: 18)
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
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

  // ==========================================
  // GENDER SELECTOR CHIPS
  // ==========================================
  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jenis Kelamin *',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: _listJenisKelamin.map((jk) {
            final isSelected = _selectedJenisKelamin == jk;
            final isMale = jk == 'Laki-laki';
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: isMale ? 8.0 : 0),
                child: InkWell(
                  onTap: () => setState(() => _selectedJenisKelamin = jk),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.adminCyanLight
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.adminCyan
                            : const Color(0xFFCBD5E1),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isMale ? Icons.male_rounded : Icons.female_rounded,
                          size: 16,
                          color: isSelected
                              ? AppColors.adminCyan
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            jk,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.adminCyan
                                  : const Color(0xFF334155),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ==========================================
  // DROPDOWN FIELD
  // ==========================================
  Widget _buildDropdownField({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    IconData? prefixIcon,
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
          initialValue: value,
          isExpanded: true,
          style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: const Color(0xFF64748B), size: 18)
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.adminCyan,
                width: 1.5,
              ),
            ),
          ),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  // ==========================================
  // DATE PICKER FIELD
  // ==========================================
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
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: date != null
                    ? AppColors.adminCyan
                    : const Color(0xFFCBD5E1),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 17,
                      color: date != null
                          ? AppColors.adminCyan
                          : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatDate(date),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: date != null
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: date == null
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Ubah',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: date != null
                        ? AppColors.adminCyan
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // UPLOAD CARD DOKUMEN DENGAN STATUS AKTIF
  // ==========================================
  Widget _buildUploadCard({
    required String label,
    required String? fileName,
    required String buttonLabel,
    required IconData icon,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    final hasFile = fileName != null;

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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: hasFile ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: hasFile
                  ? const Color(0xFF86EFAC)
                  : const Color(0xFFCBD5E1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: hasFile
                      ? const Color(0xFFDCFCE7)
                      : AppColors.adminCyanLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  hasFile ? Icons.check_circle_rounded : icon,
                  color: hasFile
                      ? const Color(0xFF16A34A)
                      : AppColors.adminCyan,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName ?? buttonLabel,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: hasFile
                            ? const Color(0xFF15803D)
                            : const Color(0xFF334155),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasFile
                          ? 'Berkas siap diunggah (PDF / DOC maks. 4MB)'
                          : 'Format PDF, DOC, DOCX • Maksimal 4MB',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: hasFile
                            ? const Color(0xFF16A34A)
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (hasFile)
                IconButton(
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.dangerRed,
                    size: 20,
                  ),
                  tooltip: 'Hapus Berkas',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              else
                OutlinedButton(
                  onPressed: onPick,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.adminCyan,
                    side: const BorderSide(color: AppColors.adminCyan),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Pilih File',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
