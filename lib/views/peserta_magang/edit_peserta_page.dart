import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'edit_peserta_widgets.dart';

class EditPesertaPage extends StatefulWidget {
  final Map<String, dynamic> peserta;

  const EditPesertaPage({
    super.key,
    required this.peserta,
  });

  @override
  State<EditPesertaPage> createState() => _EditPesertaPageState();
}

class _EditPesertaPageState extends State<EditPesertaPage> {
  // Controller Biodata Pribadi
  late final TextEditingController _namaCtrl;
  late final TextEditingController _nimCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _noHpCtrl;
  late final TextEditingController _kontakDaruratCtrl;
  late final TextEditingController _noHpDaruratCtrl;

  // Controller Institusi & Penempatan
  late final TextEditingController _tglMulaiCtrl;
  late final TextEditingController _tglSelesaiCtrl;
  final TextEditingController _kampusBaruCtrl = TextEditingController();
  final TextEditingController _prodiBaruCtrl = TextEditingController();

  // State Nama File Dokumen yang Baru Diunggah
  String? _cvFileName;
  String? _proposalFileName;
  String? _suratPengantarFileName;

  // Pilihan Dropdown
  late String _selectedGender;
  late String _selectedKampus;
  late String _selectedProdi;
  late String _selectedDivisi;
  late String _selectedPembimbing;
  late String _selectedStatus;

  // Daftar Opsi Dropdown (Termasuk opsi tambah baru sesuai Gambar 1)
  final _genderList = ['Perempuan', 'Laki-laki'];
  final _kampusList = [
    'Telkom University',
    'Universitas Diponegoro',
    'Institut Teknologi Bandung',
    'Universitas Gadjah Mada',
    '+ Tambah Kampus Baru...',
  ];
  final _prodiList = [
    'S1 Sistem Informasi',
    'S1 Informatika',
    'D3 Teknik Informatika',
    'S1 Teknik Elektro',
    '+ Tambah Jurusan Baru...',
  ];
  final _divisiList = ['SDM & Umum', 'Sistem Informasi', 'Operasi & Pemeliharaan', 'Belum Diatur'];
  final _pembimbingList = ['Budi Santoso, S.T.', 'Kang Cihuy', 'Belum Ditentukan'];
  final _statusList = ['Sedang Magang', 'Akan Magang', 'Selesai Magang'];

  @override
  void initState() {
    super.initState();
    final p = widget.peserta;

    _namaCtrl = TextEditingController(text: p['nama'] ?? '');
    _nimCtrl = TextEditingController(text: p['nim'] ?? '');
    _emailCtrl = TextEditingController(text: p['email'] ?? 'siti.nurhaliza@pltu.com');
    _noHpCtrl = TextEditingController(text: p['noHp'] ?? '081234567802');
    _kontakDaruratCtrl = TextEditingController(text: p['kontakDarurat'] ?? 'Ibu Sri Wahyuni (Orang Tua)');
    _noHpDaruratCtrl = TextEditingController(text: p['noHpDarurat'] ?? '081298765002');

    _tglMulaiCtrl = TextEditingController(text: p['tglMulai'] ?? '2026-10-01');
    _tglSelesaiCtrl = TextEditingController(text: p['tglSelesai'] ?? '2027-01-31');

    _selectedGender = p['jenisKelamin'] ?? 'Perempuan';
    if (!_genderList.contains(_selectedGender)) _genderList.insert(0, _selectedGender);

    _selectedKampus = p['kampus'] ?? 'Telkom University';
    if (!_kampusList.contains(_selectedKampus)) _kampusList.insert(0, _selectedKampus);

    _selectedProdi = p['prodi'] ?? 'S1 Sistem Informasi';
    if (!_prodiList.contains(_selectedProdi)) _prodiList.insert(0, _selectedProdi);

    _selectedDivisi = p['divisi'] ?? 'SDM & Umum';
    if (!_divisiList.contains(_selectedDivisi)) _divisiList.add(_selectedDivisi);

    _selectedPembimbing = p['pembimbing'] ?? 'Budi Santoso, S.T.';
    if (!_pembimbingList.contains(_selectedPembimbing)) _pembimbingList.add(_selectedPembimbing);

    _selectedStatus = p['status'] ?? 'Sedang Magang';
    if (!_statusList.contains(_selectedStatus)) _statusList.add(_selectedStatus);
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

  void _simpanPerubahan() {
    final updated = Map<String, dynamic>.from(widget.peserta);
    updated['nama'] = _namaCtrl.text.trim();
    updated['nim'] = _nimCtrl.text.trim();
    updated['email'] = _emailCtrl.text.trim();
    updated['noHp'] = _noHpCtrl.text.trim();
    updated['kontakDarurat'] = _kontakDaruratCtrl.text.trim();
    updated['noHpDarurat'] = _noHpDaruratCtrl.text.trim();
    updated['jenisKelamin'] = _selectedGender;

    // Jika memilih tambah baru, gunakan teks yang diketik pengguna
    if (_selectedKampus == '+ Tambah Kampus Baru...' && _kampusBaruCtrl.text.trim().isNotEmpty) {
      updated['kampus'] = _kampusBaruCtrl.text.trim();
    } else {
      updated['kampus'] = _selectedKampus;
    }

    if (_selectedProdi == '+ Tambah Jurusan Baru...' && _prodiBaruCtrl.text.trim().isNotEmpty) {
      updated['prodi'] = _prodiBaruCtrl.text.trim();
    } else {
      updated['prodi'] = _selectedProdi;
    }

    updated['divisi'] = _selectedDivisi;
    updated['pembimbing'] = _selectedPembimbing;
    updated['status'] = _selectedStatus;
    updated['tglMulai'] = _tglMulaiCtrl.text.trim();
    updated['tglSelesai'] = _tglSelesaiCtrl.text.trim();

    if (_cvFileName != null) updated['cvFile'] = _cvFileName;
    if (_proposalFileName != null) updated['proposalFile'] = _proposalFileName;
    if (_suratPengantarFileName != null) updated['suratPengantarFile'] = _suratPengantarFileName;

    Navigator.pop(context, updated);
  }

  void _pilihDokumen(String tipeDokumen) {
    setState(() {
      if (tipeDokumen == 'CV') {
        _cvFileName = 'CV_${_namaCtrl.text.replaceAll(' ', '_')}_Baru.pdf';
      } else if (tipeDokumen == 'Proposal') {
        _proposalFileName = 'Proposal_Magang_${_namaCtrl.text.replaceAll(' ', '_')}.pdf';
      } else if (tipeDokumen == 'Surat') {
        _suratPengantarFileName = 'Surat_Pengantar_${_namaCtrl.text.replaceAll(' ', '_')}.pdf';
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Berkas $tipeDokumen berhasil dipilih!'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,

      // AppBar Mobile
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset(
              'assets/logo-pln.png',
              height: 24,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Container(
              height: 18,
              width: 1,
              color: const Color(0xFFCBD5E1),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Data Peserta Magang',
                    style: TextStyle(color: AppColors.textDark, fontSize: 15.5, fontWeight: FontWeight.bold),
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

      // Formulir Scrollable
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info
            EditPesertaWidgets.buildHeaderInfo(),
            const SizedBox(height: 18),

            // 1. Seksi Biodata Pribadi
            EditPesertaWidgets.buildSectionTitle(Icons.person_outline, '1. Biodata Pribadi Mahasiswa'),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'Nama Lengkap *', hint: 'Siti Nurhaliza', controller: _namaCtrl),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'NIM / NISN *', hint: '2311102002', controller: _nimCtrl),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildDropdownField(label: 'Jenis Kelamin *', value: _selectedGender, items: _genderList, onChanged: (v) => setState(() => _selectedGender = v!)),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'Alamat Email *', hint: 'siti.nurhaliza@pltu.com', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'No. HP / WhatsApp *', hint: '081234567802', controller: _noHpCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'Kontak Darurat (Orang Tua / Wali)', hint: 'Ibu Sri Wahyuni (Orang Tua)', controller: _kontakDaruratCtrl),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'No. HP Kontak Darurat', hint: '081298765002', controller: _noHpDaruratCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: 22),

            // 2. Seksi Institusi Asal & Penempatan PLTU (Sesuai Gambar 1)
            EditPesertaWidgets.buildSectionTitle(Icons.account_balance_outlined, '2. Institusi Asal & Penempatan PLTU'),
            const SizedBox(height: 12),

            // Asal Kampus / Sekolah dengan Opsi Tambah Baru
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

            // Jurusan / Program Studi dengan Opsi Tambah Baru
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

            EditPesertaWidgets.buildDropdownField(label: 'Divisi Penempatan *', value: _selectedDivisi, items: _divisiList, onChanged: (v) => setState(() => _selectedDivisi = v!)),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildDropdownField(label: 'Pembimbing Lapangan', value: _selectedPembimbing, items: _pembimbingList, onChanged: (v) => setState(() => _selectedPembimbing = v!)),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'Tanggal Mulai Magang *', hint: '2026-10-01', controller: _tglMulaiCtrl),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildInputField(label: 'Tanggal Selesai Magang *', hint: '2027-01-31', controller: _tglSelesaiCtrl),
            const SizedBox(height: 12),
            EditPesertaWidgets.buildDropdownField(label: 'Status Pelaksanaan Magang *', value: _selectedStatus, items: _statusList, onChanged: (v) => setState(() => _selectedStatus = v!)),
            const SizedBox(height: 22),

            // 3. Seksi Perbarui Dokumen (Sesuai Gambar 2)
            EditPesertaWidgets.buildSectionTitle(Icons.description_outlined, '3. Perbarui Dokumen (Kosongkan jika tidak diubah)'),
            const SizedBox(height: 12),

            // Baris Kotak Upload CV & Proposal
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

            // Kotak Upload Surat Pengantar Kampus (Full Width)
            EditPesertaWidgets.buildUploadBox(
              label: 'Ganti File Surat Pengantar Kampus',
              title: 'Klik untuk Ubah Surat Pengantar',
              subtitle: 'PDF, DOCX, JPG (Maks. 5MB)',
              fileName: _suratPengantarFileName,
              onTap: () => _pilihDokumen('Surat'),
            ),
            const SizedBox(height: 26),

            // Tombol Aksi Bawah: Batal & Simpan Perubahan
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text('Batal', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _simpanPerubahan,
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
