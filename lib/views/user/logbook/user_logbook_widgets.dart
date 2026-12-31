import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../../../utils/lampiran.dart';
import '../user_common.dart';

/// Widgets for the daily logbook pages.

class UserLogbookWidgets {
  static Widget buildHeader({
    required BuildContext context,
    required GlobalKey<ScaffoldState> scaffoldKey,
    required VoidCallback onBack,
    String nama = 'Rian Pratama',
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
            AppHeaderBar(onBack: onBack),
            const SizedBox(height: 12),
            const Text(
              'Logbook Kegiatan Harian',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Dokumentasikan kegiatan, hasil pencapaian, kendala, dan rencana magang Anda setiap hari kerja.',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.userTextMuted,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildActionHeader({required VoidCallback? onBuatLogbook}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Logbook Harian',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Input aktivitas kerja harian sebelum pukul 17:00 WIB.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.userTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: onBuatLogbook,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text(
                  'Buat Logbook Baru',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userLimeAccent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildFilterTabs({
    required String activeTab,
    required List<String> tabs,
    required ValueChanged<String> onTabChanged,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          final bool isActive = (tab == activeTab);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onTabChanged(tab),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.userLimeAccent
                      : AppColors.userCardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? AppColors.userLimeAccent
                        : AppColors.userCardBorder,
                  ),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                    color: isActive ? Colors.white : AppColors.userTextMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  static Widget buildLogbookDetailCard({
    required BuildContext context,
    required Logbook data,
    VoidCallback? onEdit,
  }) {
    final statusColor = UserUi.warnaStatus(data.status);
    final kendala = [
      if ((data.kendala ?? '').isNotEmpty) data.kendala!,
      if ((data.solusi ?? '').isNotEmpty) 'Solusi: ${data.solusi!}',
    ].join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: statusColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: AppColors.userLimeAccent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${data.tanggal != null ? Fmt.tanggalPanjang(data.tanggal!) : '-'} • ${data.jamKerja} WIB',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.userTextMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: statusColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            data.statusLabel,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Text(
                      data.judul,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildSectionBlock(
                      icon: Icons.list_alt_rounded,
                      label: 'AKTIVITAS:',
                      content: data.aktivitas,
                    ),
                    const SizedBox(height: 8),

                    _buildSectionBlock(
                      icon: Icons.track_changes_rounded,
                      label: 'HASIL / OUTPUT:',
                      content: (data.hasil ?? '').isEmpty ? '-' : data.hasil!,
                    ),
                    const SizedBox(height: 8),

                    _buildSectionBlock(
                      icon: Icons.warning_amber_rounded,
                      iconColor: const Color(0xFFD97706),
                      label: 'KENDALA & SOLUSI:',
                      content: kendala.isEmpty
                          ? 'Tidak ada kendala berarti selama kegiatan.'
                          : kendala,
                    ),
                    if ((data.rencana ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildSectionBlock(
                        icon: Icons.next_plan_outlined,
                        label: 'RENCANA SELANJUTNYA:',
                        content: data.rencana!,
                      ),
                    ],
                    const SizedBox(height: 14),

                    InkWell(
                      onTap: data.lampiranUrl != null
                          ? () => UserUi.bukaUrl(context, data.lampiranUrl!)
                          : null,
                      child: Row(
                        children: [
                          Icon(
                            Icons.attachment_outlined,
                            size: 14,
                            color: data.lampiranUrl != null
                                ? AppColors.userLimeAccent
                                : AppColors.userTextMuted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              data.lampiranUrl != null
                                  ? (data.lampiranNama ?? 'Lihat lampiran')
                                  : 'Tidak ada lampiran file',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: data.lampiranUrl != null
                                    ? AppColors.userLimeAccent
                                    : AppColors.userTextMuted,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if ((data.catatanReview ?? '').isNotEmpty ||
                        data.komentar.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(
                              0xFFF59E0B,
                            ).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 14,
                              color: Color(0xFFD97706),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                          'Catatan ${data.reviewer?.nama ?? 'Pembimbing'}: ',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFD97706),
                                      ),
                                    ),
                                    TextSpan(
                                      text: [
                                        if ((data.catatanReview ?? '')
                                            .isNotEmpty)
                                          data.catatanReview!,
                                        for (final k in data.komentar)
                                          '${k.penulis}: ${k.komentar}',
                                      ].join('\n'),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF92400E),
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Edit or continue an entry. As on the web, only drafts and entries needing
                    // revision can be edited.
                    if (data.bisaDiubah && onEdit != null) ...[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined, size: 14),
                          label: Text(
                            data.status == 'draft'
                                ? 'Lanjutkan Draft'
                                : 'Perbaiki Logbook',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.userLimeAccent,
                            side: const BorderSide(
                              color: AppColors.userLimeAccent,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildSectionBlock({
    required IconData icon,
    Color iconColor = AppColors.userTextMuted,
    required String label,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: iconColor,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          content,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF475569),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  static Widget buildEmptyState({required VoidCallback? onBuatLogbook}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.userCardBorder),
            ),
            child: const Icon(
              Icons.indeterminate_check_box_outlined,
              size: 40,
              color: AppColors.userLimeAccent,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum Ada Logbook Pada Kategori Ini',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Klik tombol "Buat Logbook Baru" untuk mencatat kegiatan harian Anda.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onBuatLogbook,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Buat Logbook Baru'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.userLimeAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the logbook form. Returns the server's success message, or null when cancelled.
  static Future<String?> showIsiLogbookModal({
    required BuildContext context,
    DateTime? tanggalAwal,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _IsiLogbookSheet(tanggalAwal: tanggalAwal),
    );
  }
}

/// Daily logbook form. Working hours are taken from attendance, as on the web.
class _IsiLogbookSheet extends StatefulWidget {
  final DateTime? tanggalAwal;

  const _IsiLogbookSheet({this.tanggalAwal});

  @override
  State<_IsiLogbookSheet> createState() => _IsiLogbookSheetState();
}

class _IsiLogbookSheetState extends State<_IsiLogbookSheet> {
  late DateTime _tanggal;
  List<Absensi> _riwayatAbsensi = [];
  LogbookPreset? _preset;
  bool _memuatPreset = true;
  bool _mengirim = false;
  String? _error;
  LampiranTerpilih? _lampiran;
  String? _jamMulai;
  String? _jamSelesai;

  final _judulCtrl = TextEditingController();
  final _aktivitasCtrl = TextEditingController();
  final _outputCtrl = TextEditingController();
  final _kendalaCtrl = TextEditingController();
  final _solusiCtrl = TextEditingController();
  final _rencanaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final hariIni = Fmt.nowWib();
    _tanggal =
        widget.tanggalAwal ??
        DateTime(hariIni.year, hariIni.month, hariIni.day);
    _muatPreset();
    PresensiService.riwayat()
        .then((h) {
          if (mounted) {
            setState(
              () => _riwayatAbsensi = h.items
                  .where((a) => a.checkInAt != null)
                  .toList(),
            );
          }
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    for (final c in [
      _judulCtrl,
      _aktivitasCtrl,
      _outputCtrl,
      _kendalaCtrl,
      _solusiCtrl,
      _rencanaCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _terkunci =>
      _preset?.existing != null && !_preset!.existing!.bisaDiubah;

  Future<void> _muatPreset() async {
    setState(() {
      _memuatPreset = true;
      _error = null;
    });
    try {
      final preset = await LogbookService.preset(_tanggal);
      if (!mounted) return;
      final ada = preset.existing;
      setState(() {
        _preset = preset;
        _jamMulai = preset.jamMulai;
        _jamSelesai = preset.jamSelesai;
        _judulCtrl.text = ada?.judul ?? '';
        _aktivitasCtrl.text = ada?.aktivitas ?? '';
        _outputCtrl.text = ada?.hasil ?? '';
        _kendalaCtrl.text = ada?.kendala ?? '';
        _solusiCtrl.text = ada?.solusi ?? '';
        _rencanaCtrl.text = ada?.rencana ?? '';
        _lampiran = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _memuatPreset = false);
    }
  }

  void _gantiTanggal(DateTime tanggal) {
    _tanggal = DateTime(tanggal.year, tanggal.month, tanggal.day);
    _muatPreset();
  }

  Future<void> _pilihJam(bool mulai) async {
    final awal =
        (mulai ? _jamMulai : _jamSelesai) ?? (mulai ? '08:00' : '16:00');
    final p = awal.split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(p[0]) ?? 8,
        minute: int.tryParse(p.length > 1 ? p[1] : '0') ?? 0,
      ),
    );
    if (t == null) return;
    final teks =
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    setState(() => mulai ? _jamMulai = teks : _jamSelesai = teks);
  }

  Future<void> _kirim(bool kirim) async {
    if (_judulCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Judul kegiatan wajib diisi.');
      return;
    }
    if (_aktivitasCtrl.text.trim().length < 15) {
      setState(() => _error = 'Rincian aktivitas minimal 15 karakter.');
      return;
    }
    if (kirim) {
      final ya = await UserUi.konfirmasi(
        context,
        judul: 'Kirim ke pembimbing?',
        isi:
            'Logbook yang sudah dikirim tidak dapat diubah lagi kecuali pembimbing meminta revisi.',
        ya: 'Kirim',
      );
      if (!ya) return;
    }

    setState(() {
      _mengirim = true;
      _error = null;
    });
    try {
      final dariAbsensi = _preset?.dariAbsensi ?? false;
      final pesan = await LogbookService.simpan(
        tanggal: _tanggal,
        judul: _judulCtrl.text,
        aktivitas: _aktivitasCtrl.text,
        hasil: _outputCtrl.text,
        kendala: _kendalaCtrl.text,
        solusi: _solusiCtrl.text,
        rencana: _rencanaCtrl.text,
        // Hours from attendance are locked by the server; manual hours are sent only
        // when there is no attendance record.
        jamMulai: dariAbsensi ? null : _jamMulai,
        jamSelesai: dariAbsensi && _preset?.absensi?.checkOutAt != null
            ? null
            : _jamSelesai,
        lampiran: _lampiran,
        kirim: kirim,
      );
      if (mounted) Navigator.pop(context, pesan);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  InputDecoration _dekorasi(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
    filled: true,
    fillColor: AppColors.userCardSubtle,
    contentPadding: const EdgeInsets.all(10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.userCardBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.userCardBorder),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.userCardBorder),
    ),
  );

  Widget _label(String teks, {double size = 12}) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      teks,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.bold,
        color: AppColors.userTextWhite,
      ),
    ),
  );

  Widget _field(TextEditingController c, String hint, {int maxLines = 1}) =>
      TextField(
        controller: c,
        enabled: !_terkunci && !_mengirim,
        maxLines: maxLines,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
        decoration: _dekorasi(hint),
      );

  Widget _banner(
    String teks, {
    Color warna = const Color(0xFFD97706),
    IconData icon = Icons.warning_amber_rounded,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: warna.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: warna.withValues(alpha: 0.3)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: warna),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            teks,
            style: TextStyle(fontSize: 11, color: warna, height: 1.3),
          ),
        ),
      ],
    ),
  );

  Widget _kotakJam(
    String label,
    String? nilai,
    bool otomatis,
    VoidCallback onTap,
  ) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.userTextWhite,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (otomatis)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '🔒 Auto',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: otomatis || _terkunci ? null : onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.userCardBorder),
            ),
            child: Text(
              '${nilai ?? '--:--'} WIB',
              style: TextStyle(
                fontSize: 12,
                color: otomatis
                    ? AppColors.userTextMuted
                    : AppColors.userTextWhite,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  List<Widget> _bannerStatus() {
    final preset = _preset;
    if (preset == null) return [];
    final ada = preset.existing;
    final absen = preset.absensi;

    return [
      if (ada != null && !ada.bisaDiubah)
        _banner(
          'Logbook tanggal ini sudah berstatus "${ada.statusLabel}" dan tidak dapat diubah lagi.',
          warna: const Color(0xFF2563EB),
          icon: Icons.lock_outline_rounded,
        ),
      if (ada != null && ada.status == 'revision_required')
        _banner(
          'Pembimbing meminta revisi${(ada.catatanReview ?? '').isNotEmpty ? ': ${ada.catatanReview}' : '.'}',
        ),
      if (ada != null && ada.status == 'draft')
        _banner(
          'Melanjutkan draft yang tersimpan untuk tanggal ini.',
          warna: AppColors.userLimeAccent,
          icon: Icons.bookmark_outline_rounded,
        ),
      if (preset.dariAbsensi)
        _banner(
          absen?.checkOutAt != null
              ? 'Jam kerja diambil otomatis dari presensi Anda (${preset.jamMulai} - ${preset.jamSelesai} WIB).'
              : 'Jam masuk dari presensi (${preset.jamMulai} WIB). Anda belum check-out, jam selesai memakai jam kerja standar.',
          warna: AppColors.userLimeAccent,
          icon: Icons.verified_outlined,
        )
      else
        _banner(
          'Tidak ada riwayat presensi tercatat pada tanggal ini. Jam kerja standar (${preset.jamMulai} - ${preset.jamSelesai} WIB) digunakan, dan dapat Anda sesuaikan.',
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hariIni = Fmt.nowWib();
    final tanggalAbsensi = _riwayatAbsensi
        .map((a) => a.tanggal)
        .whereType<DateTime>()
        .toList();
    final pilihanAbsensi =
        tanggalAbsensi.any((t) => DateUtils.isSameDay(t, _tanggal))
        ? _tanggal
        : null;
    final dariAbsensi = _preset?.dariAbsensi ?? false;
    final selesaiOtomatis = dariAbsensi && _preset?.absensi?.checkOutAt != null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.94,
      ),
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.userCardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.userLimeAccent,
                  size: 22,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Isi Logbook Harian',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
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
          ),
          const Divider(height: 1, color: AppColors.userCardBorder),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (tanggalAbsensi.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: AppColors.userLimeAccent,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Pilih dari Riwayat Absensi Anda:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.userTextWhite,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColors.userCardBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.userCardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<DateTime>(
                              value: pilihanAbsensi,
                              hint: const Text(
                                '-- Pilih tanggal presensi --',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.userTextMuted,
                                ),
                              ),
                              isExpanded: true,
                              dropdownColor: AppColors.userCardBg,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.userTextMuted,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.userTextWhite,
                              ),
                              items: _riwayatAbsensi
                                  .where((a) => a.tanggal != null)
                                  .map(
                                    (a) => DropdownMenuItem(
                                      value: a.tanggal,
                                      child: Text(
                                        '${Fmt.tanggalPendek(a.tanggal!)} (${Fmt.jam(a.checkInAt!)} - ${a.checkOutAt != null ? Fmt.jam(a.checkOutAt!) : '...'} WIB)',
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _mengirim
                                  ? null
                                  : (val) =>
                                        val != null ? _gantiTanggal(val) : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Pilih tanggal untuk otomatis mengisi jam masuk dan jam pulang dari data presensi.',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.userTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                _label('Tanggal Kegiatan *', size: 11.5),
                InkWell(
                  onTap: _mengirim
                      ? null
                      : () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _tanggal,
                            firstDate: DateTime(hariIni.year - 1),
                            lastDate: DateTime(
                              hariIni.year,
                              hariIni.month,
                              hariIni.day,
                            ),
                          );
                          if (picked != null) _gantiTanggal(picked);
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            Fmt.tanggalPanjang(_tanggal),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.userTextWhite,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: AppColors.userLimeAccent,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (_memuatPreset)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(
                      color: AppColors.userLimeAccent,
                      backgroundColor: AppColors.userCardBorder,
                    ),
                  )
                else
                  ..._bannerStatus(),

                Row(
                  children: [
                    _kotakJam(
                      'Waktu Mulai *',
                      _jamMulai,
                      dariAbsensi,
                      () => _pilihJam(true),
                    ),
                    const SizedBox(width: 10),
                    _kotakJam(
                      'Waktu Selesai *',
                      _jamSelesai,
                      selesaiOtomatis,
                      () => _pilihJam(false),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _label('Judul Kegiatan *'),
                _field(_judulCtrl, 'Contoh: Pemeliharaan Server'),
                const SizedBox(height: 12),

                _label('Rincian Aktivitas Kegiatan *'),
                _field(
                  _aktivitasCtrl,
                  'Jelaskan secara detail pekerjaan yang Anda lakukan hari ini...',
                  maxLines: 3,
                ),
                const SizedBox(height: 12),

                _label('Hasil Pekerjaan / Output'),
                _field(
                  _outputCtrl,
                  'Apa hasil nyata atau progress yang dicapai hari ini?',
                  maxLines: 2,
                ),
                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Kendala / Masalah yang Ditemui', size: 11),
                          _field(
                            _kendalaCtrl,
                            'Kendala teknis atau operasional jika ada...',
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Solusi yang Diterapkan', size: 11),
                          _field(
                            _solusiCtrl,
                            'Langkah pemecahan masalah yang dilakukan...',
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _label('Rencana Kegiatan Selanjutnya'),
                _field(
                  _rencanaCtrl,
                  'Rencana aktivitas hari kerja berikutnya...',
                ),
                const SizedBox(height: 12),

                _label('Lampiran Pendukung (Foto/PDF/DOCX)'),
                InkWell(
                  onTap: _terkunci || _mengirim
                      ? null
                      : () async {
                          final dipilih = await Lampiran.pilih(
                            ekstensi: LogbookService.ekstensiLampiran,
                            maksByte: LogbookService.maksLampiranByte,
                            onError: (pesan) => setState(() => _error = pesan),
                          );
                          if (dipilih != null) {
                            setState(() => _lampiran = dipilih);
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Pilih File',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.userTextWhite,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _lampiran != null
                                ? '${_lampiran!.nama} (${_lampiran!.ukuranTeks})'
                                : (_preset?.existing?.lampiranNama != null
                                      ? 'Tersimpan: ${_preset!.existing!.lampiranNama}'
                                      : 'Belum ada file'),
                            style: TextStyle(
                              fontSize: 11,
                              color: _lampiran != null
                                  ? AppColors.userTextWhite
                                  : AppColors.userTextMuted,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_lampiran != null)
                          InkWell(
                            onTap: () => setState(() => _lampiran = null),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.userTextMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Maksimal 10 MB. Format: JPG, PNG, PDF, DOCX.',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.userTextMuted,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ],
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.userCardBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: _mengirim ? null : () => Navigator.pop(context),
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: AppColors.userTextMuted),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _terkunci || _mengirim || _memuatPreset
                        ? null
                        : () => _kirim(false),
                    icon: const Icon(Icons.bookmark_outline_rounded, size: 14),
                    label: const Text(
                      'Simpan Draft',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFD97706),
                      disabledForegroundColor: AppColors.userTextMuted,
                      side: BorderSide(
                        color: _terkunci
                            ? AppColors.userCardBorder
                            : const Color(0xFFD97706),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _terkunci || _mengirim || _memuatPreset
                        ? null
                        : () => _kirim(true),
                    icon: _mengirim
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 14),
                    label: const Text(
                      'Kirim ke Pembimbing',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.userLimeAccent,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.userCardSubtle,
                      disabledForegroundColor: AppColors.userTextMuted,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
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
