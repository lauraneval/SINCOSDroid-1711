import 'peserta_magang_widgets.dart';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'detail_peserta_widgets.dart';
import 'edit_peserta_page.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import '../admin/admin_common.dart';

class DetailPesertaPage extends StatefulWidget {
  final Map<String, dynamic> peserta;

  const DetailPesertaPage({
    super.key,
    required this.peserta,
  });

  @override
  State<DetailPesertaPage> createState() => _DetailPesertaPageState();
}

class _DetailPesertaPageState extends State<DetailPesertaPage> {
  late final TextEditingController _passwordCtrl;
  late Map<String, dynamic> _pesertaData;

  @override
  void initState() {
    super.initState();
    _pesertaData = Map<String, dynamic>.from(widget.peserta);
    _passwordCtrl = TextEditingController(text: _pesertaData['passwordAwal'] ?? 'mhs123');
    _muat();
  }

  Map<String, dynamic>? _pengajuan;

  /// Data terbaru peserta + berkas pengajuan dari API
  Future<void> _muat() async {
    try {
      final d = await SuperAdminService.detailPeserta(_pesertaData['id'] as int);
      if (!mounted) return;
      setState(() {
        _pesertaData = {..._pesertaData, ...AdminUi.mapPeserta(PesertaSA.fromJson(d)), 'nipPembimbing': '-', 'emailPembimbing': '-'};
        _pengajuan = d['pengajuan'] as Map<String, dynamic>?;
      });
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
    }
  }

  Future<void> _aksiAkun() async {
    if (_pesertaData['punyaAkun'] != true) {
      final ok = await AdminUi.konfirmasi(context, judul: 'Buat Akun Portal?', isi: 'Buat akun portal untuk ${_pesertaData['nama']} (username NIM, password awal mhs123)?', tombol: 'Buat Akun', warna: AppColors.adminCyan);
      if (!ok || !mounted) return;
      if (await AdminUi.jalankan(context, () => SuperAdminService.buatAkunPeserta(_pesertaData['id'] as int))) _muat();
      return;
    }
    PesertaMagangWidgets.showResetPasswordDialog(
      context: context,
      peserta: _pesertaData,
      onPasswordSaved: (newPass) async {
        if (newPass.length < 6) {
          AdminUi.pesan(context, 'Password minimal 6 karakter.', error: true);
          return;
        }
        if (await AdminUi.jalankan(context, () => SuperAdminService.resetPasswordPeserta(_pesertaData['id'] as int, password: newPass)) && mounted) {
          setState(() => _passwordCtrl.text = newPass);
        }
      },
    );
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _bukaEditPeserta() async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditPesertaPage(peserta: _pesertaData),
      ),
    );

    if (updated != null) _muat();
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
          onPressed: () => Navigator.pop(context, _pesertaData),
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
                    'Detail Peserta Magang',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Profil peserta & verifikasi berkas persyaratan',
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

      // Konten Detail Scrollable
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Kartu Profil Mahasiswa Utama
            DetailPesertaWidgets.buildProfileCard(_pesertaData),
            const SizedBox(height: 14),

            // 2. Kartu Informasi Kontak & Pribadi
            DetailPesertaWidgets.buildContactInfoCard(_pesertaData),
            const SizedBox(height: 14),

            // 3. Kartu Penempatan & Pembimbing
            DetailPesertaWidgets.buildPlacementCard(_pesertaData),
            const SizedBox(height: 14),

            // 4. Kartu Akun Portal Peserta
            DetailPesertaWidgets.buildPortalAccountCard(
              peserta: _pesertaData,
              passwordCtrl: _passwordCtrl,
              onResetPassword: _aksiAkun,
            ),
            const SizedBox(height: 14),

            // 5. Kartu Dokumen Persyaratan
            DetailPesertaWidgets.buildDocumentsCard(
              cvUrl: _pengajuan?['cv_url'],
              proposalUrl: _pengajuan?['proposal_url'],
              suratUrl: _pengajuan?['surat_permohonan_url'],
              onOpen: (url) => AdminUi.bukaUrl(context, url),
            ),
            const SizedBox(height: 24),

            // 6. Tombol Aksi Bawah: Kembali & Edit Data Peserta
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, _pesertaData),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      backgroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Kembali',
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
                    onPressed: _bukaEditPeserta,
                    icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white),
                    label: const Text(
                      'Edit Data Peserta',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

