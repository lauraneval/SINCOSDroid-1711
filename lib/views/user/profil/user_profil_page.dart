import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/akun.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../user_common.dart';
import 'user_profil_widgets.dart';

/// ============================================================================
/// FILE: user_profil_page.dart
/// FOLDER: lib/views/user/profil/
/// DESKRIPSI:
/// Halaman Profil Saya & Data Penempatan Peserta Magang (Gambar 4).
/// Nomor telepon & kontak darurat dapat diubah (sama dengan form profil web).
/// ============================================================================

class UserProfilPage extends StatefulWidget {
  const UserProfilPage({super.key});

  @override
  State<UserProfilPage> createState() => _UserProfilPageState();
}

class _UserProfilPageState extends State<UserProfilPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final _phoneCtrl = TextEditingController();
  final _daruratNamaCtrl = TextEditingController();
  final _daruratPhoneCtrl = TextEditingController();

  Mahasiswa? _mhs;
  String? _error;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _isiForm(AuthService.currentUser?.mahasiswa);
    _muat();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _daruratNamaCtrl.dispose();
    _daruratPhoneCtrl.dispose();
    super.dispose();
  }

  void _isiForm(Mahasiswa? mhs) {
    if (mhs == null) return;
    _mhs = mhs;
    _phoneCtrl.text = mhs.noTelepon ?? '';
    _daruratNamaCtrl.text = mhs.kontakDaruratNama ?? '';
    _daruratPhoneCtrl.text = mhs.kontakDaruratTelepon ?? '';
  }

  Future<void> _muat() async {
    try {
      final mhs = await PesertaService.profil();
      if (mounted) setState(() => _isiForm(mhs));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _simpanPerubahan() async {
    if (_menyimpan) return;
    // Ketiga field wajib diisi, sama dengan validasi web
    if (_phoneCtrl.text.trim().isEmpty || _daruratNamaCtrl.text.trim().isEmpty || _daruratPhoneCtrl.text.trim().isEmpty) {
      UserUi.pesan(context, 'Nomor telepon dan kontak darurat wajib diisi.', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _menyimpan = true);
    try {
      final mhs = await PesertaService.updateProfil(
        noTelepon: _phoneCtrl.text.trim(),
        kontakDaruratNama: _daruratNamaCtrl.text.trim(),
        kontakDaruratTelepon: _daruratPhoneCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() => _isiForm(mhs));
      UserUi.pesan(context, 'Data profil dan kontak darurat berhasil diperbarui.');
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final akun = AuthService.currentUser;
    final mhs = _mhs;
    final p = mhs?.penempatan;
    final periode = p?.tanggalMulai != null && p?.tanggalSelesai != null
        ? '${Fmt.tanggalPendek(p!.tanggalMulai!)} s/d ${Fmt.tanggalPendek(p.tanggalSelesai!)}'
        : '-';

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'profil',
        onLogout: () => UserUi.keluar(context),
      ),
      body: Column(
        children: [
          // 1. Topbar Header PLN & Profil
          UserProfilWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: akun?.nama ?? '',
          ),

          // 2. Konten Scrollable
          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: mhs == null
                    ? [_error != null ? UserUi.gagal(_error!, _muat) : UserUi.memuat()]
                    : [
                        // 1. Identitas Peserta Magang (Gambar 4 - Kiri)
                        UserProfilWidgets.buildIdentitasPesertaCard(
                          nama: mhs.nama,
                          nim: mhs.nim,
                          kampus: mhs.universitas ?? '-',
                          prodi: mhs.jurusan ?? '-',
                          email: mhs.email ?? akun?.email ?? '-',
                          phone: mhs.noTelepon ?? '-',
                        ),
                        const SizedBox(height: 14),

                        // 2. Kontak & Kontak Darurat (Gambar 4 - Kanan)
                        UserProfilWidgets.buildKontakDaruratCard(
                          phoneCtrl: _phoneCtrl,
                          daruratNamaCtrl: _daruratNamaCtrl,
                          daruratPhoneCtrl: _daruratPhoneCtrl,
                          onSimpan: _simpanPerubahan,
                        ),
                        if (_menyimpan)
                          const Padding(
                            padding: EdgeInsets.only(top: 6),
                            child: LinearProgressIndicator(color: AppColors.userLimeAccent, backgroundColor: AppColors.userCardBorder),
                          ),
                        const SizedBox(height: 14),

                        // 3. Rincian Penempatan PKL di PLTU Adipala (Gambar 4 - Bawah)
                        UserProfilWidgets.buildRincianPenempatanCard(
                          divisi: p?.divisi ?? 'Belum Ditentukan',
                          pembimbing: p?.namaPembimbing ?? 'Belum Diplot',
                          periode: periode,
                          status: p?.status ?? '-',
                        ),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
