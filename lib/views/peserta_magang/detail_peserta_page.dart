import 'peserta_magang_widgets.dart';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'detail_peserta_widgets.dart';
import 'edit_peserta_page.dart';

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
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _bukaEditPeserta() async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditPesertaPage(peserta: _pesertaData),
      ),
    );

    if (updated != null) {
      setState(() {
        _pesertaData = updated;
      });
      _showToast('Data peserta berhasil diperbarui!');
    }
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
              onResetPassword: () {
                PesertaMagangWidgets.showResetPasswordDialog(
                  context: context,
                  peserta: _pesertaData,
                  onPasswordSaved: (newPass) {
                    setState(() {
                      _pesertaData['passwordAwal'] = newPass;
                      _passwordCtrl.text = newPass;
                    });
                    _showToast('Password untuk ${_pesertaData['nama']} berhasil direset!');
                  },
                );
              },
            ),
            const SizedBox(height: 14),

            // 5. Kartu Dokumen Persyaratan
            DetailPesertaWidgets.buildDocumentsCard(),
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

