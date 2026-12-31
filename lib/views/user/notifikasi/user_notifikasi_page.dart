import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../aduan/user_aduan_page.dart';
import '../arsip_nilai/user_arsip_nilai_page.dart';
import '../cuti_izin/user_cuti_izin_page.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../info_perusahaan/user_info_perusahaan_page.dart';
import '../logbook/user_logbook_page.dart';
import '../presensi/user_presensi_page.dart';
import '../profil/user_profil_page.dart';
import '../user_common.dart';
import '../../admin/admin_dashboard_widgets.dart';
import '../../admin/admin_kelola_akun_widgets.dart';
import '../../admin/data_mahasiswa_page.dart';
import '../../pembimbing/dashboard/pembimbing_dashboard_widgets.dart';
import '../../pembimbing/aduan/pembimbing_aduan_page.dart';
import '../../pembimbing/cuti_izin/pembimbing_cuti_izin_page.dart';
import '../../pembimbing/logbook/pembimbing_logbook_page.dart';
import '../../pembimbing/presensi/pembimbing_presensi_page.dart';
import '../../pembimbing/pembimbing_common.dart';

/// Notifications for every role, opened from the header bell. Tapping a
/// notification marks it as read and opens the related page.

class UserNotifikasiPage extends StatefulWidget {
  const UserNotifikasiPage({super.key});

  @override
  State<UserNotifikasiPage> createState() => _UserNotifikasiPageState();
}

class _UserNotifikasiPageState extends State<UserNotifikasiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scroll = ScrollController();

  final List<Notifikasi> _items = [];
  int _page = 1;
  bool _adaLagi = true;
  bool _memuat = false;
  int _belumDibaca = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 200) {
        _muatBerikutnya();
      }
    });
    _muatBerikutnya();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _muatBerikutnya() async {
    if (_memuat || !_adaLagi) return;
    setState(() => _memuat = true);
    try {
      final (halaman, belumDibaca) = await NotifikasiService.daftar(
        page: _page,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(halaman.items);
        _adaLagi = halaman.adaLagi;
        _belumDibaca = belumDibaca;
        _page++;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _muatUlang() async {
    while (_memuat) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    setState(() {
      _items.clear();
      _page = 1;
      _adaLagi = true;
    });
    await _muatBerikutnya();
  }

  String get _role => AuthService.currentUser?.roleKey ?? 'peserta';

  /// Side menu for the signed-in role.
  Widget _drawer() => switch (_role) {
    'admin' => AdminDashboardWidgets.buildDrawer(
      context,
      currentRoute: 'notifikasi',
    ),
    'superadmin' => AdminKelolaAkunWidgets.buildDrawer(
      context,
      currentRoute: 'notifikasi',
    ),
    'pembimbing' => PembimbingDashboardWidgets.buildDrawer(
      context: context,
      activeRoute: 'notifikasi',
      onLogout: () => PembimbingUi.keluar(context),
    ),
    _ => UserDashboardWidgets.buildDrawer(
      context: context,
      activeRoute: 'notifikasi',
      onLogout: () => UserUi.keluar(context),
    ),
  };

  Widget? _halamanTujuan(String? target) => switch (_role) {
    // Admin / Super Admin: a new internship application opens Data Mahasiswa.
    'admin' ||
    'superadmin' => target == 'mahasiswa' ? const DataMahasiswaPage() : null,
    'pembimbing' => switch (target) {
      'absensi' => const PembimbingPresensiPage(),
      'logbook' => const PembimbingLogbookPage(),
      'cuti' => const PembimbingCutiIzinPage(),
      'aduan' => const PembimbingAduanPage(),
      _ => null,
    },
    _ => _tujuanPeserta(target),
  };

  Widget? _tujuanPeserta(String? target) => switch (target) {
    'absensi' => const UserPresensiPage(),
    'logbook' => const UserLogbookPage(),
    'cuti' => const UserCutiIzinPage(),
    'aduan' => const UserAduanPage(),
    'nilai' => const UserArsipNilaiPage(),
    'informasi' => const UserInfoPerusahaanPage(),
    'profil' => const UserProfilPage(),
    _ => null,
  };

  Future<void> _ketuk(int index) async {
    final n = _items[index];
    if (!n.dibaca) {
      // Mark as read locally right away; the server call follows.
      setState(() {
        _items[index] = n.sudahDibaca();
        _belumDibaca = (_belumDibaca - 1).clamp(0, 999);
      });
      NotifikasiService.belumDibaca.value = _belumDibaca;
      NotifikasiService.tandaiDibaca(n.id).catchError((_) {});
    }

    if (n.target == 'dashboard') {
      Navigator.pop(context);
      return;
    }
    final tujuan = _halamanTujuan(n.target);
    if (tujuan != null) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => tujuan));
    }
  }

  Future<void> _tandaiSemua() async {
    try {
      await NotifikasiService.tandaiSemuaDibaca();
      if (!mounted) return;
      setState(() {
        for (var i = 0; i < _items.length; i++) {
          _items[i] = _items[i].sudahDibaca();
        }
        _belumDibaca = 0;
      });
      UserUi.pesan(context, 'Semua notifikasi ditandai telah dibaca.');
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    }
  }

  /// "HARI INI", "KEMARIN" or a full date such as "JUMAT, 30 OKT 2026".
  String _labelHari(DateTime waktu) {
    final w = Fmt.wib(waktu);
    final hariIni = Fmt.nowWib();
    final tgl = DateTime(w.year, w.month, w.day);
    final selisih = DateTime(
      hariIni.year,
      hariIni.month,
      hariIni.day,
    ).difference(tgl).inDays;
    if (selisih == 0) return 'HARI INI';
    if (selisih == 1) return 'KEMARIN';
    return Fmt.tanggalPanjang(tgl).toUpperCase();
  }

  Widget _kartu(int index) {
    final n = _items[index];
    final warna = UserDashboardWidgets.warnaNotifikasi(n.type);

    return InkWell(
      onTap: () => _ketuk(index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: n.dibaca ? AppColors.userCardBg : AppColors.userCardSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: n.dibaca
                ? AppColors.userCardBorder
                : warna.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: warna.withValues(alpha: 0.18),
              child: Icon(
                UserDashboardWidgets.ikonNotifikasi(n),
                color: warna,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          n.judul,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: n.dibaca
                                ? FontWeight.w600
                                : FontWeight.bold,
                            color: AppColors.userTextWhite,
                          ),
                        ),
                      ),
                      if (!n.dibaca)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.userLimeAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    n.pesan,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.userTextMuted,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    n.waktu != null
                        ? '${Fmt.relatif(n.waktu!)} · ${Fmt.jam(n.waktu!)} WIB'
                        : '',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _isi() {
    if (_items.isEmpty) {
      if (_error != null) return [UserUi.gagal(_error!, _muatUlang)];
      if (_memuat) return [UserUi.memuat()];
      return [
        UserUi.kosong(
          'Belum ada notifikasi.',
          icon: Icons.notifications_off_outlined,
        ),
      ];
    }

    final widgets = <Widget>[];
    String? hariSebelumnya;
    for (var i = 0; i < _items.length; i++) {
      final waktu = _items[i].waktu;
      final hari = waktu != null ? _labelHari(waktu) : '';
      if (hari != hariSebelumnya) {
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 10, bottom: 8),
            child: Text(
              hari,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B7280),
                letterSpacing: 0.6,
              ),
            ),
          ),
        );
        hariSebelumnya = hari;
      }
      widgets.add(_kartu(i));
    }
    if (_memuat) widgets.add(UserUi.memuat());
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: _drawer(),
      body: Column(
        children: [
          UserUi.header(
            context: context,
            scaffoldKey: _scaffoldKey,
            judul: 'Notifikasi',
            deskripsi: _role == 'peserta'
                ? 'Informasi terbaru seputar presensi, logbook, cuti, aduan, dan penilaian Anda.'
                : 'Informasi terbaru dari sistem monitoring magang.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.userLimeAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _belumDibaca > 0
                        ? '$_belumDibaca baru'
                        : 'Semua sudah dibaca',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userLimeAccent,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _belumDibaca > 0 ? _tandaiSemua : null,
                  icon: const Icon(Icons.done_all_rounded, size: 16),
                  label: const Text(
                    'Tandai dibaca',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.userLimeAccent,
                    disabledForegroundColor: AppColors.userTextMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: _muatUlang,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: _isi(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
