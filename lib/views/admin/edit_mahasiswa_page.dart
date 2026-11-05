import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
class EditMahasiswaPage extends StatefulWidget {
  final Map<String, dynamic> mahasiswa;

  const EditMahasiswaPage({
    super.key,
    required this.mahasiswa,
  });

  @override
  State<EditMahasiswaPage> createState() => _EditMahasiswaPageState();
}

class _EditMahasiswaPageState extends State<EditMahasiswaPage> {
  late final TextEditingController _namaCtrl;
  late final TextEditingController _nimCtrl;
  late String _jenisKelamin;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _noHpCtrl;
  late final TextEditingController _kontakDaruratCtrl;
  late final TextEditingController _noHpDaruratCtrl;

  late String _asalKampus;
  late String _jurusan;
  late String _divisi;
  late String _pembimbing;
  DateTime? _tglMulai;
  DateTime? _tglSelesai;

  String? _suratPengantar;
  String? _proposal;
  String? _cv;

  final List<String> _listJenisKelamin = ['Perempuan', 'Laki-laki'];
  final List<String> _listKampus = [
    'Telkom University',
    'Universitas Diponegoro',
    'Politeknik Negeri Semarang',
    'Universitas Gadjah Mada',
    'Institut Teknologi Bandung',
  ];
  final List<String> _listJurusan = [
    'S1 Sistem Informasi',
    'S1 Informatika',
    'Teknik Elektro',
    'Teknik Mesin',
    'Manajemen SDM',
  ];
  final List<String> _listDivisi = [
    'SDM & Umum',
    'Sistem Informasi',
    'Pemeliharaan & Enjiniring',
    'Operasi PLTU',
  ];
  final List<String> _listPembimbing = [
    'Budi Santoso, S.T.',
    'Kang Cihuy',
    'Ahmad Fauzi, M.T.',
    'Siti Rahmawati, S.Kom.',
  ];

  @override
  void initState() {
    super.initState();
    final m = widget.mahasiswa;
    _namaCtrl = TextEditingController(text: m['nama'] ?? 'Siti Nurhaliza');
    _nimCtrl = TextEditingController(text: m['nim'] ?? '2311102002');
    _jenisKelamin = m['jenisKelamin'] ?? 'Perempuan';
    _emailCtrl = TextEditingController(text: m['email'] ?? 'siti.nurhaliza@pltu.com');
    _noHpCtrl = TextEditingController(text: m['noHp'] ?? '081234567802');
    _kontakDaruratCtrl = TextEditingController(
      text: m['kontakDarurat'] ?? 'Ibu Sri Wahyuni (Orang Tua)',
    );
    _noHpDaruratCtrl = TextEditingController(
      text: m['noHpDarurat'] ?? '081298765002',
    );

    _asalKampus = m['universitas'] ?? 'Telkom University';
    _jurusan = m['jurusan'] ?? 'S1 Sistem Informasi';
    _divisi = m['divisi'] ?? 'SDM & Umum';
    _pembimbing = m['pembimbing'] ?? 'Budi Santoso, S.T.';

    try {
      _tglMulai = DateTime.tryParse(m['tglMulai'] ?? '2026-10-01');
      _tglSelesai = DateTime.tryParse(m['tglSelesai'] ?? '2027-01-31');
    } catch (_) {
      _tglMulai = DateTime(2026, 10, 1);
      _tglSelesai = DateTime(2027, 1, 31);
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _emailCtrl.dispose();
    _noHpCtrl.dispose();
    _kontakDaruratCtrl.dispose();
    _noHpDaruratCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'YYYY-MM-DD';
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$year-$month-$day';
  }

  Future<void> _pickDate({required bool isMulai}) async {
    final now = isMulai ? (_tglMulai ?? DateTime.now()) : (_tglSelesai ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00838F),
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

  void _simpanPerubahan() {
    final updated = Map<String, dynamic>.from(widget.mahasiswa);
    updated['nama'] = _namaCtrl.text.trim();
    updated['nim'] = _nimCtrl.text.trim();
    updated['jenisKelamin'] = _jenisKelamin;
    updated['email'] = _emailCtrl.text.trim();
    updated['noHp'] = _noHpCtrl.text.trim();
    updated['kontakDarurat'] = _kontakDaruratCtrl.text.trim();
    updated['noHpDarurat'] = _noHpDaruratCtrl.text.trim();

    updated['universitas'] = _asalKampus;
    updated['jurusan'] = _jurusan;
    updated['divisi'] = _divisi;
    updated['pembimbing'] = _pembimbing;
    updated['tglMulai'] = _formatDate(_tglMulai);
    updated['tglSelesai'] = _formatDate(_tglSelesai);
    updated['periode'] = '${_tglMulai?.day ?? 1} Oct ${_tglMulai?.year ?? 2026} s.d. ${_tglSelesai?.day ?? 31} Jan ${_tglSelesai?.year ?? 2027}';

    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Data Mahasiswa',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Box Sesuai Image 3
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.adminCyanLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_document, color: AppColors.adminCyan, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Edit Data Mahasiswa',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Perbarui informasi biodata, penempatan, dan status peserta.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card Form Edit
            Container(
              padding: const EdgeInsets.all(18),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. BIODATA PRIBADI MAHASISWA
                  _buildSectionTitle(Icons.person, '1. Biodata Pribadi Mahasiswa'),
                  const SizedBox(height: 14),
                  _buildUnderlineInput('Nama Lengkap *', _namaCtrl),
                  const SizedBox(height: 14),
                  _buildUnderlineInput('NIM / NISN *', _nimCtrl),
                  const SizedBox(height: 14),
                  _buildUnderlineDropdown<String>(
                    label: 'Jenis Kelamin *',
                    value: _jenisKelamin,
                    items: _listJenisKelamin,
                    onChanged: (v) => setState(() => _jenisKelamin = v!),
                  ),
                  const SizedBox(height: 14),
                  _buildUnderlineInput('Alamat Email *', _emailCtrl, keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: 14),
                  _buildUnderlineInput('No. HP / WhatsApp *', _noHpCtrl, keyboardType: TextInputType.phone),
                  const SizedBox(height: 14),
                  _buildUnderlineInput('Kontak Darurat (Orang Tua / Wali)', _kontakDaruratCtrl),
                  const SizedBox(height: 14),
                  _buildUnderlineInput('No. HP Kontak Darurat', _noHpDaruratCtrl, keyboardType: TextInputType.phone),

                  const SizedBox(height: 24),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 16),

                  // 2. INSTITUSI ASAL & PENEMPATAN PLTU
                  _buildSectionTitle(Icons.account_balance, '2. Institusi Asal & Penempatan PLTU'),
                  const SizedBox(height: 14),
                  _buildUnderlineDropdown<String>(
                    label: 'Asal Kampus / Sekolah *',
                    value: _asalKampus,
                    items: _listKampus,
                    onChanged: (v) => setState(() => _asalKampus = v!),
                  ),
                  const SizedBox(height: 14),
                  _buildUnderlineDropdown<String>(
                    label: 'Jurusan / Program Studi *',
                    value: _jurusan,
                    items: _listJurusan,
                    onChanged: (v) => setState(() => _jurusan = v!),
                  ),
                  const SizedBox(height: 14),
                  _buildUnderlineDropdown<String>(
                    label: 'Divisi Penempatan *',
                    value: _divisi,
                    items: _listDivisi,
                    onChanged: (v) => setState(() => _divisi = v!),
                  ),
                  const SizedBox(height: 14),
                  _buildUnderlineDropdown<String>(
                    label: 'Nama Pembimbing Lapangan',
                    value: _pembimbing,
                    items: _listPembimbing,
                    onChanged: (v) => setState(() => _pembimbing = v!),
                  ),
                  const SizedBox(height: 14),
                  _buildDateInput(
                    label: 'Tanggal Mulai Magang *',
                    date: _tglMulai,
                    onTap: () => _pickDate(isMulai: true),
                  ),
                  const SizedBox(height: 14),
                  _buildDateInput(
                    label: 'Tanggal Selesai Magang *',
                    date: _tglSelesai,
                    onTap: () => _pickDate(isMulai: false),
                  ),

                  const SizedBox(height: 24),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 16),

                  // 3. PERBARUI DOKUMEN (Sesuai Image 4)
                  _buildSectionTitle(Icons.description, '3. Perbarui Dokumen (Kosongkan jika tidak diubah)'),
                  const SizedBox(height: 14),
                  _buildUploadBox(
                    label: 'Ganti Surat Pengantar',
                    icon: Icons.edit_document,
                    title: 'Klik untuk Ubah Dokumen',
                    subtitle: 'PDF / DOC / JPG (Maks 4MB)',
                    fileName: _suratPengantar,
                    onTap: () {
                      setState(() => _suratPengantar = 'Surat_Pengantar_Updated.pdf');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Dokumen Surat Pengantar diperbarui')),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildUploadBox(
                    label: 'Ganti Proposal Magang',
                    icon: Icons.description,
                    title: 'Klik untuk Ubah Proposal',
                    subtitle: 'PDF / DOCX (Maks 4MB)',
                    fileName: _proposal,
                    onTap: () {
                      setState(() => _proposal = 'Proposal_Updated.pdf');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Dokumen Proposal diperbarui')),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildUploadBox(
                    label: 'Ganti File CV',
                    icon: Icons.badge_outlined,
                    title: 'Klik untuk Ubah CV',
                    subtitle: 'PDF / DOCX (Maks 4MB)',
                    fileName: _cv,
                    onTap: () {
                      setState(() => _cv = 'CV_Updated.pdf');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('File CV diperbarui')),
                      );
                    },
                  ),

                  const SizedBox(height: 28),

                  // Tombol Batal & Simpan Perubahan Sesuai Image 4
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1E293B),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Batal'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _simpanPerubahan,
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Simpan Perubahan'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.adminCyan,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.adminCyan, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnderlineInput(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 8),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.adminCyan, width: 1.2),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.adminCyan, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnderlineDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.adminCyan),
          style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 8),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.adminCyan, width: 1.2),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.adminCyan, width: 2),
            ),
          ),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e.toString()))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDateInput({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(date),
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                ),
                const Icon(Icons.calendar_today, color: AppColors.adminCyan, size: 18),
              ],
            ),
          ),
        ),
        const Divider(color: AppColors.adminCyan, height: 1, thickness: 1.2),
      ],
    );
  }

  Widget _buildUploadBox({
    required String label,
    required IconData icon,
    required String title,
    required String subtitle,
    required String? fileName,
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
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceGrey,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.adminCyan.withValues(alpha: 0.3), width: 1.2),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.adminCyan,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  fileName ?? title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
