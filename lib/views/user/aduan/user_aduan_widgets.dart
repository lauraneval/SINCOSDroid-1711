import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../../../utils/lampiran.dart';
import '../user_common.dart';

/// Widgets for the participant complaints pages.

class UserAduanWidgets {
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
              'Aduan Masalah & Kendala',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Saluran resmi bagi peserta untuk melaporkan kendala teknis, lingkungan kerja, K3, atau administrasi secara rahasia dan aman.',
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

  static Widget buildActionHeader({required VoidCallback? onBuatAduan}) {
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
                  'Aduan Masalah & Kendala',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Sampaikan keluhan fasilitas, sistem, atau K3 secara aman.',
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
            onPressed: onBuatAduan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text(
              'Buat Aduan Baru',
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

  static Widget buildEmptyState({required VoidCallback? onBuatAduan}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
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
              Icons.chat_bubble_outline_rounded,
              size: 40,
              color: AppColors.userLimeAccent,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Aduan yang Diajukan',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Jika Anda menghadapi kendala teknis atau masalah selama magang, jangan ragu untuk menyampaikan aduan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.userTextMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onBuatAduan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Buat Aduan Sekarang'),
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

  static Color warnaPrioritas(String prioritas) => switch (prioritas) {
    'high' || 'urgent' => const Color(0xFFEF4444),
    'low' => const Color(0xFF2563EB),
    _ => const Color(0xFFD97706),
  };

  static Widget buildAduanItemCard({
    required Aduan data,
    required VoidCallback onDetail,
  }) {
    final prioritasColor = warnaPrioritas(data.prioritas);
    final statusColor = UserUi.warnaStatus(data.status);
    final balasanPetugas = data.balasan.where((b) => !b.milikSaya).length;

    return InkWell(
      onTap: onDetail,
      borderRadius: BorderRadius.circular(12),
      child: Container(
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
                    data.judul,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: prioritasColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    data.prioritasLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: prioritasColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${data.nomor} • ${data.kategoriLabel} • ${data.diajukan != null ? Fmt.tanggalPendek(Fmt.wib(data.diajukan!)) : '-'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.userTextMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    data.statusLabel,
                    style: TextStyle(
                      fontSize: 10,
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              data.deskripsi,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF475569),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.forum_outlined,
                  size: 13,
                  color: AppColors.userTextMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  balasanPetugas == 0
                      ? 'Belum ada tanggapan petugas'
                      : '$balasanPetugas tanggapan petugas',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.userTextMuted,
                  ),
                ),
                const Spacer(),
                const Text(
                  'Lihat detail',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.userLimeAccent,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.userLimeAccent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Same options as the web complaint form; values are the database values.
  static const Map<String, String> kategoriAduan = {
    'technical': 'Kendala Perangkat / Sistem',
    'work_environment': 'Masalah Lingkungan Kerja',
    'schedule': 'Masalah Jadwal Kerja',
    'supervision': 'Masalah Proses Pembimbingan',
    'administration': 'Masalah Dokumen / Administrasi',
    'safety': 'Keselamatan Kerja (K3)',
    'harassment': 'Perilaku Tidak Pantas / Pelecehan',
    'other': 'Masalah Lainnya',
  };

  static const Map<String, String> prioritasAduan = {
    'low': 'Rendah (Tidak mengganggu kegiatan)',
    'medium': 'Sedang (Perlu penanganan, kegiatan jalan)',
    'high': 'Tinggi (Menghambat kegiatan magang)',
    'urgent': 'Mendesak (Darurat, Butuh respon cepat)',
  };

  static const Map<String, String> kerahasiaanAduan = {
    'visible_to_company': 'Hanya Pihak Perusahaan (PLTU)',
    'visible_to_campus': 'Hanya Pihak Kampus / Dosen',
    'visible_to_both': 'Perusahaan & Kampus',
    'restricted': 'Akses Terbatas (Hanya Petugas Khusus)',
  };

  /// Returns (new complaint, message) when sent, or null when cancelled.
  static Future<(Aduan, String)?> showBuatAduanModal({
    required BuildContext context,
  }) {
    return showModalBottomSheet<(Aduan, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _BuatAduanSheet(),
    );
  }
}

class _BuatAduanSheet extends StatefulWidget {
  const _BuatAduanSheet();

  @override
  State<_BuatAduanSheet> createState() => _BuatAduanSheetState();
}

class _BuatAduanSheetState extends State<_BuatAduanSheet> {
  // Same defaults as the web form: technical / medium / visible_to_both.
  String _kategori = 'technical';
  String _prioritas = 'medium';
  String _kerahasiaan = 'visible_to_both';
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  LampiranTerpilih? _lampiran;
  bool _mengirim = false;
  String? _error;

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_judulCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Judul aduan wajib diisi.');
      return;
    }
    if (_deskripsiCtrl.text.trim().length < 20) {
      setState(() => _error = 'Deskripsi masalah minimal 20 karakter.');
      return;
    }
    setState(() {
      _mengirim = true;
      _error = null;
    });
    try {
      final hasil = await AduanService.kirim(
        kategori: _kategori,
        judul: _judulCtrl.text,
        deskripsi: _deskripsiCtrl.text,
        prioritas: _prioritas,
        kerahasiaan: _kerahasiaan,
        lampiran: _lampiran,
      );
      if (mounted) Navigator.pop(context, hasil);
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

  Widget _dropdown(
    String label,
    String nilai,
    Map<String, String> opsi,
    ValueChanged<String> onChanged,
  ) => Column(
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
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.userCardSubtle,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.userCardBorder),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: nilai,
            isExpanded: true,
            dropdownColor: AppColors.userCardBg,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: AppColors.userTextMuted,
            ),
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.userTextWhite,
            ),
            items: opsi.entries
                .map(
                  (o) => DropdownMenuItem(
                    value: o.key,
                    child: Text(
                      o.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: _mengirim
                ? null
                : (val) => val != null ? onChanged(val) : null,
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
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
                  Icons.chat_bubble_rounded,
                  color: AppColors.userLimeAccent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Buat Aduan Masalah Magang',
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
                _dropdown(
                  'Kategori Aduan *',
                  _kategori,
                  UserAduanWidgets.kategoriAduan,
                  (v) => setState(() => _kategori = v),
                ),
                const SizedBox(height: 12),
                _dropdown(
                  'Tingkat Prioritas *',
                  _prioritas,
                  UserAduanWidgets.prioritasAduan,
                  (v) => setState(() => _prioritas = v),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Judul Aduan *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _judulCtrl,
                  enabled: !_mengirim,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.userTextWhite,
                  ),
                  decoration: _dekorasi(
                    'Contoh: Akun jaringan lokal tidak dapat mengakses server PLC',
                  ),
                ),
                const SizedBox(height: 6),

                const Text(
                  'Deskripsi Masalah Lengkap *',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: _deskripsiCtrl,
                  enabled: !_mengirim,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.userTextWhite,
                  ),
                  decoration: _dekorasi(
                    'Jelaskan detail waktu kejadian, kronologi, dampak terhadap pekerjaan Anda...',
                  ),
                ),
                const SizedBox(height: 14),

                _dropdown(
                  'Tingkat Kerahasiaan *',
                  _kerahasiaan,
                  UserAduanWidgets.kerahasiaanAduan,
                  (v) => setState(() => _kerahasiaan = v),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Lampiran Bukti',
                  style: TextStyle(
                    fontSize: 11.5,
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
                            ekstensi: AduanService.ekstensiLampiran,
                            maksByte: AduanService.maksLampiranByte,
                            onError: (pesan) => setState(() => _error = pesan),
                          );
                          if (dipilih != null) {
                            setState(() => _lampiran = dipilih);
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Pilih File',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.userTextWhite,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _lampiran != null
                                ? '${_lampiran!.nama} (${_lampiran!.ukuranTeks})'
                                : 'Belum ada file',
                            style: TextStyle(
                              fontSize: 10.5,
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
                  'Format JPG, PNG, PDF, DOCX. Maksimal 10 MB.',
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
                      'Kirim Aduan Resmi',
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
