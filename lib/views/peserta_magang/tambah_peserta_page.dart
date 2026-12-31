import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'tambah_peserta_widgets.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import '../../utils/lampiran.dart';
import '../admin/admin_common.dart';

const _pilih = '-- Pilih --';
const _tambahBaru = '+ Tambah baru...';

class TambahPesertaPage extends StatefulWidget {
  const TambahPesertaPage({super.key});

  @override
  State<TambahPesertaPage> createState() => _TambahPesertaPageState();
}

class _TambahPesertaPageState extends State<TambahPesertaPage> {
  final _namaCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _kontakDaruratCtrl = TextEditingController();
  final _hpDaruratCtrl = TextEditingController();

  String _jenisKelamin = 'Laki-laki';
  String _asalKampus = _pilih;
  String _prodi = _pilih;
  String _divisi = _pilih;
  String _pembimbing = 'Belum Ditentukan';
  String? _kampusBaru;
  String? _prodiBaru;

  Map<String, dynamic> _ref = {};
  bool _menyimpan = false;
  LampiranTerpilih? _cv;
  LampiranTerpilih? _proposal;
  LampiranTerpilih? _surat;

  List<String> _nama(String k) => [
    for (final e in (_ref[k] as List? ?? []))
      (e as Map<String, dynamic>)['nama'] as String,
  ];
  List<String> get _listKampus =>
      {_pilih, ..._nama('universitas'), ?_kampusBaru, _tambahBaru}.toList();
  List<String> get _listProdi =>
      {_pilih, ..._nama('jurusan'), ?_prodiBaru, _tambahBaru}.toList();
  List<String> get _listDivisi => {_pilih, ..._nama('divisi')}.toList();
  List<String> get _listPembimbing =>
      {'Belum Ditentukan', ..._nama('pembimbing')}.toList();

  String? _idDari(String k, String nama) {
    for (final e in (_ref[k] as List? ?? [])) {
      if ((e as Map<String, dynamic>)['nama'] == nama) return '${e['id']}';
    }
    return null;
  }

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // Internship period defaults to today plus three months.
  final _tglMulaiCtrl = TextEditingController(text: _iso(DateTime.now()));
  final _tglSelesaiCtrl = TextEditingController(
    text: _iso(DateTime.now().add(const Duration(days: 90))),
  );

  @override
  void initState() {
    super.initState();
    SuperAdminService.referensi()
        .then((d) {
          if (mounted) setState(() => _ref = d);
        })
        .catchError((e) {
          if (mounted) {
            AdminUi.pesan(context, 'Gagal memuat pilihan: $e', error: true);
          }
        });
  }

  Future<void> _pilihKampus(String? v) async {
    if (v == _tambahBaru) {
      final n = await AdminUi.mintaTeks(
        context,
        judul: 'Kampus / Sekolah Baru',
        tombol: 'Gunakan',
        wajib: true,
      );
      if (n != null && n.isNotEmpty) {
        setState(() => _asalKampus = _kampusBaru = n);
      }
      return;
    }
    setState(() => _asalKampus = v!);
  }

  Future<void> _pilihProdi(String? v) async {
    if (v == _tambahBaru) {
      final n = await AdminUi.mintaTeks(
        context,
        judul: 'Jurusan / Program Studi Baru',
        tombol: 'Gunakan',
        wajib: true,
      );
      if (n != null && n.isNotEmpty) setState(() => _prodi = _prodiBaru = n);
      return;
    }
    setState(() => _prodi = v!);
  }

  Future<void> _pilihBerkas(
    List<String> ekstensi,
    void Function(LampiranTerpilih) simpan,
  ) async {
    final b = await AdminUi.pilihBerkas(context, ekstensi: ekstensi, maksMb: 5);
    if (b != null) setState(() => simpan(b));
  }

  Future<void> _simpan() async {
    final kampusBaru = _kampusBaru != null && _asalKampus == _kampusBaru;
    final prodiBaru = _prodiBaru != null && _prodi == _prodiBaru;
    final univ = kampusBaru ? 'new' : _idDari('universitas', _asalKampus);
    final jurusan = prodiBaru ? 'new' : _idDari('jurusan', _prodi);
    final divisi = _idDari('divisi', _divisi);
    final mulai = DateTime.tryParse(_tglMulaiCtrl.text);
    final selesai = DateTime.tryParse(_tglSelesaiCtrl.text);
    String? salah;
    if (_namaCtrl.text.trim().isEmpty ||
        _nimCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _hpCtrl.text.trim().isEmpty) {
      salah = 'Nama, NIM, email, dan No. HP wajib diisi.';
    } else if (univ == null || jurusan == null || divisi == null) {
      salah = 'Pilih asal kampus, jurusan, dan divisi penempatan.';
    } else if (mulai == null || selesai == null || selesai.isBefore(mulai)) {
      salah = 'Periksa tanggal mulai & selesai magang.';
    } else if (_buatAkunPortal &&
        _passwordPortalCtrl.text.isNotEmpty &&
        _passwordPortalCtrl.text.length < 6) {
      salah = 'Password akun portal minimal 6 karakter.';
    }
    if (salah != null) {
      AdminUi.pesan(context, salah, error: true);
      return;
    }
    final pembimbing = _idDari('pembimbing', _pembimbing);
    final f = FormMahasiswa()
      ..nama = _namaCtrl.text
      ..nim = _nimCtrl.text
      ..jenisKelamin = _jenisKelamin
      ..email = _emailCtrl.text
      ..telepon = _hpCtrl.text
      ..kontakDaruratNama = _kontakDaruratCtrl.text.trim().isEmpty
          ? null
          : _kontakDaruratCtrl.text.trim()
      ..kontakDaruratTelepon = _hpDaruratCtrl.text.trim().isEmpty
          ? null
          : _hpDaruratCtrl.text.trim()
      ..universitasId = univ!
      ..universitasBaru = kampusBaru ? _kampusBaru : null
      ..jurusanId = jurusan!
      ..jurusanBaru = prodiBaru ? _prodiBaru : null
      ..divisiId = divisi!
      ..pembimbingId = pembimbing != null ? int.parse(pembimbing) : null
      ..mulai = mulai
      ..selesai = selesai
      ..cv = _cv
      ..proposal = _proposal
      ..suratPermohonan = _surat
      ..buatAkun = _buatAkunPortal
      ..passwordAkun = _passwordPortalCtrl.text;

    setState(() => _menyimpan = true);
    try {
      final (_, msg) = await SuperAdminService.tambahPeserta(f);
      if (!mounted) return;
      AdminUi.pesan(context, msg);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  bool _buatAkunPortal = true;
  final _passwordPortalCtrl = TextEditingController(text: 'mhs123');

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _emailCtrl.dispose();
    _hpCtrl.dispose();
    _kontakDaruratCtrl.dispose();
    _hpDaruratCtrl.dispose();
    _tglMulaiCtrl.dispose();
    _tglSelesaiCtrl.dispose();
    _passwordPortalCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(
        () => ctrl.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}",
      );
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
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset('assets/logo-pln.png', height: 24, fit: BoxFit.contain),
            const SizedBox(width: 8),
            Container(height: 18, width: 1, color: const Color(0xFFCBD5E1)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Tambah Peserta Baru',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.adminCyanLight,
                    child: Icon(Icons.school, color: AppColors.adminCyan),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tambah Peserta Magang Baru',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Lengkapi biodata, penempatan divisi, dan berkas persyaratan.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            TambahPesertaWidgets.buildSectionHeader(
              Icons.person,
              '1. Biodata Pribadi',
            ),
            TambahPesertaWidgets.buildInputField(
              label: 'Nama Lengkap *',
              hint: 'Contoh: Muhammad Farhan',
              controller: _namaCtrl,
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(
              label: 'NIM / NISN *',
              hint: 'Contoh: 2311102045',
              controller: _nimCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(
              label: 'Jenis Kelamin *',
              value: _jenisKelamin,
              items: const ['Laki-laki', 'Perempuan'],
              onChanged: (v) => setState(() => _jenisKelamin = v!),
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(
              label: 'Alamat Email *',
              hint: 'mhs@email.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(
              label: 'No. HP / WhatsApp *',
              hint: 'Contoh: 081234567890',
              controller: _hpCtrl,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(
              label: 'Kontak Darurat (Orang Tua / Wali)',
              hint: 'Contoh: Joko Widodo (Ayah)',
              controller: _kontakDaruratCtrl,
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(
              label: 'No. HP Kontak Darurat',
              hint: 'Contoh: 081987654321',
              controller: _hpDaruratCtrl,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),

            TambahPesertaWidgets.buildSectionHeader(
              Icons.account_balance,
              '2. Institusi & Penempatan PLTU',
            ),
            TambahPesertaWidgets.buildDropdownField(
              label: 'Asal Kampus / Sekolah *',
              value: _asalKampus,
              items: _listKampus,
              onChanged: _pilihKampus,
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(
              label: 'Jurusan / Program Studi *',
              value: _prodi,
              items: _listProdi,
              onChanged: _pilihProdi,
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(
              label: 'Divisi Penempatan *',
              value: _divisi,
              items: _listDivisi,
              onChanged: (v) => setState(() => _divisi = v!),
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(
              label: 'Pembimbing Lapangan',
              value: _pembimbing,
              items: _listPembimbing,
              onChanged: (v) => setState(() => _pembimbing = v!),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TambahPesertaWidgets.buildInputField(
                    label: 'Tanggal Mulai *',
                    hint: 'YYYY-MM-DD',
                    controller: _tglMulaiCtrl,
                    readOnly: true,
                    suffixIcon: Icons.calendar_month,
                    onTap: () => _pilihTanggal(_tglMulaiCtrl),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TambahPesertaWidgets.buildInputField(
                    label: 'Tanggal Selesai *',
                    hint: 'YYYY-MM-DD',
                    controller: _tglSelesaiCtrl,
                    readOnly: true,
                    suffixIcon: Icons.calendar_month,
                    onTap: () => _pilihTanggal(_tglSelesaiCtrl),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            TambahPesertaWidgets.buildSectionHeader(
              Icons.note_add_outlined,
              '3. Dokumen Persyaratan (Opsional)',
            ),
            Row(
              children: [
                Expanded(
                  child: TambahPesertaWidgets.buildUploadBox(
                    label: 'Curriculum Vitae (CV)',
                    title: _cv?.nama ?? 'Upload CV',
                    subtitle: 'PDF, DOCX (Maks 5MB)',
                    onTap: () =>
                        _pilihBerkas(['pdf', 'doc', 'docx'], (b) => _cv = b),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TambahPesertaWidgets.buildUploadBox(
                    label: 'Proposal Magang',
                    title: _proposal?.nama ?? 'Upload Proposal',
                    subtitle: 'PDF, DOCX (Maks 5MB)',
                    onTap: () => _pilihBerkas([
                      'pdf',
                      'doc',
                      'docx',
                    ], (b) => _proposal = b),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildUploadBox(
              label: 'Surat Pengantar Kampus / Permohonan',
              title: _surat?.nama ?? 'Upload Surat Pengantar',
              subtitle: 'PDF, DOCX, JPG (Maks 5MB)',
              onTap: () => _pilihBerkas([
                'pdf',
                'doc',
                'docx',
                'jpg',
                'jpeg',
                'png',
              ], (b) => _surat = b),
            ),
            const SizedBox(height: 20),

            TambahPesertaWidgets.buildSectionHeader(
              Icons.vpn_key_outlined,
              '4. Akun Portal Peserta',
            ),
            TambahPesertaWidgets.buildPortalAccountBox(
              isChecked: _buatAkunPortal,
              onChecked: (v) => setState(() => _buatAkunPortal = v ?? false),
              passwordCtrl: _passwordPortalCtrl,
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _menyimpan ? null : _simpan,
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: Text(
                      _menyimpan ? 'Menyimpan...' : 'Simpan Peserta Magang',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
