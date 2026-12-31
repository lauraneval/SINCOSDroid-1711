import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../../../utils/lampiran.dart';
import '../user_common.dart';

/// Widgets for the leave and permission pages.

class UserCutiIzinWidgets {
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
              'Ketidakhadiran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Kelola pengajuan ketidakhadiran, izin sakit, keperluan akademik, maupun cuti magang Anda.',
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

  static Widget buildActionHeader({required VoidCallback? onAjukan}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Riwayat Ketidakhadiran',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Unggah surat pendukung dan ajukan permohonan ke pembimbing.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.userTextMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onAjukan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text(
              'Ajukan Izin Baru',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.userLimeAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildSummaryCards({
    int total = 0,
    int menunggu = 0,
    int disetujui = 0,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            icon: Icons.calendar_today_rounded,
            iconBg: const Color(0xFFF3E8FF),
            iconColor: const Color(0xFF9333EA),
            title: 'Total Pengajuan',
            value: '$total',
            desc: 'Semua permohonan',
          ),
        ),
        const SizedBox(width: 8),

        Expanded(
          child: _buildSummaryCard(
            icon: Icons.hourglass_empty_rounded,
            iconBg: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            title: 'Menunggu',
            value: '$menunggu',
            desc: 'Sedang ditinjau',
          ),
        ),
        const SizedBox(width: 8),

        Expanded(
          child: _buildSummaryCard(
            icon: Icons.check_circle_outline_rounded,
            iconBg: const Color(0xFFDCFCE7),
            iconColor: const Color(0xFF059669),
            title: 'Disetujui',
            value: '$disetujui',
            desc: 'Permohonan aktif',
          ),
        ),
      ],
    );
  }

  static Widget _buildSummaryCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            desc,
            style: const TextStyle(fontSize: 9, color: Color(0xFF6B7280)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static Widget buildFilterSection({
    required TextEditingController searchCtrl,
    required ValueChanged<String> onSearchChanged,
    required String selectedKategori,
    required List<String> listKategori,
    required ValueChanged<String?> onKategoriChanged,
    required String selectedStatus,
    required List<String> listStatus,
    required ValueChanged<String?> onStatusChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchCtrl,
            onChanged: onSearchChanged,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.userTextWhite,
            ),
            decoration: InputDecoration(
              hintText: 'Ketik alasan atau jenis izin...',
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
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.userCardSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.userCardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedKategori,
                      isExpanded: true,
                      dropdownColor: AppColors.userCardBg,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: AppColors.userTextMuted,
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.userTextWhite,
                      ),
                      items: listKategori
                          .map(
                            (k) => DropdownMenuItem(
                              value: k,
                              child: Text(
                                k,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: onKategoriChanged,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.userCardSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.userCardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedStatus,
                      isExpanded: true,
                      dropdownColor: AppColors.userCardBg,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: AppColors.userTextMuted,
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.userTextWhite,
                      ),
                      items: listStatus
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                s,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: onStatusChanged,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildEmptyState({required VoidCallback? onAjukan}) {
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.userCardBorder),
            ),
            child: const Icon(
              Icons.beach_access_rounded,
              size: 40,
              color: AppColors.userLimeAccent,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum Ada Pengajuan Izin / Cuti',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Anda belum pernah mengajukan cuti atau izin. Klik tombol di atas untuk mengajukan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.userTextMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onAjukan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Ajukan Izin Baru'),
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

  static Widget buildCutiItemCard({
    required BuildContext context,
    required Cuti data,
    required VoidCallback onBatalkan,
  }) {
    final statusColor = UserUi.warnaStatus(data.status);
    final periode = data.mulai != null && data.selesai != null
        ? (DateUtils.isSameDay(data.mulai, data.selesai)
              ? Fmt.tanggalPendek(data.mulai!)
              : '${Fmt.tanggalPendek(data.mulai!)} s/d ${Fmt.tanggalPendek(data.selesai!)}')
        : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.jenisLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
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
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.date_range_rounded,
                size: 13,
                color: AppColors.userLimeAccent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$periode · ${data.hari} hari',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.userTextMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            data.alasan,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF475569),
              height: 1.3,
            ),
          ),
          if ((data.catatanReview ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Catatan ${data.reviewer?.nama ?? 'pembimbing'}: ${data.catatanReview}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFD97706),
                height: 1.3,
              ),
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.userCardBorder),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kontak: ${data.kontakDarurat ?? '-'}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.userTextMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (data.lampiranUrl != null)
                TextButton.icon(
                  onPressed: () => UserUi.bukaUrl(context, data.lampiranUrl!),
                  icon: const Icon(Icons.attach_file_rounded, size: 14),
                  label: const Text(
                    'Lampiran',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.userLimeAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              if (data.bisaDibatalkan)
                TextButton(
                  onPressed: onBatalkan,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Batalkan',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFFDC2626)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Same leave types as the web form (value = leave_type).
  static const Map<String, String> jenisPengajuan = {
    'personal_leave': 'Cuti Kepentingan Pribadi / Keluarga',
    'sick_leave': 'Izin Sakit (Wajib melampirkan Surat Dokter)',
    'academic_leave': 'Izin Kegiatan Akademik (Sidang / Ujian / Kampus)',
    'official_permission': 'Izin Kegiatan Dinas / Resmi Perusahaan',
    'emergency': 'Izin Keadaan Darurat',
    'other': 'Jenis Izin Lainnya',
  };

  /// Returns the server's success message, or null when cancelled.
  static Future<String?> showFormModal({required BuildContext context}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _FormCutiSheet(),
    );
  }
}

class _FormCutiSheet extends StatefulWidget {
  const _FormCutiSheet();

  @override
  State<_FormCutiSheet> createState() => _FormCutiSheetState();
}

class _FormCutiSheetState extends State<_FormCutiSheet> {
  String _jenis = 'personal_leave';
  late DateTime _mulai;
  late DateTime _selesai;
  final _alasanCtrl = TextEditingController();
  final _kontakCtrl = TextEditingController();
  LampiranTerpilih? _lampiran;
  bool _mengirim = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final h = Fmt.nowWib();
    _mulai = DateTime(h.year, h.month, h.day);
    _selesai = _mulai;
  }

  @override
  void dispose() {
    _alasanCtrl.dispose();
    _kontakCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal(bool mulai) async {
    final h = Fmt.nowWib();
    final picked = await showDatePicker(
      context: context,
      initialDate: mulai ? _mulai : _selesai,
      firstDate: mulai
          ? DateTime(h.year, h.month, h.day).subtract(const Duration(days: 30))
          : _mulai,
      lastDate: DateTime(h.year + 1, h.month, h.day),
    );
    if (picked == null) return;
    setState(() {
      if (mulai) {
        _mulai = picked;
        if (_selesai.isBefore(_mulai)) _selesai = _mulai;
      } else {
        _selesai = picked;
      }
    });
  }

  Future<void> _kirim() async {
    if (_alasanCtrl.text.trim().length < 10) {
      setState(() => _error = 'Alasan minimal 10 karakter.');
      return;
    }
    setState(() {
      _mengirim = true;
      _error = null;
    });
    try {
      final pesan = await CutiService.ajukan(
        jenis: _jenis,
        mulai: _mulai,
        selesai: _selesai,
        alasan: _alasanCtrl.text,
        kontakDarurat: _kontakCtrl.text,
        lampiran: _lampiran,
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
  );

  Widget _kotakTanggal(String label, DateTime nilai, VoidCallback onTap) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: _mengirim ? null : onTap,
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
                        Fmt.tanggalPendek(nilai),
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
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final kontakProfil = AuthService.currentUser?.mahasiswa?.kontakDarurat;
    final hari = _selesai.difference(_mulai).inDays + 1;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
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
                  Icons.edit_calendar_rounded,
                  color: AppColors.userLimeAccent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Form Pengajuan Cuti & Izin',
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
                const Text(
                  'Jenis Pengajuan Ketidakhadiran *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.userCardSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.userCardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _jenis,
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
                      items: UserCutiIzinWidgets.jenisPengajuan.entries
                          .map(
                            (j) => DropdownMenuItem(
                              value: j.key,
                              child: Text(
                                j.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _mengirim
                          ? null
                          : (val) => val != null
                                ? setState(() => _jenis = val)
                                : null,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    _kotakTanggal(
                      'Tanggal Mulai Izin / Cuti *',
                      _mulai,
                      () => _pilihTanggal(true),
                    ),
                    const SizedBox(width: 10),
                    _kotakTanggal(
                      'Tanggal Selesai Izin / Cuti *',
                      _selesai,
                      () => _pilihTanggal(false),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Total $hari hari',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.userLimeAccent,
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Alasan Lengkap *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _alasanCtrl,
                  enabled: !_mengirim,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.userTextWhite,
                  ),
                  decoration: _dekorasi(
                    'Jelaskan keperluan atau keterangan medis sakit...',
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Kontak yang Dapat Dihubungi Selama Izin',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _kontakCtrl,
                  enabled: !_mengirim,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.userTextWhite,
                  ),
                  decoration: _dekorasi('Nama dan nomor telepon...'),
                ),
                if (kontakProfil != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Kosongkan untuk memakai kontak darurat di profil: $kontakProfil',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 14),

                const Text(
                  'Lampiran Bukti (Surat Dokter / Surat Izin Kampus)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: _mengirim
                      ? null
                      : () async {
                          final dipilih = await Lampiran.pilih(
                            ekstensi: CutiService.ekstensiLampiran,
                            maksByte: CutiService.maksLampiranByte,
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
                                : 'Belum ada file',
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
                  'Wajib untuk izin sakit. Format PDF/JPG/PNG. Maksimal 5 MB.',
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
              child: Row(
                children: [
                  TextButton(
                    onPressed: _mengirim ? null : () => Navigator.pop(context),
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: AppColors.userTextMuted),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _mengirim ? null : _kirim,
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
                      'Ajukan Permohonan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.userLimeAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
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
