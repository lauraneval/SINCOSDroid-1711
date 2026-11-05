import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: user_cuti_izin_widgets.dart
/// FOLDER: lib/views/user/cuti_izin/
/// DESKRIPSI:
/// Berisi kumpulan widget UI untuk menu "Pengajuan Cuti & Izin" Peserta Magang
/// (Berdasarkan Gambar 1, 2, dan 3).
/// ============================================================================

class UserCutiIzinWidgets {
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
              'Pengajuan Cuti & Izin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 3),
            const Text(
              'Kelola pengajuan ketidakhadiran, izin sakit, keperluan akademik, maupun cuti magang Anda.',
              style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. KARTU HEADER & TOMBOL "+ AJUKAN IZIN BARU" (GAMBAR 1)
  // ===========================================================================
  static Widget buildActionHeader({required VoidCallback onAjukan}) {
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
                  'Pengajuan Cuti & Izin',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
                SizedBox(height: 2),
                Text(
                  'Unggah surat pendukung dan ajukan permohonan ke pembimbing.',
                  style: TextStyle(fontSize: 11, color: AppColors.userTextMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onAjukan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Ajukan Izin Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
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
    );
  }

  // ===========================================================================
  // 3. 3 KARTU RINGKASAN PENGAJUAN (GAMBAR 1)
  // ===========================================================================
  static Widget buildSummaryCards({
    int total = 0,
    int menunggu = 0,
    int disetujui = 0,
  }) {
    return Row(
      children: [
        // 1. Total Pengajuan (Purple)
        Expanded(
          child: _buildSummaryCard(
            icon: Icons.calendar_today_rounded,
            iconBg: const Color(0xFF2E2238),
            iconColor: const Color(0xFFC084FC),
            title: 'Total Pengajuan',
            value: '$total',
            desc: 'Semua permohonan',
          ),
        ),
        const SizedBox(width: 8),

        // 2. Menunggu Persetujuan (Amber)
        Expanded(
          child: _buildSummaryCard(
            icon: Icons.hourglass_empty_rounded,
            iconBg: const Color(0xFF382F18),
            iconColor: const Color(0xFFFBBF24),
            title: 'Menunggu',
            value: '$menunggu',
            desc: 'Sedang ditinjau',
          ),
        ),
        const SizedBox(width: 8),

        // 3. Disetujui (Green)
        Expanded(
          child: _buildSummaryCard(
            icon: Icons.check_circle_outline_rounded,
            iconBg: const Color(0xFF183824),
            iconColor: const Color(0xFF34D399),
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
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(6)),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppColors.userTextMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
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

  // ===========================================================================
  // 4. FILTER SECTION (CARI, KATEGORI, STATUS - GAMBAR 1)
  // ===========================================================================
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
          // 1. Search Bar
          TextField(
            controller: searchCtrl,
            onChanged: onSearchChanged,
            style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
            decoration: InputDecoration(
              hintText: 'Ketik alasan atau jenis izin...',
              hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
              prefixIcon: const Icon(Icons.search_rounded, size: 16, color: AppColors.userTextMuted),
              filled: true,
              fillColor: AppColors.userCardSubtle,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
            ),
          ),
          const SizedBox(height: 10),

          // 2. Row Dropdowns Kategori & Status
          Row(
            children: [
              // Dropdown Kategori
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
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.userTextMuted),
                      style: const TextStyle(fontSize: 11, color: AppColors.userTextWhite),
                      items: listKategori.map((k) => DropdownMenuItem(value: k, child: Text(k, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: onKategoriChanged,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Dropdown Status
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
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.userTextMuted),
                      style: const TextStyle(fontSize: 11, color: AppColors.userTextWhite),
                      items: listStatus.map((s) => DropdownMenuItem(value: s, child: Text(s, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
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

  // ===========================================================================
  // 5. EMPTY STATE (GAMBAR 1)
  // ===========================================================================
  static Widget buildEmptyState({required VoidCallback onAjukan}) {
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
            child: const Icon(Icons.beach_access_rounded, size: 40, color: AppColors.userLimeAccent),
          ),
          const SizedBox(height: 14),
          const Text(
            'Belum Ada Pengajuan Izin / Cuti',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 4),
          const Text(
            'Anda belum pernah mengajukan cuti atau izin. Klik tombol di atas untuk mengajukan.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onAjukan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Ajukan Izin Baru'),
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
  // 6. KARTU PENGAJUAN CUTI & IZIN (KETIKA ADA DATA)
  // ===========================================================================
  static Widget buildCutiItemCard({
    required Map<String, dynamic> data,
    required VoidCallback onDetail,
  }) {
    final String jenis = data['jenis'] ?? 'Izin';
    final String tglMulai = data['tglMulai'] ?? '-';
    final String tglSelesai = data['tglSelesai'] ?? '-';
    final String alasan = data['alasan'] ?? '-';
    final String status = data['status'] ?? 'Menunggu Persetujuan';
    final String kontak = data['kontak'] ?? '-';

    Color statusColor = const Color(0xFFFBBF24); // default amber
    if (status == 'Disetujui') {
      statusColor = const Color(0xFF34D399);
    } else if (status == 'Ditolak') {
      statusColor = const Color(0xFFEF4444);
    }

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
                  jenis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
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
                  status,
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.date_range_rounded, size: 13, color: AppColors.userLimeAccent),
              const SizedBox(width: 6),
              Text(
                '$tglMulai s/d $tglSelesai',
                style: const TextStyle(fontSize: 11.5, color: AppColors.userTextMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            alasan,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFFCBD5E1), height: 1.3),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.userCardBorder),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Kontak: $kontak',
                  style: const TextStyle(fontSize: 10.5, color: AppColors.userTextMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: onDetail,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Detail', style: TextStyle(fontSize: 11.5, color: AppColors.userLimeAccent)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 7. MODAL "FORM PENGAJUAN CUTI & IZIN" (SESUAI GAMBAR 2 & 3)
  // ===========================================================================
  static void showFormModal({
    required BuildContext context,
    required Function(Map<String, dynamic> data) onSubmit,
  }) {
    String selectedJenis = 'Cuti Kepentingan Pribadi / Keluarga';
    final List<String> listJenis = [
      'Cuti Kepentingan Pribadi / Keluarga',
      'Izin Sakit (Wajib melampirkan Surat Dokter)',
      'Izin Kegiatan Akademik (Sidang / Ujian / Kampus)',
      'Izin Kegiatan Dinas / Resmi Perusahaan',
      'Izin Keadaan Darurat',
      'Jenis Izin Lainnya',
    ];

    DateTime? tglMulai = DateTime(2026, 11, 5);
    DateTime? tglSelesai = DateTime(2026, 11, 6);
    final alasanCtrl = TextEditingController();
    final kontakCtrl = TextEditingController(text: 'Bapak Joko Pratama (Orang Tua) (081298765001)');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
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
                // Top Handle
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.userCardBorder, borderRadius: BorderRadius.circular(2)),
                ),

                // Header Modal (Gambar 2)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.edit_calendar_rounded, color: AppColors.userLimeAccent, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Form Pengajuan Cuti & Izin',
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
                      // 1. Jenis Pengajuan Ketidakhadiran * (Gambar 2 & 3)
                      const Text(
                        'Jenis Pengajuan Ketidakhadiran *',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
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
                            value: selectedJenis,
                            isExpanded: true,
                            dropdownColor: AppColors.userCardBg,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.userTextMuted),
                            style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                            items: listJenis.map((j) => DropdownMenuItem(value: j, child: Text(j, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedJenis = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 2. Tanggal Mulai & Tanggal Selesai (Gambar 2)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tanggal Mulai Izin / Cuti *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: tglMulai ?? DateTime(2026, 11, 5),
                                      firstDate: DateTime(2025),
                                      lastDate: DateTime(2030),
                                    );
                                    if (picked != null) {
                                      setModalState(() => tglMulai = picked);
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
                                            tglMulai != null
                                                ? '${tglMulai!.month.toString().padLeft(2, '0')}/${tglMulai!.day.toString().padLeft(2, '0')}/${tglMulai!.year}'
                                                : 'mm/dd/yyyy',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: tglMulai != null ? AppColors.userTextWhite : AppColors.userTextMuted,
                                            ),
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
                                const Text('Tanggal Selesai Izin / Cuti *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: tglSelesai ?? DateTime(2026, 11, 6),
                                      firstDate: DateTime(2025),
                                      lastDate: DateTime(2030),
                                    );
                                    if (picked != null) {
                                      setModalState(() => tglSelesai = picked);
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
                                            tglSelesai != null
                                                ? '${tglSelesai!.month.toString().padLeft(2, '0')}/${tglSelesai!.day.toString().padLeft(2, '0')}/${tglSelesai!.year}'
                                                : 'mm/dd/yyyy',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: tglSelesai != null ? AppColors.userTextWhite : AppColors.userTextMuted,
                                            ),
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
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 3. Alasan Lengkap * (Gambar 2)
                      const Text('Alasan Lengkap *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: alasanCtrl,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Jelaskan keperluan atau keterangan medis sakit...',
                          hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.all(10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 4. Kontak yang Dapat Dihubungi Selama Izin (Gambar 2)
                      const Text('Kontak yang Dapat Dihubungi Selama Izin', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: kontakCtrl,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Nama dan nomor telepon...',
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 5. Lampiran Bukti (Surat Dokter / Surat Izin Kampus) (Gambar 2)
                      const Text('Lampiran Bukti (Surat Dokter / Surat Izin Kampus)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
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
                      const Text('Wajib untuk izin sakit. Format PDF/JPG/PNG. Maksimal 5 MB.', style: TextStyle(fontSize: 10, color: AppColors.userTextMuted)),
                    ],
                  ),
                ),

                // Footer Buttons (Batal & Ajukan Permohonan - Gambar 2)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.userCardBorder)),
                  ),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Batal', style: TextStyle(color: AppColors.userTextMuted)),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (alasanCtrl.text.trim().isEmpty) return;
                          onSubmit({
                            'jenis': selectedJenis,
                            'tglMulai': tglMulai != null ? '${tglMulai!.day}/${tglMulai!.month}/${tglMulai!.year}' : '-',
                            'tglSelesai': tglSelesai != null ? '${tglSelesai!.day}/${tglSelesai!.month}/${tglSelesai!.year}' : '-',
                            'alasan': alasanCtrl.text.trim(),
                            'kontak': kontakCtrl.text.trim(),
                            'status': 'Menunggu Persetujuan',
                          });
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.send_rounded, size: 14),
                        label: const Text('Ajukan Permohonan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.userLimeAccent,
                          foregroundColor: const Color(0xFF181B20),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
