import 'package:flutter/material.dart';
import '../../services/api_client.dart';
import '../../services/pendaftaran_service.dart';
import '../../utils/lampiran.dart';
import 'register_widgets.dart';

/// Formulir Pengajuan Magang Baru (calon peserta, tanpa akun).
/// Dikirim ke API publik /api/pendaftaran — sama dengan formulir web /pengajuan-magang.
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

  // Section 2: Asal Institusi & Rencana Penempatan (pilihan dari server; universitas/jurusan boleh nama baru)
  final _asalKampusController = TextEditingController();
  final _jurusanController = TextEditingController();
  final _asalKampusFocus = FocusNode();
  final _jurusanFocus = FocusNode();
  int? _divisiTujuan;
  DateTime? _tanggalMulai;
  DateTime? _tanggalSelesai;

  // Section 3: Dokumen Persyaratan Magang (berkas asli dari HP)
  LampiranTerpilih? _cv;
  LampiranTerpilih? _proposal;
  LampiranTerpilih? _suratPengantar;

  final List<String> _listJenisKelamin = ['Laki-laki', 'Perempuan'];

  ReferensiPendaftaran? _referensi;
  String? _errorReferensi;
  bool _mengirim = false;

  /// Pesan validasi per kolom dari server (nama kolom API → pesan).
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    _muatReferensi();
  }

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
    _asalKampusFocus.dispose();
    _jurusanFocus.dispose();
    super.dispose();
  }

  Future<void> _muatReferensi() async {
    setState(() => _errorReferensi = null);
    try {
      final ref = await PendaftaranService.referensi();
      if (mounted) setState(() => _referensi = ref);
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorReferensi = e.message);
    }
  }

  String? _err(String kolom) => _errors[kolom];

  Widget _teksError(String kolom) => _errors[kolom] == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(_errors[kolom]!, style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626))),
        );

  void _pesan(String teks, {Color warna = Colors.orangeAccent}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(teks), backgroundColor: warna, behavior: SnackBarBehavior.floating));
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
          _errors.remove('tanggal_mulai');
        } else {
          _tanggalSelesai = picked;
          _errors.remove('tanggal_selesai');
        }
      });
    }
  }

  /// Pilih berkas asli (format & ukuran sama dengan validasi web: maks 5MB).
  Future<void> _pilihBerkas(String kolom) async {
    final ekstensi = kolom == 'surat_permohonan' ? ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'] : ['pdf', 'doc', 'docx'];
    final berkas = await Lampiran.pilih(ekstensi: ekstensi, maksByte: 5 * 1024 * 1024, onError: (p) => _pesan(p));
    if (berkas == null || !mounted) return;
    setState(() {
      switch (kolom) {
        case 'cv':
          _cv = berkas;
        case 'proposal':
          _proposal = berkas;
        default:
          _suratPengantar = berkas;
      }
      _errors.remove(kolom);
    });
  }

  String? _namaBerkas(LampiranTerpilih? b) => b == null ? null : '${b.nama} (${b.ukuranTeks})';

  /// Isian universitas / jurusan: saran dari daftar server, atau ketik nama baru bila belum ada.
  Widget _isianDenganSaran({
    required TextEditingController controller,
    required FocusNode focusNode,
    required List<OpsiPendaftaran> opsi,
    required String hint,
    required String kolom,
  }) {
    return RawAutocomplete<OpsiPendaftaran>(
      textEditingController: controller,
      focusNode: focusNode,
      displayStringForOption: (o) => o.nama,
      optionsBuilder: (nilai) {
        final kunci = nilai.text.trim().toLowerCase();
        if (kunci.isEmpty) return opsi;
        return opsi.where((o) => o.nama.toLowerCase().contains(kunci));
      },
      fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextField(
        controller: ctrl,
        focusNode: focus,
        style: const TextStyle(fontSize: 14),
        onChanged: (_) {
          if (_errors.remove(kolom) != null) setState(() {});
        },
        decoration: RegisterWidgets.inputDecoration(hint: hint).copyWith(errorText: _err(kolom)),
      ),
      optionsViewBuilder: (context, onSelected, pilihan) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 220, maxWidth: MediaQuery.of(context).size.width - 40),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final o in pilihan)
                  ListTile(
                    dense: true,
                    title: Text(o.nama, style: const TextStyle(fontSize: 13)),
                    onTap: () => onSelected(o),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();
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
      _pesan('Mohon lengkapi seluruh data bertanda bintang (*)');
      return;
    }

    if (_cv == null || _proposal == null || _suratPengantar == null) {
      _pesan('Mohon unggah seluruh berkas persyaratan (CV, Proposal, dan Surat Pengantar)');
      return;
    }

    final ref = _referensi;
    if (ref == null) {
      _pesan('Data pilihan belum termuat. Periksa koneksi lalu coba lagi.');
      return;
    }

    setState(() {
      _mengirim = true;
      _errors = {};
    });
    try {
      final pesan = await PendaftaranService.kirim(
        namaLengkap: _namaLengkapController.text,
        nim: _nimController.text,
        jenisKelamin: _jenisKelamin!,
        email: _emailController.text,
        noTelepon: _teleponController.text,
        kontakDaruratNama: _kontakDaruratNamaController.text,
        kontakDaruratTelepon: _kontakDaruratHpController.text,
        universitasId: PendaftaranService.cariId(ref.universitas, _asalKampusController.text),
        namaUniversitas: _asalKampusController.text,
        jurusanId: PendaftaranService.cariId(ref.jurusan, _jurusanController.text),
        namaJurusan: _jurusanController.text,
        divisiId: _divisiTujuan!,
        tanggalMulai: _tanggalMulai!,
        tanggalSelesai: _tanggalSelesai!,
        cv: _cv!,
        proposal: _proposal!,
        suratPermohonan: _suratPengantar!,
      );
      if (!mounted) return;
      _tampilkanSukses(pesan);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errors = {
          for (final entry in e.errors.entries)
            // nama baru universitas/jurusan ditampilkan di kolom yang sama
            entry.key.replaceAll('nama_universitas_baru', 'universitas_id').replaceAll('nama_jurusan_baru', 'jurusan_id'):
                (entry.value is List && (entry.value as List).isNotEmpty) ? '${(entry.value as List).first}' : '${entry.value}',
        };
      });
      _pesan(e.statusCode == 422 ? 'Periksa kembali isian bertanda merah. ${e.message}' : e.message,
          warna: const Color(0xFFDC2626));
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  void _tampilkanSukses(String pesan) {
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
              pesan,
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
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Status:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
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
                            ).copyWith(errorText: _err('nama_lengkap')),
                          ),
                          const SizedBox(height: 16),

                          // NIM / NISN / No. Induk
                          RegisterWidgets.buildLabel(
                            'NIM / NISN / No. Induk',
                            isRequired: true,
                          ),
                          TextField(
                            controller: _nimController,
                            keyboardType: TextInputType.text,
                            style: const TextStyle(fontSize: 14),
                            decoration: RegisterWidgets.inputDecoration(
                              hint: 'Contoh: 2311102045',
                            ).copyWith(errorText: _err('nim')),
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
                            ).copyWith(errorText: _err('jenis_kelamin')),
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
                            ).copyWith(errorText: _err('email')),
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
                            ).copyWith(errorText: _err('no_telepon')),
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
                            ).copyWith(errorText: _err('emergency_contact_name')),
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
                            ).copyWith(errorText: _err('emergency_contact_phone')),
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
                          _isianDenganSaran(
                            controller: _asalKampusController,
                            focusNode: _asalKampusFocus,
                            opsi: _referensi?.universitas ?? const [],
                            hint: 'Contoh: Universitas Diponegoro / Politeknik Negeri',
                            kolom: 'universitas_id',
                          ),
                          RegisterWidgets.buildHelperText(
                            'Pilih dari daftar, atau ketik nama lengkap kampus jika belum tersedia.',
                          ),
                          const SizedBox(height: 16),

                          // Jurusan / Program Studi
                          RegisterWidgets.buildLabel(
                            'Jurusan / Program Studi',
                            isRequired: true,
                          ),
                          _isianDenganSaran(
                            controller: _jurusanController,
                            focusNode: _jurusanFocus,
                            opsi: _referensi?.jurusan ?? const [],
                            hint: 'Contoh: Teknik Elektro / Teknik Mesin / Informatika',
                            kolom: 'jurusan_id',
                          ),
                          const SizedBox(height: 16),

                          // Divisi Penempatan yang Dituju
                          RegisterWidgets.buildLabel(
                            'Divisi Penempatan yang Dituju',
                            isRequired: true,
                          ),
                          DropdownButtonFormField<int>(
                            initialValue: _divisiTujuan,
                            isExpanded: true,
                            decoration: RegisterWidgets.inputDecoration(
                              hint: _referensi == null
                                  ? 'Memuat daftar divisi...'
                                  : 'Pilih divisi tujuan di PLTU Adipala',
                            ).copyWith(errorText: _err('divisi_id')),
                            items: (_referensi?.divisi ?? const <OpsiPendaftaran>[]).map((item) {
                              return DropdownMenuItem<int>(
                                value: item.id,
                                child: Text(
                                  item.nama,
                                  style: const TextStyle(fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() {
                              _divisiTujuan = val;
                              _errors.remove('divisi_id');
                            }),
                          ),
                          if (_errorReferensi != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Gagal memuat pilihan: $_errorReferensi',
                                      style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626)),
                                    ),
                                  ),
                                  TextButton(onPressed: _muatReferensi, child: const Text('Coba lagi')),
                                ],
                              ),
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
                          _teksError('tanggal_mulai'),
                          _teksError('tanggal_selesai'),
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
                            selectedFile: _namaBerkas(_cv),
                            onTap: () => _pilihBerkas('cv'),
                          ),
                          _teksError('cv'),
                          const SizedBox(height: 12),

                          // Card 2: Proposal Magang
                          RegisterWidgets.buildUploadCard(
                            title: 'Proposal Magang',
                            formats: 'PDF, DOC, DOCX • Maks. 5MB',
                            icon: Icons.description_outlined,
                            selectedFile: _namaBerkas(_proposal),
                            onTap: () => _pilihBerkas('proposal'),
                          ),
                          _teksError('proposal'),
                          const SizedBox(height: 12),

                          // Card 3: Surat Pengantar Kampus
                          RegisterWidgets.buildUploadCard(
                            title: 'Surat Pengantar Kampus',
                            formats: 'PDF, DOC, DOCX, JPG, PNG • Maks. 5MB',
                            icon: Icons.assignment_outlined,
                            selectedFile: _namaBerkas(_suratPengantar),
                            onTap: () => _pilihBerkas('surat_permohonan'),
                          ),
                          _teksError('surat_permohonan'),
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
                                    onPressed: _mengirim ? null : _submitForm,
                                    icon: _mengirim
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                          )
                                        : const Icon(
                                            Icons.send_rounded,
                                            size: 18,
                                          ),
                                    label: Text(
                                      _mengirim ? 'Mengirim...' : 'Kirim Pengajuan Magang',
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
