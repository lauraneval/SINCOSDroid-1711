import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';

/// Widgets for the supervisor's complaint pages.
class PembimbingAduanWidgets {
  static Widget buildHeader({
    required BuildContext context,
    required GlobalKey<ScaffoldState> scaffoldKey,
    required VoidCallback onBack,
    String nama = 'Kang Cihuy',
    String role = 'Pembimbing Lapangan',
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(onBack: onBack),
            const SizedBox(height: 12),

            const Text(
              'Monitoring Aduan & Kendala Lapangan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tanggapi kendala operasional, fasilitas, maupun pertanyaan teknis yang dilaporkan oleh mahasiswa bimbingan Anda.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildStatCards({
    required int aduanBaru,
    required int sedangDiproses,
    required int selesaiDitangani,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCardItem(
            title: 'Aduan Baru Masuk',
            value: aduanBaru.toString().padLeft(2, '0'),
            icon: Icons.inbox_rounded,
            iconColor: const Color(0xFFD97706),
            bgColor: const Color(0xFFFEF3C7),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCardItem(
            title: 'Sedang Diproses',
            value: sedangDiproses.toString().padLeft(2, '0'),
            icon: Icons.pending_actions_rounded,
            iconColor: const Color(0xFF0284C7),
            bgColor: const Color(0xFFE0F2FE),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCardItem(
            title: 'Selesai Ditangani',
            value: selesaiDitangani.toString().padLeft(2, '0'),
            icon: Icons.check_circle_outline_rounded,
            iconColor: const Color(0xFF0F9D58),
            bgColor: const Color(0xFFE6F4EA),
          ),
        ),
      ],
    );
  }

  static Widget _buildStatCardItem({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildFilterSection({
    required BuildContext context,
    required String selectedStatus,
    required List<String> listStatus,
    required String selectedPrioritas,
    required List<String> listPrioritas,
    required ValueChanged<String?> onStatusChanged,
    required ValueChanged<String?> onPrioritasChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Aduan',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedStatus,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF64748B),
                ),
                style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                items: listStatus.map((st) {
                  return DropdownMenuItem<String>(value: st, child: Text(st));
                }).toList(),
                onChanged: onStatusChanged,
              ),
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Tingkat Prioritas',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedPrioritas,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF64748B),
                ),
                style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                items: listPrioritas.map((pr) {
                  return DropdownMenuItem<String>(value: pr, child: Text(pr));
                }).toList(),
                onChanged: onPrioritasChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.forum_outlined,
              size: 40,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada aduan kendala yang masuk dari mahasiswa.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildAduanCard({
    required BuildContext context,
    required Map<String, dynamic> item,
    required VoidCallback onTanggapi,
  }) {
    final tiket = item['tiket'] ?? '-';
    final nama = item['nama'] ?? '-';
    final nim = item['nim'] ?? '-';
    final prioritas = item['prioritas'] ?? 'Sedang';
    final kategori = item['kategori'] ?? 'Fasilitas';
    final subjek = item['subjek'] ?? '-';
    final uraian = item['uraian'] ?? '-';
    final status = item['status'] ?? 'Aduan Baru';
    final waktu = item['waktu'] ?? '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F7FA),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tiket,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00A2B9),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$nama ($nim)',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusBadge(status),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _buildPrioritasBadge(prioritas),
                Text(
                  'Kategori: $kategori',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                Text(
                  '• $waktu',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              subjek,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),

            Text(
              uraian,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF475569),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),

            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: onTanggapi,
                icon: const Icon(Icons.reply_rounded, size: 14),
                label: const Text(
                  'Tanggapi Kendala',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A2B9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildStatusBadge(String status) {
    Color bg = const Color(0xFFFEF3C7);
    Color text = const Color(0xFFD97706);

    if (status.contains('Selesai')) {
      bg = const Color(0xFFE6F4EA);
      text = const Color(0xFF0F9D58);
    } else if (status.contains('Diproses') ||
        status.contains('Ditangani') ||
        status.contains('Terverifikasi')) {
      bg = const Color(0xFFE0F2FE);
      text = const Color(0xFF0284C7);
    } else if (status.contains('Ditolak') || status.contains('Ditutup')) {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFDC2626);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: text.withAlpha(50)),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }

  static Widget _buildPrioritasBadge(String prioritas) {
    Color bg = const Color(0xFFF1F5F9);
    Color text = const Color(0xFF475569);

    if (prioritas == 'Urgent' || prioritas == 'Tinggi') {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFEF4444);
    } else if (prioritas == 'Sedang') {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFFD97706);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Prioritas $prioritas',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }

  /// Complaint statuses a supervisor can set (same as the web response form).
  static const Map<String, String> statusTanggapan = {
    'verified': 'Terverifikasi',
    'in_progress': 'Sedang Diproses',
    'waiting_for_participant': 'Menunggu Respon Peserta',
    'resolved': 'Selesai Ditangani',
    'closed': 'Ditutup',
    'rejected': 'Ditolak',
  };

  /// [onSave] sends status, response and internal note to the server. It returns
  /// null on success, or an error message.
  static void showTanggapiAduanModal({
    required BuildContext context,
    required Map<String, dynamic> item,
    required Future<String?> Function(
      String status,
      String tanggapan,
      bool internal,
    )
    onSave,
  }) {
    final tanggapanCtrl = TextEditingController();
    String statusDipilih = statusTanggapan.containsKey(item['statusKey'])
        ? item['statusKey'] as String
        : 'in_progress';
    bool internal = false;
    bool mengirim = false;
    String? error;
    final riwayat =
        (item['balasan'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(modalCtx).size.height * 0.85,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Tanggapi Kendala Mahasiswa',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Color(0xFF64748B),
                            ),
                            onPressed: () => Navigator.pop(modalCtx),
                          ),
                        ],
                      ),
                      const Divider(color: Color(0xFFE2E8F0)),
                      const SizedBox(height: 8),

                      Text(
                        'Tiket: ${item['tiket']} - ${item['subjek']}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Uraian: ${item['uraian']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),

                      // Response history, including internal notes that only staff can see.
                      if (riwayat.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Riwayat Tanggapan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final r in riwayat)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: r['internal'] == true
                                  ? const Color(0xFFFEF3C7)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${r['penulis']}${r['internal'] == true ? ' (catatan internal)' : ''} · ${r['waktu']}\n${r['pesan']}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF334155),
                                height: 1.35,
                              ),
                            ),
                          ),
                      ],
                      const SizedBox(height: 14),

                      const Text(
                        'Update Status Kendala *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final st in statusTanggapan.entries)
                            ChoiceChip(
                              label: Text(st.value),
                              selected: statusDipilih == st.key,
                              selectedColor: const Color(0xFFE0F2FE),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                color: statusDipilih == st.key
                                    ? const Color(0xFF0284C7)
                                    : const Color(0xFF64748B),
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (val) {
                                if (val) {
                                  setModalState(() => statusDipilih = st.key);
                                }
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      const Text(
                        'Tanggapan / Solusi Pembimbing *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: tanggapanCtrl,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText:
                              'Tuliskan tanggapan, petunjuk, atau solusi untuk mahasiswa...',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      CheckboxListTile(
                        value: internal,
                        onChanged: (v) =>
                            setModalState(() => internal = v ?? false),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        dense: true,
                        title: const Text(
                          'Catatan internal (tidak terlihat oleh peserta)',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            error!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: mengirim
                              ? null
                              : () async {
                                  if (tanggapanCtrl.text.trim().length < 3) {
                                    setModalState(
                                      () => error =
                                          'Tanggapan minimal 3 karakter.',
                                    );
                                    return;
                                  }
                                  setModalState(() {
                                    mengirim = true;
                                    error = null;
                                  });
                                  final hasil = await onSave(
                                    statusDipilih,
                                    tanggapanCtrl.text.trim(),
                                    internal,
                                  );
                                  if (!modalCtx.mounted) return;
                                  if (hasil == null) {
                                    Navigator.pop(modalCtx);
                                  } else {
                                    setModalState(() {
                                      mengirim = false;
                                      error = hasil;
                                    });
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A2B9),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: mengirim
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Kirim Tanggapan',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
