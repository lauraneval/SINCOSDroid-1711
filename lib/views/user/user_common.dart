import 'package:flutter/material.dart';
import '../common/app_header_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';
import '../../models/peserta.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/peserta_service.dart';
import '../login/login_page.dart';

/// Shared components of the participant portal: messages, loading states,
/// attachments and the chatbot.
class UserUi {
  /// Page header shared by participant pages: back button, logo, avatar and menu.
  static Widget header({
    required BuildContext context,
    required GlobalKey<ScaffoldState> scaffoldKey,
    required String judul,
    String? deskripsi,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.userCardBg,
        border: Border(bottom: BorderSide(color: AppColors.userCardBorder)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(onBack: () => Navigator.maybePop(context)),
            const SizedBox(height: 12),
            Text(
              judul,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            if (deskripsi != null) ...[
              const SizedBox(height: 3),
              Text(
                deskripsi,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.userTextMuted,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Signs out from the drawer: revokes the token and returns to the login page.
  static Future<void> keluar(BuildContext context) async {
    final ya = await konfirmasi(
      context,
      judul: 'Konfirmasi Keluar',
      isi: 'Apakah Anda yakin ingin keluar dari Portal Peserta Magang?',
      ya: 'Keluar',
    );
    if (!ya) return;
    await AuthService.logout();
    NotifikasiService.belumDibaca.value = null;
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  static void pesan(BuildContext context, String teks, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(teks),
          behavior: SnackBarBehavior.floating,
          backgroundColor: error
              ? const Color(0xFFDC2626)
              : const Color(0xFF00A2B9),
        ),
      );
  }

  static Future<void> bukaUrl(BuildContext context, String url) async {
    final berhasil = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!berhasil && context.mounted) {
      pesan(context, 'Lampiran tidak dapat dibuka.', error: true);
    }
  }

  /// Requests an export link (PDF or Excel) and opens it in the browser to download.
  static Future<void> unduhExport(BuildContext context, String jenis) async {
    pesan(context, 'Menyiapkan file...');
    try {
      final url = await ExportService.tautan(jenis);
      final berhasil = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!context.mounted) return;
      if (berhasil) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
      } else {
        pesan(
          context,
          'Browser tidak dapat dibuka untuk mengunduh file.',
          error: true,
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) pesan(context, e.message, error: true);
    }
  }

  /// Export menu button (PDF or Excel) for list headers.
  static Widget tombolExport(
    BuildContext context, {
    required String pdf,
    String? excel,
  }) => PopupMenuButton<String>(
    tooltip: 'Export',
    color: AppColors.userCardBg,
    onSelected: (jenis) => unduhExport(context, jenis),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: pdf,
        child: const Row(
          children: [
            Icon(
              Icons.picture_as_pdf_rounded,
              size: 18,
              color: Color(0xFFDC2626),
            ),
            SizedBox(width: 10),
            Text(
              'Export PDF',
              style: TextStyle(color: AppColors.userTextWhite, fontSize: 13),
            ),
          ],
        ),
      ),
      if (excel != null)
        PopupMenuItem(
          value: excel,
          child: const Row(
            children: [
              Icon(
                Icons.table_chart_rounded,
                size: 18,
                color: Color(0xFF16A34A),
              ),
              SizedBox(width: 10),
              Text(
                'Export Excel',
                style: TextStyle(color: AppColors.userTextWhite, fontSize: 13),
              ),
            ],
          ),
        ),
    ],
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.download_rounded,
            size: 16,
            color: AppColors.userLimeAccent,
          ),
          SizedBox(width: 6),
          Text(
            'Export',
            style: TextStyle(
              color: AppColors.userTextWhite,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );

  /// The internship has ended: submission features are locked and only the
  /// archive can be viewed, as on the web.
  static bool get alumni => PesertaService.alumni;

  /// Short notice at the top of pages whose features are locked for alumni.
  static Widget bannerAlumni(String fitur) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.3)),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          size: 18,
          color: Color(0xFF7C3AED),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Masa magang Anda telah selesai (Alumni). $fitur ditutup — riwayat tetap dapat dilihat.',
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF5B21B6),
              height: 1.35,
            ),
          ),
        ),
      ],
    ),
  );

  static Widget memuat() => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: CircularProgressIndicator(color: AppColors.userLimeAccent),
    ),
  );

  /// Load error message with a retry button.
  static Widget gagal(String pesan, VoidCallback onCobaLagi) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: AppColors.userTextMuted,
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.userTextMuted,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onCobaLagi,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Coba lagi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.userLimeAccent,
              side: const BorderSide(color: AppColors.userCardBorder),
            ),
          ),
        ],
      ),
    ),
  );

  static Widget kosong(String teks, {IconData icon = Icons.inbox_outlined}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: [
            Icon(icon, color: AppColors.userTextMuted, size: 30),
            const SizedBox(height: 8),
            Text(
              teks,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.userTextMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );

  /// Status badge colours (logbook, leave, complaints, corrections), matching the web badges.
  static Color warnaStatus(String status) => switch (status) {
    'approved' ||
    'resolved' ||
    'verified' ||
    'present' => const Color(0xFF16A34A),
    'submitted' || 'under_review' || 'in_progress' => const Color(0xFF2563EB),
    'revision_required' ||
    'waiting_for_participant' ||
    'late' => const Color(0xFFD97706),
    'rejected' ||
    'cancelled' ||
    'closed' ||
    'absent' => const Color(0xFFEF4444),
    _ => AppColors.userTextMuted,
  };

  static Widget badgeStatus(String status, String label) {
    final warna = warnaStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warna.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: warna,
        ),
      ),
    );
  }

  static Future<bool> konfirmasi(
    BuildContext context, {
    required String judul,
    required String isi,
    String ya = 'Ya',
  }) async {
    final hasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.userCardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.userCardBorder),
        ),
        title: Text(
          judul,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.userTextWhite,
          ),
        ),
        content: Text(
          isi,
          style: const TextStyle(
            fontSize: 13,
            height: 1.4,
            color: AppColors.userTextMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.userTextMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.userLimeAccent,
              foregroundColor: Colors.white,
            ),
            child: Text(ya),
          ),
        ],
      ),
    );
    return hasil ?? false;
  }

  /// "Tanya Kami" bottom sheet: FAQ from the database (same as the web chatbot).
  /// Answers are loaded when a question is opened.
  static void tampilkanChatbot(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ChatbotSheet(),
    );
  }
}

class _ChatbotSheet extends StatefulWidget {
  const _ChatbotSheet();

  @override
  State<_ChatbotSheet> createState() => _ChatbotSheetState();
}

class _ChatbotSheetState extends State<_ChatbotSheet> {
  List<FaqItem>? _faq;
  String? _error;
  String _cari = '';
  final Set<int> _memuatJawaban = {};

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _error = null);
    try {
      final faq = await ChatbotService.pertanyaan();
      if (mounted) setState(() => _faq = faq);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _bukaJawaban(FaqItem item) async {
    if (item.jawaban != null || _memuatJawaban.contains(item.id)) return;
    setState(() => _memuatJawaban.add(item.id));
    try {
      final jawaban = await ChatbotService.jawaban(item.id);
      if (mounted) setState(() => item.jawaban = jawaban);
    } on ApiException catch (e) {
      if (mounted) setState(() => item.jawaban = e.message);
    } finally {
      if (mounted) setState(() => _memuatJawaban.remove(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final semua = _faq ?? [];
    final q = _cari.toLowerCase();
    final daftar = q.isEmpty
        ? semua
        : semua
              .where(
                (f) =>
                    f.pertanyaan.toLowerCase().contains(q) ||
                    (f.jawaban ?? '').toLowerCase().contains(q),
              )
              .toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: AppColors.userCardBorder)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.userCardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  color: Color(0xFF0284C7),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tanya Kami - Pusat Bantuan & FAQ',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    Text(
                      'Pertanyaan umum seputar kegiatan magang di PLTU Adipala',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.userTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.userTextMuted,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (val) => setState(() => _cari = val.trim()),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.userTextWhite,
            ),
            decoration: InputDecoration(
              hintText: 'Cari pertanyaan atau kata kunci...',
              hintStyle: const TextStyle(
                color: AppColors.userTextMuted,
                fontSize: 11.5,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 16,
                color: AppColors.userTextMuted,
              ),
              filled: true,
              fillColor: AppColors.userCardSubtle,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.userCardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.userCardBorder),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: _error != null
                ? UserUi.gagal(_error!, _muat)
                : _faq == null
                ? UserUi.memuat()
                : daftar.isEmpty
                ? UserUi.kosong('Pertanyaan tidak ditemukan.')
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: daftar.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (ctx, idx) => _buildItem(ctx, daftar[idx]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext ctx, FaqItem item) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.userCardSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Theme(
        data: Theme.of(ctx).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          onExpansionChanged: (terbuka) {
            if (terbuka) _bukaJawaban(item);
          },
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.userLimeAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              item.kategori,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
                color: AppColors.userLimeAccent,
              ),
            ),
          ),
          title: Text(
            item.pertanyaan,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          iconColor: AppColors.userLimeAccent,
          collapsedIconColor: AppColors.userTextMuted,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: item.jawaban == null
                  ? const LinearProgressIndicator(
                      color: AppColors.userLimeAccent,
                      backgroundColor: AppColors.userCardBorder,
                    )
                  : Text(
                      item.jawaban!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF475569),
                        height: 1.4,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
