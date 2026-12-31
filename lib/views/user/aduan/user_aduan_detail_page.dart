import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../user_common.dart';
import 'user_aduan_widgets.dart';

/// Complaint details: the complaint, staff responses and a reply field,
/// matching "Riwayat Tanggapan & Penanganan" on the web.

class UserAduanDetailPage extends StatefulWidget {
  final int id;

  const UserAduanDetailPage({super.key, required this.id});

  @override
  State<UserAduanDetailPage> createState() => _UserAduanDetailPageState();
}

class _UserAduanDetailPageState extends State<UserAduanDetailPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _balasanCtrl = TextEditingController();
  final _scroll = ScrollController();

  Aduan? _aduan;
  String? _error;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _balasanCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final aduan = await AduanService.detail(widget.id);
      if (mounted) {
        setState(() {
          _aduan = aduan;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _kirimBalasan() async {
    final pesan = _balasanCtrl.text.trim();
    if (pesan.length < 3) {
      UserUi.pesan(context, 'Balasan minimal 3 karakter.', error: true);
      return;
    }
    setState(() => _mengirim = true);
    try {
      final aduan = await AduanService.balas(widget.id, pesan);
      if (!mounted) return;
      _balasanCtrl.clear();
      setState(() => _aduan = aduan);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(
            _scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  static String _waktu(DateTime w) =>
      '${Fmt.tanggalPendek(Fmt.wib(w))}, ${Fmt.jam(w)} WIB';

  Widget _kartu(List<Widget> children) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.userCardBg,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.userCardBorder),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _info(IconData icon, String teks) => Padding(
    padding: const EdgeInsets.only(top: 5),
    child: Row(
      children: [
        Icon(icon, size: 14, color: AppColors.userTextMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.userTextMuted,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _gelembung(BalasanAduan b) {
    final saya = b.milikSaya;
    return Align(
      alignment: saya ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: saya
              ? AppColors.userLimeAccent.withValues(alpha: 0.12)
              : AppColors.userCardBg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(saya ? 12 : 2),
            bottomRight: Radius.circular(saya ? 2 : 12),
          ),
          border: Border.all(
            color: saya
                ? AppColors.userLimeAccent.withValues(alpha: 0.35)
                : AppColors.userCardBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              saya
                  ? 'Saya'
                  : '${b.penulis}${b.rolePenulis != null ? ' · ${b.rolePenulis}' : ''}',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: saya
                    ? AppColors.userLimeAccent
                    : const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              b.pesan,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.userTextWhite,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              b.waktu != null ? _waktu(b.waktu!) : '',
              style: const TextStyle(fontSize: 9.5, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _isi(Aduan a) {
    final warnaStatus = UserUi.warnaStatus(a.status);

    return ListView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _kartu([
          Row(
            children: [
              Expanded(
                child: Text(
                  a.nomor,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.userTextMuted,
                  ),
                ),
              ),
              UserUi.badgeStatus(a.status, a.statusLabel),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            a.judul,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          _info(Icons.category_outlined, a.kategoriLabel),
          _info(Icons.flag_outlined, 'Prioritas ${a.prioritasLabel}'),
          _info(
            Icons.visibility_outlined,
            'Dapat dilihat: ${a.kerahasiaanLabel}',
          ),
          if (a.diajukan != null)
            _info(Icons.schedule_rounded, 'Dikirim ${_waktu(a.diajukan!)}'),
          const SizedBox(height: 10),
          const Text(
            'Deskripsi masalah',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            a.deskripsi,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF475569),
              height: 1.4,
            ),
          ),
          if (a.lampiranUrl != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => UserUi.bukaUrl(context, a.lampiranUrl!),
              icon: const Icon(Icons.attach_file_rounded, size: 15),
              label: const Text(
                'Lihat bukti pendukung',
                style: TextStyle(fontSize: 11.5),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.userLimeAccent,
                side: const BorderSide(color: AppColors.userCardBorder),
              ),
            ),
          ],
        ]),
        Row(
          children: [
            Icon(Icons.forum_outlined, size: 16, color: warnaStatus),
            const SizedBox(width: 6),
            Text(
              'Riwayat Tanggapan & Penanganan (${a.balasan.length})',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (a.balasan.isEmpty)
          UserUi.kosong(
            'Belum ada tanggapan. Petugas akan membalas di sini.',
            icon: Icons.mark_chat_unread_outlined,
          )
        else
          ...a.balasan.map(_gelembung),
      ],
    );
  }

  /// Reply field, placed in the body so it rises with the keyboard. Like the web,
  /// it is hidden once the complaint is resolved or closed.
  Widget _kolomBalasan(Aduan a) {
    if (!a.bisaDibalas || UserUi.alumni) {
      return SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          color: AppColors.userCardSubtle,
          child: Text(
            UserUi.alumni
                ? 'Masa magang Anda telah selesai. Tiket aduan telah diarsipkan dan tidak dapat dibalas.'
                : 'Aduan ini sudah ${a.statusLabel.toLowerCase()} dan tidak dapat dibalas lagi.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.userTextMuted,
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: const BoxDecoration(
          color: AppColors.userCardBg,
          border: Border(top: BorderSide(color: AppColors.userCardBorder)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _balasanCtrl,
                enabled: !_mengirim,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.userTextWhite,
                ),
                decoration: InputDecoration(
                  hintText: 'Tulis tanggapan untuk petugas...',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.userTextMuted,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.userCardSubtle,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton.filled(
              onPressed: _mengirim ? null : _kirimBalasan,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.userLimeAccent,
              ),
              icon: _mengirim
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aduan = _aduan;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'aduan',
        onLogout: () => UserUi.keluar(context),
      ),
      body: Column(
        children: [
          UserAduanWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: AuthService.currentUser?.nama ?? '',
          ),
          Expanded(
            child: aduan != null
                ? RefreshIndicator(
                    color: AppColors.userLimeAccent,
                    backgroundColor: AppColors.userCardBg,
                    onRefresh: _muat,
                    child: _isi(aduan),
                  )
                : (_error != null
                      ? UserUi.gagal(_error!, _muat)
                      : UserUi.memuat()),
          ),
          if (aduan != null) _kolomBalasan(aduan),
        ],
      ),
    );
  }
}
