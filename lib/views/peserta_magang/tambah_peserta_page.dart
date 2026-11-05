import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'tambah_peserta_widgets.dart';

class TambahPesertaPage extends StatefulWidget {
  const TambahPesertaPage({super.key});

  @override
  State<TambahPesertaPage> createState() => _TambahPesertaPageState();
}

class _TambahPesertaPageState extends State<TambahPesertaPage> {
  // Controller Biodata Pribadi
  final _namaCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _kontakDaruratCtrl = TextEditingController();
  final _hpDaruratCtrl = TextEditingController();

  // Dropdown Values
  String _jenisKelamin = 'Laki-laki';
  String _asalKampus = 'Telkom University';
  String _prodi = 'S1 Sistem Informasi';
  String _divisi = 'SDM & Umum';
  String _pembimbing = 'Budi Santoso, S.T.';

  // Tanggal Magang
  final _tglMulaiCtrl = TextEditingController(text: '2026-11-03');
  final _tglSelesaiCtrl = TextEditingController(text: '2027-02-03');

  // Akun Portal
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
      setState(() => ctrl.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}");
    }
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 1), behavior: SnackBarBehavior.floating),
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
              child: Text(
                'Tambah Peserta Baru',
                style: TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),

      // Form Utama yang Bisa Di-scroll
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Info Tambah Peserta
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder)),
              child: const Row(
                children: [
                  CircleAvatar(radius: 20, backgroundColor: AppColors.adminCyanLight, child: Icon(Icons.school, color: AppColors.adminCyan)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tambah Peserta Magang Baru', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                        SizedBox(height: 2),
                        Text('Lengkapi biodata, penempatan divisi, dan berkas persyaratan.', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 1. BIODATA PRIBADI
            TambahPesertaWidgets.buildSectionHeader(Icons.person, '1. Biodata Pribadi'),
            TambahPesertaWidgets.buildInputField(label: 'Nama Lengkap *', hint: 'Contoh: Muhammad Farhan', controller: _namaCtrl),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(label: 'NIM / NISN *', hint: 'Contoh: 2311102045', controller: _nimCtrl, keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(label: 'Jenis Kelamin *', value: _jenisKelamin, items: const ['Laki-laki', 'Perempuan'], onChanged: (v) => setState(() => _jenisKelamin = v!)),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(label: 'Alamat Email *', hint: 'mhs@email.com', controller: _emailCtrl, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(label: 'No. HP / WhatsApp *', hint: 'Contoh: 081234567890', controller: _hpCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(label: 'Kontak Darurat (Orang Tua / Wali)', hint: 'Contoh: Joko Widodo (Ayah)', controller: _kontakDaruratCtrl),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildInputField(label: 'No. HP Kontak Darurat', hint: 'Contoh: 081987654321', controller: _hpDaruratCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: 20),

            // 2. INSTITUSI & PENEMPATAN PLTU
            TambahPesertaWidgets.buildSectionHeader(Icons.account_balance, '2. Institusi & Penempatan PLTU'),
            TambahPesertaWidgets.buildDropdownField(label: 'Asal Kampus / Sekolah *', value: _asalKampus, items: const ['Telkom University', 'Universitas Diponegoro', 'Universitas Negeri Semarang', 'Lainnya'], onChanged: (v) => setState(() => _asalKampus = v!)),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(label: 'Jurusan / Program Studi *', value: _prodi, items: const ['S1 Sistem Informasi', 'S1 Informatika', 'D3 Teknik Elektro', 'Lainnya'], onChanged: (v) => setState(() => _prodi = v!)),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(label: 'Divisi Penempatan *', value: _divisi, items: const ['SDM & Umum', 'Sistem Informasi', 'Operasi & Pemeliharaan'], onChanged: (v) => setState(() => _divisi = v!)),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildDropdownField(label: 'Pembimbing Lapangan', value: _pembimbing, items: const ['Budi Santoso, S.T.', 'Kang Cihuy', 'Belum Ditentukan'], onChanged: (v) => setState(() => _pembimbing = v!)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TambahPesertaWidgets.buildInputField(label: 'Tanggal Mulai *', hint: 'YYYY-MM-DD', controller: _tglMulaiCtrl, readOnly: true, suffixIcon: Icons.calendar_month, onTap: () => _pilihTanggal(_tglMulaiCtrl))),
                const SizedBox(width: 10),
                Expanded(child: TambahPesertaWidgets.buildInputField(label: 'Tanggal Selesai *', hint: 'YYYY-MM-DD', controller: _tglSelesaiCtrl, readOnly: true, suffixIcon: Icons.calendar_month, onTap: () => _pilihTanggal(_tglSelesaiCtrl))),
              ],
            ),
            const SizedBox(height: 20),

            // 3. DOKUMEN PERSYARATAN (OPSIONAL)
            TambahPesertaWidgets.buildSectionHeader(Icons.note_add_outlined, '3. Dokumen Persyaratan (Opsional)'),
            Row(
              children: [
                Expanded(child: TambahPesertaWidgets.buildUploadBox(label: 'Curriculum Vitae (CV)', title: 'Upload CV', subtitle: 'PDF, DOCX (Maks 5MB)', onTap: () => _showToast('Pilih file CV'))),
                const SizedBox(width: 10),
                Expanded(child: TambahPesertaWidgets.buildUploadBox(label: 'Proposal Magang', title: 'Upload Proposal', subtitle: 'PDF, DOCX (Maks 5MB)', onTap: () => _showToast('Pilih file Proposal'))),
              ],
            ),
            const SizedBox(height: 10),
            TambahPesertaWidgets.buildUploadBox(label: 'Surat Pengantar Kampus / Permohonan', title: 'Upload Surat Pengantar', subtitle: 'PDF, DOCX, JPG (Maks 5MB)', onTap: () => _showToast('Pilih Surat Pengantar')),
            const SizedBox(height: 20),

            // 4. AKUN PORTAL PESERTA
            TambahPesertaWidgets.buildSectionHeader(Icons.vpn_key_outlined, '4. Akun Portal Peserta'),
            TambahPesertaWidgets.buildPortalAccountBox(
              isChecked: _buatAkunPortal,
              onChecked: (v) => setState(() => _buatAkunPortal = v ?? false),
              passwordCtrl: _passwordPortalCtrl,
            ),
            const SizedBox(height: 24),

            // TOMBOL AKSI: BATAL & SIMPAN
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
                    onPressed: () {
                      _showToast('Peserta magang berhasil disimpan!');
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.save, size: 18, color: Colors.white),
                    label: const Text('Simpan Peserta Magang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

