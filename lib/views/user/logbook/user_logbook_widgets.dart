import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: user_logbook_widgets.dart
/// FOLDER: lib/views/user/logbook/
/// DESKRIPSI:
/// Berisi kumpulan widget UI untuk menu Logbook Kegiatan Harian Peserta Magang
/// (Berdasarkan Gambar 5 sampai Gambar 11).
/// ============================================================================

class UserLogbookWidgets {
  // ===========================================================================
  // 1. TOPBAR DENGAN LOGO PLN & PROFIL RIAN PRATAMA
  // ===========================================================================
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
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.userTextWhite, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Kembali',
                  onPressed: onBack,
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: Image.asset('assets/logo-pln.png', height: 20, fit: BoxFit.contain),
                ),
                const Spacer(),
                CircleAvatar(
                  radius: 13,
                  backgroundColor: AppColors.userLimeAccent,
                  child: Text(
                    nama.isNotEmpty ? nama[0].toUpperCase() : 'R',
                    style: const TextStyle(color: Color(0xFF181B20), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: const Icon(Icons.menu_rounded, color: AppColors.userTextWhite, size: 22),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Menu Utama',
                  onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Logbook Kegiatan Harian',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 3),
            const Text(
              'Dokumentasikan kegiatan, hasil pencapaian, kendala, dan rencana magang Anda setiap hari kerja.',
              style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. KARTU HEADER & TOMBOL "+ BUAT LOGBOOK BARU" (GAMBAR 5-9)
  // ===========================================================================
  static Widget buildActionHeader({required VoidCallback onBuatLogbook}) {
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
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Input aktivitas kerja harian sebelum pukul 17:00 WIB.',
                      style: TextStyle(fontSize: 11, color: AppColors.userTextMuted),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: onBuatLogbook,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Buat Logbook Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userLimeAccent,
                  foregroundColor: const Color(0xFF181B20),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. FILTER TABS KATEGORI (SEMUA, DRAFT, MENUNGGU REVIEW, PERLU REVISI, DISETUJUI)
  // ===========================================================================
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
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.userLimeAccent : AppColors.userCardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? AppColors.userLimeAccent : AppColors.userCardBorder,
                  ),
                ),
                child: Text(
                  tab,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                    color: isActive ? const Color(0xFF181B20) : AppColors.userTextMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ===========================================================================
  // 4. KARTU LOGBOOK DETAIL (SESUAI GAMBAR 9)
  // ===========================================================================
  static Widget buildLogbookDetailCard({
    required Map<String, dynamic> data,
    required VoidCallback onTapDetail,
  }) {
    final String tanggal = data['tanggal'] ?? '-';
    final String waktu = data['waktu'] ?? '08:00 - 16:00 WIB';
    final String judul = data['judul'] ?? '-';
    final String aktivitas = data['aktivitas'] ?? '-';
    final String hasil = data['hasil'] ?? '-';
    final String kendala = data['kendala'] ?? 'Tidak ada kendala berarti selama kegiatan.';
    final String catatanPembimbing = data['catatanPembimbing'] ?? 'Pekerjaan sangat baik dan deskriptif. Pertahankan!';
    final String status = data['status'] ?? 'Disetujui Pembimbing';

    Color statusColor = const Color(0xFF10B981);
    if (status == 'Menunggu Review') {
      statusColor = const Color(0xFFFBBF24);
    } else if (status == 'Perlu Revisi') {
      statusColor = const Color(0xFFEF4444);
    } else if (status == 'Draft') {
      statusColor = const Color(0xFF94A3B8);
    }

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
            Container(width: 4, color: AppColors.userLimeAccent),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Tanggal/Waktu & Badge Status (Gambar 9)
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.userLimeAccent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '$tanggal • $waktu',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.userTextMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Judul Logbook
            Text(
              judul,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 12),

            // 1. Aktivitas
            _buildSectionBlock(
              icon: Icons.list_alt_rounded,
              label: 'AKTIVITAS:',
              content: aktivitas,
            ),
            const SizedBox(height: 8),

            // 2. Hasil / Output
            _buildSectionBlock(
              icon: Icons.track_changes_rounded,
              label: 'HASIL / OUTPUT:',
              content: hasil,
            ),
            const SizedBox(height: 8),

            // 3. Kendala & Solusi
            _buildSectionBlock(
              icon: Icons.warning_amber_rounded,
              iconColor: const Color(0xFFFBBF24),
              label: 'KENDALA & SOLUSI:',
              content: kendala,
            ),
            const SizedBox(height: 14),

            // Footer: Lampiran File & Catatan Pembimbing (Gambar 9)
            Row(
              children: [
                const Icon(Icons.attachment_outlined, size: 14, color: AppColors.userTextMuted),
                const SizedBox(width: 4),
                const Text('Tidak ada lampiran file', style: TextStyle(fontSize: 10.5, color: AppColors.userTextMuted)),
              ],
            ),
            const SizedBox(height: 10),

            // Box Catatan Pembimbing (Gambar 9)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2818), // Amber subtle dark
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded, size: 14, color: Color(0xFFFBBF24)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          const TextSpan(
                            text: 'Catatan Pembimbing: ',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFFBBF24)),
                          ),
                          TextSpan(
                            text: catatanPembimbing,
                            style: const TextStyle(fontSize: 11, color: Color(0xFFFDE68A), height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
            color: Color(0xFFCBD5E1),
            height: 1.35,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 5. EMPTY STATE TAB KATEGORI (SESUAI GAMBAR 5, 6, 7, 8)
  // ===========================================================================
  static Widget buildEmptyState({required VoidCallback onBuatLogbook}) {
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
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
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
              foregroundColor: const Color(0xFF181B20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 6. MODAL DIALOG "ISI LOGBOOK HARIAN" (SESUAI GAMBAR 10 & 11)
  // ===========================================================================
  static void showIsiLogbookModal({
    required BuildContext context,
    required Function(Map<String, dynamic> data, bool isDraft) onSubmit,
  }) {
    DateTime tglKegiatan = DateTime(2026, 11, 5);
    String? selectedAbsensi = 'Senin, 02 Nov 2026 (07:45 - 16:05 WIB)';
    final List<String> listRiwayatAbsensi = [
      'Senin, 02 Nov 2026 (07:45 - 16:05 WIB)',
      'Kamis, 05 Nov 2026 (08:00 - 16:00 WIB)',
    ];

    final judulCtrl = TextEditingController();
    final waktuMulaiCtrl = TextEditingController(text: '08:00 AM');
    final waktuSelesaiCtrl = TextEditingController(text: '04:00 PM');
    final aktivitasCtrl = TextEditingController();
    final outputCtrl = TextEditingController();
    final kendalaCtrl = TextEditingController();
    final solusiCtrl = TextEditingController();
    final rencanaCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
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
                // Top handle
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.userCardBorder, borderRadius: BorderRadius.circular(2)),
                ),

                // Header Modal: Icon notepad + Title + X (Gambar 10)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.edit_note_rounded, color: AppColors.userLimeAccent, size: 22),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Isi Logbook Harian',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.userTextMuted, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.userCardBorder),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // 1. Box: Pilih dari Riwayat Absensi Anda (Gambar 10)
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
                                Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.userLimeAccent),
                                SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Pilih dari Riwayat Absensi Anda:',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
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
                                child: DropdownButton<String>(
                                  value: selectedAbsensi,
                                  isExpanded: true,
                                  dropdownColor: AppColors.userCardBg,
                                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.userTextMuted),
                                  style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                                  items: listRiwayatAbsensi.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                                  onChanged: (val) {
                                    if (val != null) setModalState(() => selectedAbsensi = val);
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Pilih tanggal untuk otomatis mengisi jam masuk dan jam pulang dari data presensi.',
                              style: TextStyle(fontSize: 10.5, color: AppColors.userTextMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Tanggal Kegiatan * & Judul Kegiatan * (Gambar 10)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tanggal Kegiatan *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: tglKegiatan,
                                      firstDate: DateTime(2025),
                                      lastDate: DateTime(2030),
                                    );
                                    if (picked != null) {
                                      setModalState(() => tglKegiatan = picked);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.userCardSubtle,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.userCardBorder),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${tglKegiatan.month.toString().padLeft(2, '0')}/${tglKegiatan.day.toString().padLeft(2, '0')}/${tglKegiatan.year}',
                                            style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                                          ),
                                        ),
                                        const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.userLimeAccent),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Judul Kegiatan *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: judulCtrl,
                                  style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                                  decoration: InputDecoration(
                                    hintText: 'Contoh: Pemeliharaan Server',
                                    hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11),
                                    filled: true,
                                    fillColor: AppColors.userCardSubtle,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Warning Banner Standar Jam Kerja (Gambar 10)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B2516),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFFBBF24)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Tidak ada riwayat presensi tercatat pada tanggal ini. Jam kerja standar (08:00 - 16:00 WIB) digunakan secara otomatis.',
                                style: TextStyle(fontSize: 11, color: Color(0xFFFDE68A), height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3. Waktu Mulai * (🔒 Auto) & Waktu Selesai * (🔒 Auto) (Gambar 10)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Waktu Mulai *',
                                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                      decoration: BoxDecoration(color: const Color(0xFF1E2838), borderRadius: BorderRadius.circular(4)),
                                      child: const Text('🔒 Auto', style: TextStyle(fontSize: 9.5, color: Color(0xFF60A5FA), fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: waktuMulaiCtrl,
                                  style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: AppColors.userCardSubtle,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Waktu Selesai *',
                                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                      decoration: BoxDecoration(color: const Color(0xFF1E2838), borderRadius: BorderRadius.circular(4)),
                                      child: const Text('🔒 Auto', style: TextStyle(fontSize: 9.5, color: Color(0xFF60A5FA), fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: waktuSelesaiCtrl,
                                  style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: AppColors.userCardSubtle,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 4. Rincian Aktivitas Kegiatan * (Gambar 11)
                      const Text('Rincian Aktivitas Kegiatan *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: aktivitasCtrl,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Jelaskan secara detail pekerjaan yang Anda lakukan hari ini...',
                          hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.all(10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 5. Hasil Pekerjaan / Output (Gambar 11)
                      const Text('Hasil Pekerjaan / Output', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: outputCtrl,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Apa hasil nyata atau progress yang dicapai hari ini?',
                          hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.all(10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 6. Kendala / Masalah yang Ditemui & Solusi yang Diterapkan (Gambar 11)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Kendala / Masalah yang Ditemui', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: kendalaCtrl,
                                  maxLines: 2,
                                  style: const TextStyle(fontSize: 11.5, color: AppColors.userTextWhite),
                                  decoration: InputDecoration(
                                    hintText: 'Kendala teknis atau operasional jika ada...',
                                    hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11),
                                    filled: true,
                                    fillColor: AppColors.userCardSubtle,
                                    contentPadding: const EdgeInsets.all(8),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Solusi yang Diterapkan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: solusiCtrl,
                                  maxLines: 2,
                                  style: const TextStyle(fontSize: 11.5, color: AppColors.userTextWhite),
                                  decoration: InputDecoration(
                                    hintText: 'Langkah pemecahan masalah yang dilakukan...',
                                    hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11),
                                    filled: true,
                                    fillColor: AppColors.userCardSubtle,
                                    contentPadding: const EdgeInsets.all(8),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 7. Rencana Kegiatan Selanjutnya (Gambar 11)
                      const Text('Rencana Kegiatan Selanjutnya', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: rencanaCtrl,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Rencana aktivitas hari kerja berikutnya...',
                          hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 8. Lampiran Pendukung (Foto/PDF/DOCX) (Gambar 11)
                      const Text('Lampiran Pendukung (Foto/PDF/DOCX)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.userCardSubtle,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.userCardBorder),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: const Color(0xFF333A44), borderRadius: BorderRadius.circular(6)),
                              child: const Text('Choose File', style: TextStyle(fontSize: 11, color: AppColors.userTextWhite)),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text('No file chosen', style: TextStyle(fontSize: 11, color: AppColors.userTextMuted), overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('Maksimal 10 MB. Format: JPG, PNG, PDF, DOCX.', style: TextStyle(fontSize: 10, color: AppColors.userTextMuted)),
                    ],
                  ),
                ),

                // Footer Buttons: Batal, Simpan Draft, Kirim ke Pembimbing (Gambar 11)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.userCardBorder)),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Batal', style: TextStyle(color: AppColors.userTextMuted)),
                      ),
                      // Simpan Draft Button
                      OutlinedButton.icon(
                        onPressed: () {
                          if (judulCtrl.text.trim().isEmpty) return;
                          onSubmit({
                            'tanggal': '${tglKegiatan.day}/${tglKegiatan.month}/${tglKegiatan.year}',
                            'waktu': '${waktuMulaiCtrl.text} - ${waktuSelesaiCtrl.text}',
                            'judul': judulCtrl.text.trim(),
                            'aktivitas': aktivitasCtrl.text.trim(),
                            'hasil': outputCtrl.text.trim(),
                            'kendala': kendalaCtrl.text.trim(),
                            'status': 'Draft',
                            'catatanPembimbing': '-',
                          }, true);
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.bookmark_outline_rounded, size: 14, color: Color(0xFFFBBF24)),
                        label: const Text('Simpan Draft', style: TextStyle(fontSize: 11.5, color: Color(0xFFFBBF24))),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFBBF24)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      // Kirim ke Pembimbing Button
                      ElevatedButton.icon(
                        onPressed: () {
                          if (judulCtrl.text.trim().isEmpty) return;
                          onSubmit({
                            'tanggal': '${tglKegiatan.day}/${tglKegiatan.month}/${tglKegiatan.year}',
                            'waktu': '${waktuMulaiCtrl.text} - ${waktuSelesaiCtrl.text}',
                            'judul': judulCtrl.text.trim(),
                            'aktivitas': aktivitasCtrl.text.trim(),
                            'hasil': outputCtrl.text.trim(),
                            'kendala': kendalaCtrl.text.trim(),
                            'status': 'Menunggu Review',
                            'catatanPembimbing': 'Menunggu review pembimbing lapangan.',
                          }, false);
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.send_rounded, size: 14),
                        label: const Text('Kirim ke Pembimbing', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.userLimeAccent,
                          foregroundColor: const Color(0xFF181B20),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
