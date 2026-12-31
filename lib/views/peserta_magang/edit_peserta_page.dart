import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'edit_peserta_widgets.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import '../../utils/lampiran.dart';
import '../admin/admin_common.dart';

class EditPesertaPage extends StatefulWidget {
  final Map<String, dynamic> peserta;

  const EditPesertaPage({super.key, required this.peserta});

  @override
  State<EditPesertaPage> createState() => _EditPesertaPageState();
}

class _EditPesertaPageState extends State<EditPesertaPage> {
  late final TextEditingController _namaCtrl;
  late final TextEditingController _nimCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _noHpCtrl;
  late final TextEditingController _kontakDaruratCtrl;
  late final TextEditingController _noHpDaruratCtrl;

  late final TextEditingController _tglMulaiCtrl;
  late final TextEditingController _tglSelesaiCtrl;
  final TextEditingController _kampusBaruCtrl = TextEditingController();
  final TextEditingController _prodiBaruCtrl = TextEditingController();

  String? _cvFileName;
  String? _proposalFileName;
  String? _suratPengantarFileName;

  late String _selectedGender;
  late String _selectedKampus;
  late String _selectedProdi;
  late String _selectedDivisi;
  late String _selectedPembimbing;
  late String _selectedStatus;

  final _genderList = ['Perempuan', 'Laki-laki'];
  // Reference options; the current value is inserted in initState so the dropdown stays valid.
  final List<String> _kampusList = ['+ Tambah Kampus Baru...'];
  final List<String> _prodiList = ['+ Tambah Jurusan Baru...'];
  final List<String> _divisiList = [];
  final List<String> _pembimbingList = ['Belum Ditentukan'];
  Map<String, dynamic> _ref = {};
  bool _menyimpan = false;

  // Replacement files from the file picker.
  LampiranTerpilih? _berkasCv;
  LampiranTerpilih? _berkasProposal;
  LampiranTerpilih? _berkasSurat;

  static void _sisip(List<String> list, dynamic data, {bool diAkhir = false}) {
    for (final e in (data as List? ?? [])) {
      final n = (e as Map<String, dynamic>)['nama'] as String? ?? '';
      if (n.isEmpty || list.contains(n)) continue;
      diAkhir ? list.add(n) : list.insert(list.length - 1, n);
    }
  }

  String? _idDari(String kunci, String nama) {
    for (final e in (_ref[kunci] as List? ?? [])) {
      if ((e as Map<String, dynamic>)['nama'] == nama) return '${e['id']}';
    }
    return null;
  }

  final _statusList = ['Sedang Magang', 'Akan Magang', 'Selesai Magang'];

  @override
  void initState() {
    super.initState();
    final p = widget.peserta;

    _namaCtrl = TextEditingController(text: p['nama'] ?? '');
    _nimCtrl = TextEditingController(text: p['nim'] ?? '');
    _emailCtrl = TextEditingController(text: p['email'] ?? '');
    _noHpCtrl = TextEditingController(text: p['noHp'] ?? '');
    _kontakDaruratCtrl = TextEditingController(text: p['kontakDarurat'] ?? '');
    _noHpDaruratCtrl = TextEditingController(text: p['noHpDarurat'] ?? '');

    _tglMulaiCtrl = TextEditingController(text: p['tglMulai'] ?? '');
    _tglSelesaiCtrl = TextEditingController(text: p['tglSelesai'] ?? '');

    _selectedGender = p['jenisKelamin'] ?? '';
    if (!_genderList.contains(_selectedGender)) {
      _genderList.insert(0, _selectedGender);
    }

    _selectedKampus = p['kampus'] ?? '';
    if (!_kampusList.contains(_selectedKampus)) {
      _kampusList.insert(0, _selectedKampus);
    }

    _selectedProdi = p['prodi'] ?? '';
    if (!_prodiList.contains(_selectedProdi)) {
      _prodiList.insert(0, _selectedProdi);
    }

    _selectedDivisi = p['divisi'] ?? '';
    if (!_divisiList.contains(_selectedDivisi)) {
      _divisiList.add(_selectedDivisi);
    }

    _selectedPembimbing = p['pembimbing'] ?? '';
    if (!_pembimbingList.contains(_selectedPembimbing)) {
      _pembimbingList.add(_selectedPembimbing);
    }

    _selectedStatus = p['status'] ?? 'Sedang Magang';
    if (!_statusList.contains(_selectedStatus)) {
      _selectedStatus = 'Sedang Magang';
    }

    SuperAdminService.referensi()
        .then((d) {
          if (!mounted) return;
          setState(() {
            _ref = d;
            _sisip(_kampusList, d['universitas']);
            _sisip(_prodiList, d['jurusan']);
            _sisip(_divisiList, d['divisi'], diAkhir: true);
            _sisip(_pembimbingList, d['pembimbing'], diAkhir: true);
          });
        })
        .catchError((e) {
          if (mounted) {
            AdminUi.pesan(context, 'Gagal memuat pilihan: $e', error: true);
          }
        });
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _emailCtrl.dispose();
    _noHpCtrl.dispose();
    _kontakDaruratCtrl.dispose();
    _noHpDaruratCtrl.dispose();
    _tglMulaiCtrl.dispose();
    _tglSelesaiCtrl.dispose();
    _kampusBaruCtrl.dispose();
    _prodiBaruCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpanPerubahan() async {
    final kampusBaru = _selectedKampus == '+ Tambah Kampus Baru...';
    final prodiBaru = _selectedProdi == '+ Tambah Jurusan Baru...';
    final univ = kampusBaru ? 'new' : _idDari('universitas', _selectedKampus);
    final jurusan = prodiBaru ? 'new' : _idDari('jurusan', _selectedProdi);
    final divisi = _idDari('divisi', _selectedDivisi);
    final mulai = DateTime.tryParse(_tglMulaiCtrl.text.trim());
    final selesai = DateTime.tryParse(_tglSelesaiCtrl.text.trim());
    String? salah;
    if (_namaCtrl.text.trim().isEmpty ||
        _nimCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _noHpCtrl.text.trim().isEmpty) {
      salah = 'Nama, NIM, email, dan No. HP wajib diisi.';
    } else if ((kampusBaru && _kampusBaruCtrl.text.trim().isEmpty) ||
        (prodiBaru && _prodiBaruCtrl.text.trim().isEmpty)) {
      salah = 'Isi nama kampus / jurusan baru.';
    } else if (univ == null || jurusan == null || divisi == null) {
      salah = _ref.isEmpty
          ? 'Pilihan masih dimuat, coba lagi sebentar.'
          : 'Pilih kampus, jurusan, dan divisi.';
    } else if (mulai == null || selesai == null || selesai.isBefore(mulai)) {
      salah =
          'Tanggal harus format YYYY-MM-DD dan selesai tidak sebelum mulai.';
    }
    if (salah != null) {
      AdminUi.pesan(context, salah, error: true);
      return;
    }
    final pembimbing = _idDari('pembimbing', _selectedPembimbing);

    final f = FormMahasiswa()
      ..nama = _namaCtrl.text
      ..nim = _nimCtrl.text
      ..jenisKelamin = _selectedGender
      ..email = _emailCtrl.text
      ..telepon = _noHpCtrl.text
      ..kontakDaruratNama = _kontakDaruratCtrl.text.trim().isEmpty
          ? null
          : _kontakDaruratCtrl.text.trim()
      ..kontakDaruratTelepon = _noHpDaruratCtrl.text.trim().isEmpty
          ? null
          : _noHpDaruratCtrl.text.trim()
      ..universitasId = univ!
      ..universitasBaru = kampusBaru ? _kampusBaruCtrl.text.trim() : null
      ..jurusanId = jurusan!
      ..jurusanBaru = prodiBaru ? _prodiBaruCtrl.text.trim() : null
      ..divisiId = divisi!
      ..pembimbingId = pembimbing != null ? int.parse(pembimbing) : null
      ..mulai = mulai
      ..selesai = selesai
      ..status = _selectedStatus
      ..suratPermohonan = _berkasSurat
      ..proposal = _berkasProposal
      ..cv = _berkasCv;

    setState(() => _menyimpan = true);
    try {
      final (p, msg) = await SuperAdminService.editPeserta(
        widget.peserta['id'] as int,
        f,
      );
      if (!mounted) return;
      AdminUi.pesan(context, msg);
      Navigator.pop(context, AdminUi.mapPeserta(p));
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _pilihDokumen(String tipeDokumen) async {
    final ekstensi = tipeDokumen == 'Surat'
        ? ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png']
        : ['pdf', 'doc', 'docx'];
    final b = await AdminUi.pilihBerkas(context, ekstensi: ekstensi, maksMb: 5);
    if (b == null) return;
    setState(() {
      if (tipeDokumen == 'CV') {
        _berkasCv = b;
        _cvFileName = b.nama;
      } else if (tipeDokumen == 'Proposal') {
        _berkasProposal = b;
        _proposalFileName = b.nama;
      } else {
        _berkasSurat = b;
        _suratPengantarFileName = b.nama;
      }
    });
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Data Peserta Magang',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Perbarui biodata, divisi, atau status',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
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
            EditPesertaWidgets.buildHeaderInfo(),
            const SizedBox(height: 18),

            EditPesertaWidgets.buildSectionTitle(
              Icons.person_outline,
              '1. Biodata Pribadi Mahasiswa',
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'Nama Lengkap *',
              hint: 'Siti Nurhaliza',
              controller: _namaCtrl,
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'NIM / NISN *',
              hint: '2311102002',
              controller: _nimCtrl,
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildDropdownField(
              label: 'Jenis Kelamin *',
              value: _selectedGender,
              items: _genderList,
              onChanged: (v) => setState(() => _selectedGender = v!),
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'Alamat Email *',
              hint: 'siti.nurhaliza@pltu.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'No. HP / WhatsApp *',
              hint: '081234567802',
              controller: _noHpCtrl,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'Kontak Darurat (Orang Tua / Wali)',
              hint: 'Ibu Sri Wahyuni (Orang Tua)',
              controller: _kontakDaruratCtrl,
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'No. HP Kontak Darurat',
              hint: '081298765002',
              controller: _noHpDaruratCtrl,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 22),

            EditPesertaWidgets.buildSectionTitle(
              Icons.account_balance_outlined,
              '2. Institusi Asal & Penempatan PLTU',
            ),
            const SizedBox(height: 12),

            EditPesertaWidgets.buildDropdownField(
              label: 'Asal Kampus / Sekolah *',
              value: _selectedKampus,
              items: _kampusList,
              onChanged: (v) => setState(() => _selectedKampus = v!),
            ),
            if (_selectedKampus == '+ Tambah Kampus Baru...')
              EditPesertaWidgets.buildNewItemInputBox(
                hint: 'Tulis nama kampus baru...',
                controller: _kampusBaruCtrl,
              ),
            const SizedBox(height: 12),

            EditPesertaWidgets.buildDropdownField(
              label: 'Jurusan / Program Studi *',
              value: _selectedProdi,
              items: _prodiList,
              onChanged: (v) => setState(() => _selectedProdi = v!),
            ),
            if (_selectedProdi == '+ Tambah Jurusan Baru...')
              EditPesertaWidgets.buildNewItemInputBox(
                hint: 'Tulis nama jurusan baru...',
                controller: _prodiBaruCtrl,
              ),
            const SizedBox(height: 12),

            EditPesertaWidgets.buildDropdownField(
              label: 'Divisi Penempatan *',
              value: _selectedDivisi,
              items: _divisiList,
              onChanged: (v) => setState(() => _selectedDivisi = v!),
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildDropdownField(
              label: 'Pembimbing Lapangan',
              value: _selectedPembimbing,
              items: _pembimbingList,
              onChanged: (v) => setState(() => _selectedPembimbing = v!),
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'Tanggal Mulai Magang *',
              hint: '2026-10-01',
              controller: _tglMulaiCtrl,
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(
              label: 'Tanggal Selesai Magang *',
              hint: '2027-01-31',
              controller: _tglSelesaiCtrl,
            ),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildDropdownField(
              label: 'Status Pelaksanaan Magang *',
              value: _selectedStatus,
              items: _statusList,
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),
            const SizedBox(height: 22),

            EditPesertaWidgets.buildSectionTitle(
              Icons.description_outlined,
              '3. Perbarui Dokumen (Kosongkan jika tidak diubah)',
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: EditPesertaWidgets.buildUploadBox(
                    label: 'Ganti File CV',
                    title: 'Klik untuk Ubah CV',
                    subtitle: 'PDF, DOCX (Maks. 5MB)',
                    fileName: _cvFileName,
                    onTap: () => _pilihDokumen('CV'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: EditPesertaWidgets.buildUploadBox(
                    label: 'Ganti File Proposal',
                    title: 'Klik untuk Ubah Proposal',
                    subtitle: 'PDF, DOCX (Maks. 5MB)',
                    fileName: _proposalFileName,
                    onTap: () => _pilihDokumen('Proposal'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            EditPesertaWidgets.buildUploadBox(
              label: 'Ganti File Surat Pengantar Kampus',
              title: 'Klik untuk Ubah Surat Pengantar',
              subtitle: 'PDF, DOCX, JPG (Maks. 5MB)',
              fileName: _suratPengantarFileName,
              onTap: () => _pilihDokumen('Surat'),
            ),
            const SizedBox(height: 26),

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
                    onPressed: _menyimpan ? null : _simpanPerubahan,
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: const Text(
                      'Simpan Perubahan',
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
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
