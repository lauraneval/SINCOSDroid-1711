import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import '../../utils/lampiran.dart';
import 'admin_common.dart';

class EditMahasiswaPage extends StatefulWidget {
  final Map<String, dynamic> mahasiswa;

  const EditMahasiswaPage({super.key, required this.mahasiswa});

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

  // Optional replacement files from the file picker.
  LampiranTerpilih? _berkasSurat;
  LampiranTerpilih? _berkasProposal;
  LampiranTerpilih? _berkasCv;
  String? get _suratPengantar => _berkasSurat?.nama;
  String? get _proposal => _berkasProposal?.nama;
  String? get _cv => _berkasCv?.nama;

  ReferensiAdmin? _ref;
  bool _menyimpan = false;

  /// Reference names, plus the current value so the dropdown always has a valid selection.
  List<String> _nama(List<ItemRef>? data, String sekarang) {
    final list = data?.map((e) => e.nama).toList() ?? <String>[];
    return [...list, if (!list.contains(sekarang)) sekarang];
  }

  final List<String> _listJenisKelamin = ['Perempuan', 'Laki-laki'];
  List<String> get _listKampus => _nama(_ref?.universitas, _asalKampus);
  List<String> get _listJurusan => _nama(_ref?.jurusan, _jurusan);
  List<String> get _listDivisi => _nama(_ref?.divisi, _divisi);
  List<String> get _listPembimbing =>
      _nama(_ref?.pembimbing.where((p) => p.aktif).toList(), _pembimbing);

  @override
  void initState() {
    super.initState();
    final m = widget.mahasiswa;
    String isi(String k) => (m[k] == null || m[k] == '-') ? '' : '${m[k]}';
    _namaCtrl = TextEditingController(text: isi('nama'));
    _nimCtrl = TextEditingController(text: isi('nim'));
    _jenisKelamin = _listJenisKelamin.contains(m['jenisKelamin'])
        ? m['jenisKelamin']
        : 'Laki-laki';
    _emailCtrl = TextEditingController(text: isi('email'));
    _noHpCtrl = TextEditingController(text: isi('noHp'));
    _kontakDaruratCtrl = TextEditingController(text: isi('kontakDarurat'));
    _noHpDaruratCtrl = TextEditingController(text: isi('noHpDarurat'));

    _asalKampus = isi('universitas');
    _jurusan = isi('jurusan');
    _divisi = isi('divisi');
    _pembimbing = isi('pembimbing');

    _tglMulai = DateTime.tryParse(isi('tglMulai'));
    _tglSelesai = DateTime.tryParse(isi('tglSelesai'));

    AdminService.referensi(segarkan: true)
        .then((r) {
          if (mounted) setState(() => _ref = r);
        })
        .catchError((e) {
          if (mounted) {
            AdminUi.pesan(context, 'Gagal memuat pilihan: $e', error: true);
          }
        });
  }

  Future<void> _gantiBerkas(
    List<String> ekstensi,
    void Function(LampiranTerpilih) simpan,
  ) async {
    final b = await AdminUi.pilihBerkas(context, ekstensi: ekstensi, maksMb: 4);
    if (b != null) setState(() => simpan(b));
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
    final now = isMulai
        ? (_tglMulai ?? DateTime.now())
        : (_tglSelesai ?? DateTime.now());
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

  String? _id(List<ItemRef>? data, String nama) =>
      data?.where((e) => e.nama == nama).map((e) => '${e.id}').firstOrNull;

  Future<void> _simpanPerubahan() async {
    final univ = _id(_ref?.universitas, _asalKampus);
    final jurusan = _id(_ref?.jurusan, _jurusan);
    final divisi = _id(_ref?.divisi, _divisi);
    final pembimbing = _ref?.pembimbing
        .where((p) => p.nama == _pembimbing)
        .firstOrNull;
    String? salah;
    if (_namaCtrl.text.trim().isEmpty ||
        _nimCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _noHpCtrl.text.trim().isEmpty) {
      salah = 'Nama, NIM, email, dan No. HP wajib diisi.';
    } else if (univ == null || jurusan == null || divisi == null) {
      salah = _ref == null
          ? 'Pilihan masih dimuat, coba lagi sebentar.'
          : 'Pilih asal kampus, jurusan, dan divisi.';
    } else if (_tglMulai == null ||
        _tglSelesai == null ||
        _tglSelesai!.isBefore(_tglMulai!)) {
      salah = 'Periksa tanggal mulai & selesai magang.';
    }
    if (salah != null) {
      AdminUi.pesan(context, salah, error: true);
      return;
    }

    final f = FormMahasiswa()
      ..nama = _namaCtrl.text
      ..nim = _nimCtrl.text
      ..jenisKelamin = _jenisKelamin
      ..email = _emailCtrl.text
      ..telepon = _noHpCtrl.text
      ..kontakDaruratNama = _kontakDaruratCtrl.text.trim().isEmpty
          ? null
          : _kontakDaruratCtrl.text.trim()
      ..kontakDaruratTelepon = _noHpDaruratCtrl.text.trim().isEmpty
          ? null
          : _noHpDaruratCtrl.text.trim()
      ..universitasId = univ!
      ..jurusanId = jurusan!
      ..divisiId = divisi!
      ..pembimbingId = pembimbing?.id
      ..namaPembimbing = pembimbing?.nama
      ..mulai = _tglMulai
      ..selesai = _tglSelesai
      ..suratPermohonan = _berkasSurat
      ..proposal = _berkasProposal
      ..cv = _berkasCv;

    setState(() => _menyimpan = true);
    try {
      final (p, msg) = await AdminService.editMahasiswa(
        widget.mahasiswa['id'] as int,
        f,
      );
      if (!mounted) return;
      AdminUi.pesan(context, msg);
      Navigator.pop(context, AdminUi.mapPengajuan(p));
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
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
                    child: const Icon(
                      Icons.edit_document,
                      color: AppColors.adminCyan,
                      size: 24,
                    ),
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
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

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
                  _buildSectionTitle(
                    Icons.person,
                    '1. Biodata Pribadi Mahasiswa',
                  ),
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
                  _buildUnderlineInput(
                    'Alamat Email *',
                    _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  _buildUnderlineInput(
                    'No. HP / WhatsApp *',
                    _noHpCtrl,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 14),
                  _buildUnderlineInput(
                    'Kontak Darurat (Orang Tua / Wali)',
                    _kontakDaruratCtrl,
                  ),
                  const SizedBox(height: 14),
                  _buildUnderlineInput(
                    'No. HP Kontak Darurat',
                    _noHpDaruratCtrl,
                    keyboardType: TextInputType.phone,
                  ),

                  const SizedBox(height: 24),
                  const Divider(color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 16),

                  _buildSectionTitle(
                    Icons.account_balance,
                    '2. Institusi Asal & Penempatan PLTU',
                  ),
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

                  _buildSectionTitle(
                    Icons.description,
                    '3. Perbarui Dokumen (Kosongkan jika tidak diubah)',
                  ),
                  const SizedBox(height: 14),
                  _buildUploadBox(
                    label: 'Ganti Surat Pengantar',
                    icon: Icons.edit_document,
                    title: 'Klik untuk Ubah Dokumen',
                    subtitle: 'PDF / DOC / JPG (Maks 4MB)',
                    fileName: _suratPengantar,
                    onTap: () => _gantiBerkas([
                      'pdf',
                      'doc',
                      'docx',
                      'txt',
                    ], (b) => _berkasSurat = b),
                  ),
                  const SizedBox(height: 12),
                  _buildUploadBox(
                    label: 'Ganti Proposal Magang',
                    icon: Icons.description,
                    title: 'Klik untuk Ubah Proposal',
                    subtitle: 'PDF / DOCX (Maks 4MB)',
                    fileName: _proposal,
                    onTap: () => _gantiBerkas([
                      'pdf',
                      'doc',
                      'docx',
                      'txt',
                    ], (b) => _berkasProposal = b),
                  ),
                  const SizedBox(height: 12),
                  _buildUploadBox(
                    label: 'Ganti File CV',
                    icon: Icons.badge_outlined,
                    title: 'Klik untuk Ubah CV',
                    subtitle: 'PDF / DOCX (Maks 4MB)',
                    fileName: _cv,
                    onTap: () => _gantiBerkas([
                      'pdf',
                      'doc',
                      'docx',
                      'txt',
                    ], (b) => _berkasCv = b),
                  ),

                  const SizedBox(height: 28),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1E293B),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _menyimpan ? null : _simpanPerubahan,
                        icon: _menyimpan
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          _menyimpan ? 'Menyimpan...' : 'Simpan Perubahan',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.adminCyan,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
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
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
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
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          key: ValueKey('$label$value${items.length}'),
          initialValue: items.contains(value) ? value : null,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.adminCyan,
          ),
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
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e.toString())))
              .toList(),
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
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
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
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Icon(
                  Icons.calendar_today,
                  color: AppColors.adminCyan,
                  size: 18,
                ),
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
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceGrey,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.adminCyan.withValues(alpha: 0.3),
                width: 1.2,
              ),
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
}
