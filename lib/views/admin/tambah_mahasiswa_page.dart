import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../login/login_page.dart';
import 'admin_dashboard_widgets.dart';

class TambahMahasiswaPage extends StatefulWidget {
  const TambahMahasiswaPage({super.key});

  @override
  State<TambahMahasiswaPage> createState() => _TambahMahasiswaPageState();
}

class _TambahMahasiswaPageState extends State<TambahMahasiswaPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Section 1: Biodata Pribadi Mahasiswa
  final _namaCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  String? _selectedJenisKelamin;
  final _emailCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _kontakDaruratCtrl = TextEditingController();
  final _noHpDaruratCtrl = TextEditingController();

  // Section 2: Institusi Asal & Penempatan PLTU
  String? _selectedUniversitas;
  String? _selectedJurusan;
  String? _selectedDivisi;
  String? _selectedPembimbing;
  DateTime? _tglMulai;
  DateTime? _tglSelesai;

  // Section 3: Dokumen Persyaratan (Opsional)
  String? _fileSuratPengantar;
  String? _fileProposal;
  String? _fileCV;

  final List<String> _listJenisKelamin = [
    'Pilih Jenis Kelamin',
    'Laki-laki',
    'Perempuan',
  ];

  final List<String> _listUniversitas = [
    'Pilih Asal Kampus',
    'SMK Negeri 1 Adipala',
    'SMK Negeri 2 Cilacap',
    'Telkom University',
    'Universitas Diponegoro',
    'Politeknik Negeri Semarang',
    'Universitas Gadjah Mada',
    'Institut Teknologi Bandung',
  ];

  final List<String> _listJurusan = [
    'Pilih Program Studi',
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
    'Pilih Divisi Penempatan',
    'SDM & Umum',
    'Sistem Informasi',
    'Pemeliharaan & Enjiniring',
    'Operasi PLTU',
    'K3 & Lingkungan',
  ];

  final List<String> _listPembimbing = [
    '-- Pilih Pembimbing Lapangan --',
    'Budi Santoso, S.T.',
    'Kang Cihuy',
    'Ahmad Fauzi, M.T.',
    'Siti Rahmawati, S.Kom.',
  ];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _emailCtrl.dispose();
    _teleponCtrl.dispose();
    _kontakDaruratCtrl.dispose();
    _noHpDaruratCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '';
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$year-$month-$day';
  }

  Future<void> _pickDate({required bool isMulai}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isMulai ? (_tglMulai ?? now) : (_tglSelesai ?? (_tglMulai ?? now)),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00A2B9),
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
          content: Text('Harap lengkapi Nama Lengkap dan NIM/NISN mahasiswa!'),
          backgroundColor: Colors.orangeAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final newMahasiswa = {
      'nama': _namaCtrl.text.trim(),
      'nim': _nimCtrl.text.trim(),
      'jenisKelamin': (_selectedJenisKelamin == null || _selectedJenisKelamin == 'Pilih Jenis Kelamin')
          ? 'Laki-laki'
          : _selectedJenisKelamin!,
      'email': _emailCtrl.text.trim().isEmpty ? 'student@email.com' : _emailCtrl.text.trim(),
      'noHp': _teleponCtrl.text.trim().isEmpty ? '08123456789' : _teleponCtrl.text.trim(),
      'kontakDarurat': _kontakDaruratCtrl.text.trim(),
      'noHpDarurat': _noHpDaruratCtrl.text.trim(),
      'kampus': (_selectedUniversitas == null || _selectedUniversitas == 'Pilih Asal Kampus')
          ? 'Telkom University'
          : _selectedUniversitas!,
      'prodi': (_selectedJurusan == null || _selectedJurusan == 'Pilih Program Studi')
          ? 'S1 Sistem Informasi'
          : _selectedJurusan!,
      'divisi': (_selectedDivisi == null || _selectedDivisi == 'Pilih Divisi Penempatan')
          ? 'SDM & Umum'
          : _selectedDivisi!,
      'pembimbing': (_selectedPembimbing == null || _selectedPembimbing == '-- Pilih Pembimbing Lapangan --')
          ? 'Budi Santoso, S.T.'
          : _selectedPembimbing!,
      'periode': '${_formatDate(_tglMulai)} s.d. ${_formatDate(_tglSelesai)}',
      'status': 'Sedang Magang',
      'suratPengantar': _fileSuratPengantar ?? 'Surat_Pengantar.pdf',
      'proposal': _fileProposal ?? 'Proposal_Magang.pdf',
      'cv': _fileCV ?? 'CV_Mahasiswa.pdf',
    };

    Navigator.pop(context, newMahasiswa);
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari panel admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'data_mahasiswa'),
      body: Column(
        children: [
          // 1. TOPBAR ADMIN TERPADU & KONSISTEN DENGAN LOGO PLN
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Tambah Siswa Magang',
            subtitle: 'Lengkapi seluruh informasi biodata, penempatan, dan dokumen persyaratan.',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          // 2. KONTEN FORMULIR DENGAN DESAIN PERSIS GAMBAR
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width < 500 ? 10 : 16,
                vertical: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Container(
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
                    padding: EdgeInsets.all(MediaQuery.of(context).size.width < 500 ? 14 : 24),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 650;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: Tambah Peserta Magang
                            _buildHeaderCard(),
                            const SizedBox(height: 24),

                            // SEKSI 1: 1. Biodata Pribadi Mahasiswa
                            _buildSectionTitle(
                              icon: Icons.person,
                              title: '1. Biodata Pribadi Mahasiswa',
                            ),
                            const SizedBox(height: 8),
                            const Divider(color: Color(0xFFCBD5E1), thickness: 1),
                            const SizedBox(height: 16),
                            _buildSection1(isWide),

                            const SizedBox(height: 32),

                            // SEKSI 2: 2. Institusi Asal & Penempatan PLTU
                            _buildSectionTitle(
                              icon: Icons.account_balance,
                              title: '2. Institusi Asal & Penempatan PLTU',
                            ),
                            const SizedBox(height: 8),
                            const Divider(color: Color(0xFFCBD5E1), thickness: 1),
                            const SizedBox(height: 16),
                            _buildSection2(isWide),

                            const SizedBox(height: 32),

                            // SEKSI 3: 3. Dokumen Persyaratan (Opsional)
                            _buildSectionTitle(
                              icon: Icons.description,
                              title: '3. Dokumen Persyaratan (Opsional)',
                            ),
                            const SizedBox(height: 8),
                            const Divider(color: Color(0xFFCBD5E1), thickness: 1),
                            const SizedBox(height: 16),
                            _buildSection3(isWide),

                            const SizedBox(height: 28),
                            const Divider(color: Color(0xFFE2E8F0), thickness: 1),
                            const SizedBox(height: 16),

                            // FOOTER BUTTONS: Batal & Simpan Data Mahasiswa
                            _buildFooterButtons(),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Header Card: Avatar icon + Tambah Peserta Magang
  Widget _buildHeaderCard() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: Color(0xFFE0F7FA),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person_add_alt_1,
            color: Color(0xFF00A2B9),
            size: 26,
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Peserta Magang',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Lengkapi seluruh informasi biodata, penempatan, dan dokumen persyaratan.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Section Title with Icon
  Widget _buildSectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00838F), size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00838F),
            ),
          ),
        ),
      ],
    );
  }

  // Section 1: Biodata Pribadi Mahasiswa
  Widget _buildSection1(bool isWide) {
    if (isWide) {
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildUnderlineField(
                  label: 'Nama Lengkap',
                  hint: 'Contoh: Muhammad Deka',
                  controller: _namaCtrl,
                  isRequired: true,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildUnderlineField(
                  label: 'NIM / NISN',
                  hint: 'Contoh: 2311102045',
                  controller: _nimCtrl,
                  keyboardType: TextInputType.number,
                  isRequired: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDropdownField(
                  label: 'Jenis Kelamin',
                  hint: 'Pilih Jenis Kelamin',
                  value: _selectedJenisKelamin,
                  items: _listJenisKelamin,
                  isRequired: true,
                  onChanged: (val) => setState(() => _selectedJenisKelamin = val),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildUnderlineField(
                  label: 'Alamat Email',
                  hint: 'student@email.com',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  isRequired: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildUnderlineField(
                  label: 'No. HP / WhatsApp',
                  hint: 'Contoh: 0812...',
                  controller: _teleponCtrl,
                  keyboardType: TextInputType.phone,
                  isRequired: true,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildUnderlineField(
                  label: 'Kontak Darurat (Orang Tua / Wali)',
                  hint: 'Contoh: Dheva Dewa (Ayah)',
                  controller: _kontakDaruratCtrl,
                  isRequired: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildUnderlineField(
                  label: 'No. HP Kontak Darurat',
                  hint: 'Contoh: 0812...',
                  controller: _noHpDaruratCtrl,
                  keyboardType: TextInputType.phone,
                  isRequired: false,
                ),
              ),
              const SizedBox(width: 24),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        _buildUnderlineField(
          label: 'Nama Lengkap',
          hint: 'Contoh: Muhammad Deka',
          controller: _namaCtrl,
          isRequired: true,
        ),
        const SizedBox(height: 18),
        _buildUnderlineField(
          label: 'NIM / NISN',
          hint: 'Contoh: 2311102045',
          controller: _nimCtrl,
          keyboardType: TextInputType.number,
          isRequired: true,
        ),
        const SizedBox(height: 18),
        _buildDropdownField(
          label: 'Jenis Kelamin',
          hint: 'Pilih Jenis Kelamin',
          value: _selectedJenisKelamin,
          items: _listJenisKelamin,
          isRequired: true,
          onChanged: (val) => setState(() => _selectedJenisKelamin = val),
        ),
        const SizedBox(height: 18),
        _buildUnderlineField(
          label: 'Alamat Email',
          hint: 'student@email.com',
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          isRequired: true,
        ),
        const SizedBox(height: 18),
        _buildUnderlineField(
          label: 'No. HP / WhatsApp',
          hint: 'Contoh: 0812...',
          controller: _teleponCtrl,
          keyboardType: TextInputType.phone,
          isRequired: true,
        ),
        const SizedBox(height: 18),
        _buildUnderlineField(
          label: 'Kontak Darurat (Orang Tua / Wali)',
          hint: 'Contoh: Dheva Dewa (Ayah)',
          controller: _kontakDaruratCtrl,
          isRequired: false,
        ),
        const SizedBox(height: 18),
        _buildUnderlineField(
          label: 'No. HP Kontak Darurat',
          hint: 'Contoh: 0812...',
          controller: _noHpDaruratCtrl,
          keyboardType: TextInputType.phone,
          isRequired: false,
        ),
      ],
    );
  }

  // Section 2: Institusi Asal & Penempatan PLTU
  Widget _buildSection2(bool isWide) {
    if (isWide) {
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDropdownField(
                  label: 'Asal Kampus / Sekolah',
                  hint: 'Pilih Asal Kampus',
                  value: _selectedUniversitas,
                  items: _listUniversitas,
                  isRequired: true,
                  onChanged: (val) => setState(() => _selectedUniversitas = val),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildDropdownField(
                  label: 'Jurusan / Program Studi',
                  hint: 'Pilih Program Studi',
                  value: _selectedJurusan,
                  items: _listJurusan,
                  isRequired: true,
                  onChanged: (val) => setState(() => _selectedJurusan = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDropdownField(
                  label: 'Divisi Penempatan',
                  hint: 'Pilih Divisi Penempatan',
                  value: _selectedDivisi,
                  items: _listDivisi,
                  isRequired: true,
                  onChanged: (val) => setState(() => _selectedDivisi = val),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildDropdownField(
                  label: 'Nama Pembimbing Lapangan',
                  hint: '-- Pilih Pembimbing Lapangan --',
                  value: _selectedPembimbing,
                  items: _listPembimbing,
                  isRequired: false,
                  onChanged: (val) => setState(() => _selectedPembimbing = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildDatePickerField(
                  label: 'Tanggal Mulai Magang',
                  hint: 'Pilih tanggal mulai',
                  date: _tglMulai,
                  isRequired: true,
                  isMulai: true,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildDatePickerField(
                  label: 'Tanggal Selesai Magang',
                  hint: 'Pilih tanggal selesai',
                  date: _tglSelesai,
                  isRequired: true,
                  isMulai: false,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        _buildDropdownField(
          label: 'Asal Kampus / Sekolah',
          hint: 'Pilih Asal Kampus',
          value: _selectedUniversitas,
          items: _listUniversitas,
          isRequired: true,
          onChanged: (val) => setState(() => _selectedUniversitas = val),
        ),
        const SizedBox(height: 18),
        _buildDropdownField(
          label: 'Jurusan / Program Studi',
          hint: 'Pilih Program Studi',
          value: _selectedJurusan,
          items: _listJurusan,
          isRequired: true,
          onChanged: (val) => setState(() => _selectedJurusan = val),
        ),
        const SizedBox(height: 18),
        _buildDropdownField(
          label: 'Divisi Penempatan',
          hint: 'Pilih Divisi Penempatan',
          value: _selectedDivisi,
          items: _listDivisi,
          isRequired: true,
          onChanged: (val) => setState(() => _selectedDivisi = val),
        ),
        const SizedBox(height: 18),
        _buildDropdownField(
          label: 'Nama Pembimbing Lapangan',
          hint: '-- Pilih Pembimbing Lapangan --',
          value: _selectedPembimbing,
          items: _listPembimbing,
          isRequired: false,
          onChanged: (val) => setState(() => _selectedPembimbing = val),
        ),
        const SizedBox(height: 18),
        _buildDatePickerField(
          label: 'Tanggal Mulai Magang',
          hint: 'Pilih tanggal mulai',
          date: _tglMulai,
          isRequired: true,
          isMulai: true,
        ),
        const SizedBox(height: 18),
        _buildDatePickerField(
          label: 'Tanggal Selesai Magang',
          hint: 'Pilih tanggal selesai',
          date: _tglSelesai,
          isRequired: true,
          isMulai: false,
        ),
      ],
    );
  }

  // Section 3: Dokumen Persyaratan (Opsional)
  Widget _buildSection3(bool isWide) {
    final card1 = _buildUploadCard(
      label: 'Surat Pengantar Kampus',
      icon: Icons.draw_outlined,
      title: _fileSuratPengantar ?? 'Pilih Surat Pengantar',
      subtitle: 'PDF / DOC / JPG (Maks 4MB)',
      isCyanBg: false,
      hasFile: _fileSuratPengantar != null,
      onTap: () {
        setState(() {
          _fileSuratPengantar = 'Surat_Pengantar_Kampus.pdf';
        });
      },
    );

    final card2 = _buildUploadCard(
      label: 'Proposal Magang',
      icon: Icons.article_outlined,
      title: _fileProposal ?? 'Pilih Proposal Magang',
      subtitle: 'PDF / DOCX (Maks 4MB)',
      isCyanBg: false,
      hasFile: _fileProposal != null,
      onTap: () {
        setState(() {
          _fileProposal = 'Proposal_Magang.pdf';
        });
      },
    );

    final card3 = _buildUploadCard(
      label: 'Curriculum Vitae (CV)',
      icon: Icons.badge_outlined,
      title: _fileCV ?? 'Pilih CV Mahasiswa',
      subtitle: 'PDF / DOCX (Maks 4MB)',
      isCyanBg: true,
      hasFile: _fileCV != null,
      onTap: () {
        setState(() {
          _fileCV = 'Curriculum_Vitae.pdf';
        });
      },
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: card1),
          const SizedBox(width: 16),
          Expanded(child: card2),
          const SizedBox(width: 16),
          Expanded(child: card3),
        ],
      );
    }

    return Column(
      children: [
        card1,
        const SizedBox(height: 16),
        card2,
        const SizedBox(height: 16),
        card3,
      ],
    );
  }

  // Upload Card Component
  Widget _buildUploadCard({
    required String label,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isCyanBg,
    required bool hasFile,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            decoration: BoxDecoration(
              color: isCyanBg ? const Color(0xFFF0FDFA) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCyanBg ? const Color(0xFF00A2B9) : const Color(0xFFE2E8F0),
                width: isCyanBg ? 1.4 : 1.0,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasFile ? Icons.check_circle_rounded : icon,
                  color: hasFile ? const Color(0xFF10B981) : const Color(0xFF00A2B9),
                  size: 36,
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: hasFile ? const Color(0xFF047857) : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Underline Input Field (Presis style Image 1)
  Widget _buildUnderlineField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            children: isRequired
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ]
                : null,
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF0F172A),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 13,
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF00A2B9), width: 1.5),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF00838F), width: 2.0),
            ),
          ),
        ),
      ],
    );
  }

  // Dropdown Input Field (Presis style Image 1 & 2)
  Widget _buildDropdownField({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    bool isRequired = false,
  }) {
    final effectiveValue = (value != null && items.contains(value)) ? value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            children: isRequired
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: effectiveValue,
              isExpanded: true,
              hint: Text(
                hint,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
              ),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B), size: 20),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 13,
                      color: item == hint ? const Color(0xFF64748B) : const Color(0xFF0F172A),
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  // Date Picker Field (Presis style Image 2)
  Widget _buildDatePickerField({
    required String label,
    required String hint,
    required DateTime? date,
    required bool isRequired,
    required bool isMulai,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            children: isRequired
                ? const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ]
                : null,
          ),
        ),
        InkWell(
          onTap: () => _pickDate(isMulai: isMulai),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFF00A2B9), width: 1.5),
              ),
            ),
            child: Text(
              date != null ? _formatDate(date) : hint,
              style: TextStyle(
                fontSize: 13,
                color: date != null ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Footer Buttons: Batal & Simpan Data Mahasiswa
  Widget _buildFooterButtons() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 400;
        final cancelButton = OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          child: const Text(
            'Batal',
            style: TextStyle(
              color: Color(0xFF1E293B),
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
        );

        final saveButton = ElevatedButton.icon(
          onPressed: _simpanData,
          icon: const Icon(Icons.save, size: 18),
          label: const Text(
            'Simpan Data Mahasiswa',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00A2B9),
            foregroundColor: Colors.white,
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        );

        if (isSmall) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              saveButton,
              const SizedBox(height: 10),
              cancelButton,
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            cancelButton,
            const SizedBox(width: 14),
            saveButton,
          ],
        );
      },
    );
  }
}
