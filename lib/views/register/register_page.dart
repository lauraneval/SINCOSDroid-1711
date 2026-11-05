import 'package:flutter/material.dart';
import 'register_widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Section 1: Identitas Calon Peserta
  final _namaLengkapController = TextEditingController();
  final _nimController = TextEditingController();
  final _emailController = TextEditingController();
  final _teleponController = TextEditingController();
  final _kontakDaruratNamaController = TextEditingController();
  final _kontakDaruratHpController = TextEditingController();
  String? _jenisKelamin;

  // Section 2: Asal Institusi & Rencana Penempatan
  final _asalKampusController = TextEditingController();
  final _jurusanController = TextEditingController();
  String? _divisiTujuan;
  DateTime? _tanggalMulai;
  DateTime? _tanggalSelesai;

  // Section 3: Dokumen Persyaratan Magang
  String? _cvFileName;
  String? _proposalFileName;
  String? _suratPengantarFileName;

  final List<String> _listJenisKelamin = ['Laki-laki', 'Perempuan'];

  final List<String> _listDivisi = [
    'Divisi Pemeliharaan Mesin & Enjiniring',
    'Divisi Operasi PLTU Adipala',
    'Divisi Keselamatan & Kesehatan Kerja serta Lingkungan (K3L)',
    'Divisi Teknologi Informasi & Sistem Monitoring',
    'Divisi Logistik, Material & Gudang',
    'Divisi Keuangan & Administrasi SDM',
  ];

  @override
  void dispose() {
    _namaLengkapController.dispose();
    _nimController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
    _kontakDaruratNamaController.dispose();
    _kontakDaruratHpController.dispose();
    _asalKampusController.dispose();
    _jurusanController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Pilih tanggal';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  Future<void> _selectDate({required bool isStartDate}) async {
    final now = DateTime.now();
    final initialDate = isStartDate
        ? (_tanggalMulai ?? now.add(const Duration(days: 7)))
        : (_tanggalSelesai ??
              (_tanggalMulai != null
                  ? _tanggalMulai!.add(const Duration(days: 60))
                  : now.add(const Duration(days: 67))));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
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
        if (isStartDate) {
          _tanggalMulai = picked;
        } else {
          _tanggalSelesai = picked;
        }
      });
    }
  }

  void _simulasiPilihFile(String docType) {
    // Simulasi pemilihan berkas dokumen (PDF / Word)
    setState(() {
      final nimText = _nimController.text.trim().isNotEmpty
          ? _nimController.text.trim()
          : '2311102045';
      if (docType == 'CV') {
        _cvFileName =
            'CV_${_namaLengkapController.text.trim().isNotEmpty ? _namaLengkapController.text.trim().replaceAll(' ', '_') : 'Peserta'}_$nimText.pdf';
      } else if (docType == 'Proposal') {
        _proposalFileName = 'Proposal_Magang_PLTU_$nimText.pdf';
      } else if (docType == 'Surat') {
        _suratPengantarFileName = 'Surat_Pengantar_Kampus_$nimText.pdf';
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('File $docType berhasil dipilih!'),
        backgroundColor: const Color(0xFF00A2B9),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _submitForm() {
    if (_namaLengkapController.text.trim().isEmpty ||
        _nimController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _teleponController.text.trim().isEmpty ||
        _jenisKelamin == null ||
        _asalKampusController.text.trim().isEmpty ||
        _jurusanController.text.trim().isEmpty ||
        _divisiTujuan == null ||
        _tanggalMulai == null ||
        _tanggalSelesai == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon lengkapi seluruh data bertanda bintang (*)'),
          backgroundColor: Colors.orangeAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_cvFileName == null ||
        _proposalFileName == null ||
        _suratPengantarFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Mohon unggah seluruh berkas persyaratan (CV, Proposal, dan Surat Pengantar)',
          ),
          backgroundColor: Colors.orangeAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Tampilkan Dialog Sukses Pengajuan Magang
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF16A34A),
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pengajuan Magang Terkirim!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Terima kasih ${_namaLengkapController.text.trim()}. Berkas pengajuan magang Anda di PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala berhasil diterima dan sedang dalam tahap verifikasi oleh Administrator SDM.',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'NIM/Username:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        _nimController.text.trim(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Status:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const Text(
                        'Menunggu Verifikasi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD97706),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Tutup dialog
                Navigator.pop(context); // Kembali ke halaman Login
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A2B9),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                'Kembali ke Halaman Login',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Bar Navigasi Atas (Logo PLN + Tombol Masuk)
            RegisterWidgets.buildHeaderBar(context),

            // Konten Formulir Pendaftaran yang Dapat Di-scroll
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner Hero PLTU Adipala
                    RegisterWidgets.buildHeroSection(),

                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ==========================================
                          // 1. IDENTITAS CALON PESERTA
                          // ==========================================
                          RegisterWidgets.buildSectionHeader(
                            icon: Icons.person_outline,
                            title: '1. Identitas Calon Peserta',
                            subtitle:
                                'Isi data diri Anda secara lengkap dan akurat sesuai data resmi.',
                          ),
                          const SizedBox(height: 20),

                          // Nama Lengkap
                          RegisterWidgets.buildLabel(
                            'Nama Lengkap',
                            isRequired: true,
                          ),
                          TextField(
                            controller: _namaLengkapController,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Contoh: Muhammad Farhan',
                            ),
                          ),
                          const SizedBox(height: 16),

                          // NIM / NISN / No. Induk
                          RegisterWidgets.buildLabel(
                            'NIM / NISN / No. Induk',
                            isRequired: true,
                          ),
                          TextField(
                            controller: _nimController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Contoh: 2311102045',
                            ),
                          ),
                          RegisterWidgets.buildHelperText(
                            'NIM ini juga akan digunakan sebagai username akun Anda.',
                          ),
                          const SizedBox(height: 16),

                          // Jenis Kelamin
                          RegisterWidgets.buildLabel(
                            'Jenis Kelamin',
                            isRequired: true,
                          ),
                          DropdownButtonFormField<String>(
                            initialValue: _jenisKelamin,
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Pilih jenis kelamin',
                            ),
                            items: _listJenisKelamin.map((item) {
                              return DropdownMenuItem<String>(
                                value: item,
                                child: Text(
                                  item,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) =>
                                setState(() => _jenisKelamin = val),
                          ),
                          const SizedBox(height: 16),

                          // Alamat Email Aktif
                          RegisterWidgets.buildLabel(
                            'Alamat Email Aktif',
                            isRequired: true,
                          ),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'contoh: farhan@gmail.com',
                            ),
                          ),
                          RegisterWidgets.buildHelperText(
                            'Digunakan untuk login portal dan korespondensi.',
                          ),
                          const SizedBox(height: 16),

                          // No. Telepon / WhatsApp
                          RegisterWidgets.buildLabel(
                            'No. Telepon / WhatsApp',
                            isRequired: true,
                          ),
                          TextField(
                            controller: _teleponController,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Contoh: 081234567890',
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Nama Kontak Darurat
                          RegisterWidgets.buildLabel(
                            'Nama Kontak Darurat (Orang Tua / Wali)',
                          ),
                          TextField(
                            controller: _kontakDaruratNamaController,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Contoh: Joko Widodo (Ayah)',
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Nomor HP Kontak Darurat
                          RegisterWidgets.buildLabel('Nomor HP Kontak Darurat'),
                          TextField(
                            controller: _kontakDaruratHpController,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Contoh: 081987654321',
                            ),
                          ),
                          const SizedBox(height: 32),
                          const Divider(color: Color(0xFFE2E8F0), thickness: 1),
                          const SizedBox(height: 24),

                          // ==========================================
                          // 2. ASAL INSTITUSI & RENCANA PENEMPATAN
                          // ==========================================
                          RegisterWidgets.buildSectionHeader(
                            icon: Icons.account_balance_outlined,
                            title: '2. Asal Institusi & Rencana Penempatan',
                            subtitle:
                                'Tentukan asal perguruan tinggi / sekolah, program studi, dan divisi yang dituju.',
                          ),
                          const SizedBox(height: 20),

                          // Asal Kampus / Sekolah
                          RegisterWidgets.buildLabel(
                            'Asal Kampus / Sekolah',
                            isRequired: true,
                          ),
                          TextField(
                            controller: _asalKampusController,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint:
                                  'Contoh: Universitas Diponegoro / Politeknik Negeri',
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Jurusan / Program Studi
                          RegisterWidgets.buildLabel(
                            'Jurusan / Program Studi',
                            isRequired: true,
                          ),
                          TextField(
                            controller: _jurusanController,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint:
                                  'Contoh: Teknik Elektro / Teknik Mesin / Informatika',
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Divisi Penempatan yang Dituju
                          RegisterWidgets.buildLabel(
                            'Divisi Penempatan yang Dituju',
                            isRequired: true,
                          ),
                          DropdownButtonFormField<String>(
                            initialValue: _divisiTujuan,
                            isExpanded: true,
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Pilih divisi tujuan di PLTU Adipala',
                            ),
                            items: _listDivisi.map((item) {
                              return DropdownMenuItem<String>(
                                value: item,
                                child: Text(
                                  item,
                                  style: const TextStyle(fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) =>
                                setState(() => _divisiTujuan = val),
                          ),
                          RegisterWidgets.buildHelperText(
                            'Pilih divisi yang paling relevan dengan bidang keahlian atau topik penelitian Anda.',
                          ),
                          const SizedBox(height: 16),

                          // Tanggal Mulai & Tanggal Selesai
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RegisterWidgets.buildLabel(
                                      'Mulai Magang',
                                      isRequired: true,
                                    ),
                                    InkWell(
                                      onTap: () =>
                                          _selectDate(isStartDate: true),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFE2E8F0),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              _formatDate(_tanggalMulai),
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: _tanggalMulai != null
                                                    ? const Color(0xFF1E293B)
                                                    : const Color(0xFF94A3B8),
                                              ),
                                            ),
                                            const Icon(
                                              Icons.calendar_today_outlined,
                                              size: 16,
                                              color: Color(0xFF64748B),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RegisterWidgets.buildLabel(
                                      'Selesai Magang',
                                      isRequired: true,
                                    ),
                                    InkWell(
                                      onTap: () =>
                                          _selectDate(isStartDate: false),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFFE2E8F0),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              _formatDate(_tanggalSelesai),
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: _tanggalSelesai != null
                                                    ? const Color(0xFF1E293B)
                                                    : const Color(0xFF94A3B8),
                                              ),
                                            ),
                                            const Icon(
                                              Icons.calendar_today_outlined,
                                              size: 16,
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
                          const SizedBox(height: 32),
                          const Divider(color: Color(0xFFE2E8F0), thickness: 1),
                          const SizedBox(height: 24),

                          // ==========================================
                          // 3. DOKUMEN PERSYARATAN MAGANG
                          // ==========================================
                          RegisterWidgets.buildSectionHeader(
                            icon: Icons.upload_file_outlined,
                            title: '3. Dokumen Persyaratan Magang',
                            subtitle:
                                'Unggah file CV, Proposal Magang, dan Surat Pengantar resmi dari kampus/sekolah (Maks. 5MB per file).',
                          ),
                          const SizedBox(height: 20),

                          // Card 1: Curriculum Vitae (CV)
                          RegisterWidgets.buildUploadCard(
                            title: 'Curriculum Vitae (CV)',
                            formats: 'PDF, DOC, DOCX • Maks. 5MB',
                            icon: Icons.badge_outlined,
                            selectedFile: _cvFileName,
                            onTap: () => _simulasiPilihFile('CV'),
                          ),
                          const SizedBox(height: 12),

                          // Card 2: Proposal Magang
                          RegisterWidgets.buildUploadCard(
                            title: 'Proposal Magang',
                            formats: 'PDF, DOC, DOCX • Maks. 5MB',
                            icon: Icons.description_outlined,
                            selectedFile: _proposalFileName,
                            onTap: () => _simulasiPilihFile('Proposal'),
                          ),
                          const SizedBox(height: 12),

                          // Card 3: Surat Pengantar Kampus
                          RegisterWidgets.buildUploadCard(
                            title: 'Surat Pengantar Kampus',
                            formats: 'PDF, DOC, DOCX, JPG • Maks. 5MB',
                            icon: Icons.assignment_outlined,
                            selectedFile: _suratPengantarFileName,
                            onTap: () => _simulasiPilihFile('Surat'),
                          ),
                          const SizedBox(height: 24),

                          // Kotak Informasi Akun Portal Magang
                          RegisterWidgets.buildInfoBox(),
                          const SizedBox(height: 28),

                          // Tombol Aksi: Batal & Kirim Pengajuan
                          Row(
                            children: [
                              Expanded(
                                flex: 1,
                                child: SizedBox(
                                  height: 48,
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Color(0xFF00A2B9),
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      '✕ Batal',
                                      style: TextStyle(
                                        color: Color(0xFF00A2B9),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  height: 48,
                                  child: ElevatedButton.icon(
                                    onPressed: _submitForm,
                                    icon: const Icon(
                                      Icons.send_rounded,
                                      size: 18,
                                    ),
                                    label: const Text(
                                      'Kirim Pengajuan Magang',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF00A2B9),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Sudah punya akun peserta? ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: const Text(
                                    'Masuk ke Sistem',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00A2B9),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
