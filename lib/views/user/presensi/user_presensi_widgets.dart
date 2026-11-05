import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: user_presensi_widgets.dart
/// FOLDER: lib/views/user/presensi/
/// DESKRIPSI:
/// Berisi kumpulan widget UI untuk menu "Presensi & Kehadiran" / "Presensi & Koreksi"
/// Peserta Magang (Gambar 1, 2, 3, dan 4).
/// ============================================================================

class UserPresensiWidgets {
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
              'Presensi & Kehadiran',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 3),
            const Text(
              'Pantau riwayat absensi, jam kerja, dan ajukan koreksi kehadiran jika terdapat ketidaksesuaian.',
              style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. KARTU STATISTIK 4 METRIK KEHADIRAN (GAMBAR 1)
  // ===========================================================================
  static Widget buildMetricCardsGrid({
    int totalHadir = 1,
    int terlambat = 0,
    int izinSakit = 0,
    int tanpaKeterangan = 0,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'TOTAL HADIR',
                value: '$totalHadir Hari',
                desc: 'Total presensi tercatat',
                valueColor: AppColors.userLimeAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'TERLAMBAT',
                value: '$terlambat Kali',
                desc: 'Presensi lewat toleransi',
                valueColor: const Color(0xFFFBBF24),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'IZIN / SAKIT',
                value: '$izinSakit Hari',
                desc: 'Dengan surat keterangan',
                valueColor: const Color(0xFF60A5FA),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'TANPA KETERANGAN',
                value: '$tanpaKeterangan Hari',
                desc: 'Tidak melakukan presensi',
                valueColor: const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _buildMetricCard({
    required String title,
    required String value,
    required String desc,
    required Color valueColor,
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
          Text(
            title,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: valueColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            style: const TextStyle(fontSize: 9.5, color: AppColors.userTextMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. KARTU GPS RADIUS & AKSI CHECK-IN / CHECK-OUT
  // ===========================================================================
  static Widget buildGpsStatusCard({
    required bool isCheckedIn,
    required VoidCallback onCheckIn,
    required VoidCallback onCheckOut,
  }) {
    return Container(
      width: double.infinity,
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
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.userLimeAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.my_location_rounded, color: AppColors.userLimeAccent, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Area Kantor Utama PLTU Adipala',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                    ),
                    Text(
                      '📍 Radius GPS: 15m (Dalam jangkauan valid)',
                      style: TextStyle(fontSize: 10.5, color: AppColors.userLimeAccent),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isCheckedIn ? null : onCheckIn,
                  icon: const Icon(Icons.login_rounded, size: 15),
                  label: Text(isCheckedIn ? 'Sudah Check-In' : 'Check-In Masuk', style: const TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.userLimeAccent,
                    foregroundColor: const Color(0xFF181B20),
                    disabledBackgroundColor: AppColors.userCardSubtle,
                    disabledForegroundColor: AppColors.userTextMuted,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isCheckedIn ? onCheckOut : null,
                  icon: const Icon(Icons.logout_rounded, size: 15),
                  label: const Text('Check-Out Pulang', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.userTextWhite,
                    side: BorderSide(color: isCheckedIn ? AppColors.userLimeAccent : AppColors.userCardBorder),
                    disabledForegroundColor: AppColors.userTextMuted,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
  // 4. HEADER RIWAYAT PRESENSI & TOMBOL "+ AJUKAN KOREKSI" (GAMBAR 1)
  // ===========================================================================
  static Widget buildRiwayatHeaderSection({
    required VoidCallback onAjukanKoreksi,
    required String? filterTanggal,
    required VoidCallback onPickTanggal,
    required String selectedStatus,
    required List<String> statusList,
    required ValueChanged<String?> onStatusChanged,
  }) {
    return Container(
      width: double.infinity,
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Presensi',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Data presensi tercatat otomatis oleh sistem.',
                      style: TextStyle(fontSize: 11, color: AppColors.userTextMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Tombol "+ Ajukan Koreksi" (Gambar 1)
              ElevatedButton.icon(
                onPressed: onAjukanKoreksi,
                icon: const Icon(Icons.edit_calendar_rounded, size: 14),
                label: const Text('Ajukan Koreksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userCardSubtle,
                  foregroundColor: AppColors.userLimeAccent,
                  elevation: 0,
                  side: const BorderSide(color: AppColors.userCardBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Baris Filter Tanggal & Filter Status (Gambar 1)
          Row(
            children: [
              // Filter Tanggal
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: onPickTanggal,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 15, color: AppColors.userLimeAccent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            filterTanggal ?? 'Pilih tanggal',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: filterTanggal != null ? AppColors.userTextWhite : AppColors.userTextMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Filter Status
              Expanded(
                flex: 3,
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
                      style: const TextStyle(fontSize: 11.5, color: AppColors.userTextWhite),
                      items: statusList.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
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
  // 5. KARTU DATA PRESENSI SESUAI TABEL GAMBAR 1
  // ===========================================================================
  static Widget buildPresensiItemCard({
    required Map<String, dynamic> data,
    required VoidCallback onDetail,
  }) {
    final String tanggal = data['tanggal'] ?? '-';
    final String jamMasuk = data['jamMasuk'] ?? '--:--';
    final String jamPulang = data['jamPulang'] ?? '--:--';
    final String totalJam = data['totalJam'] ?? '8j 20m';
    final String status = data['status'] ?? 'Hadir';
    final String statusMasuk = data['statusMasuk'] ?? 'Tepat Waktu';
    final String statusPulang = data['statusPulang'] ?? 'Tepat Waktu';
    final String lokasi = data['lokasi'] ?? '📍 Kantor Utama PLTU Adipala';

    final bool isHadir = (status == 'Hadir' || status == 'Hadir Tepat');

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
          // Header: Tanggal & Badge Status
          Row(
            children: [
              Expanded(
                child: Text(
                  tanggal,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isHadir ? const Color(0x2610B981) : const Color(0x26EF4444),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isHadir ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Baris Jam Masuk & Jam Pulang & Total Jam
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('JAM MASUK', style: TextStyle(fontSize: 9.5, color: AppColors.userTextMuted, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(jamMasuk, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 2),
                      Text(statusMasuk, style: const TextStyle(fontSize: 9.5, color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('JAM PULANG', style: TextStyle(fontSize: 9.5, color: AppColors.userTextMuted, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(jamPulang, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 2),
                      Text(statusPulang, style: const TextStyle(fontSize: 9.5, color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('TOTAL JAM', style: TextStyle(fontSize: 9.5, color: AppColors.userTextMuted, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(totalJam, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Footer: Lokasi & Tombol Detail (Gambar 1)
          Row(
            children: [
              Expanded(
                child: Text(
                  lokasi,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.userTextMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onDetail,
                icon: const Icon(Icons.visibility_outlined, size: 13),
                label: const Text('Detail', style: TextStyle(fontSize: 11)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.userTextWhite,
                  side: const BorderSide(color: AppColors.userCardBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 6. EMPTY STATE JIKA DATA TIDAK DITEMUKAN (GAMBAR 4)
  // ===========================================================================
  static Widget buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(12),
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
            child: const Icon(Icons.event_busy_rounded, size: 36, color: AppColors.userLimeAccent),
          ),
          const SizedBox(height: 14),
          const Text(
            'Tidak Ada Data Presensi',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tidak ada riwayat presensi yang sesuai dengan filter yang dipilih.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 7. MODAL DIALOG "AJUKAN KOREKSI PRESENSI" (GAMBAR 2)
  // ===========================================================================
  static void showAjukanKoreksiModal({
    required BuildContext context,
    required Function(Map<String, dynamic> data) onSubmit,
  }) {
    DateTime tglKoreksi = DateTime(2026, 11, 5);
    String jenisKoreksi = 'Lupa Check-In';
    final List<String> listJenis = [
      'Lupa Check-In',
      'Lupa Check-Out',
      'Kendala Teknis / GPS Error',
      'Koreksi Jam Kerja',
    ];
    final jamMasukCtrl = TextEditingController(text: '07:45 AM');
    final jamPulangCtrl = TextEditingController(text: '04:00 PM');
    final alasanCtrl = TextEditingController();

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
                // Handle Bar
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.userCardBorder, borderRadius: BorderRadius.circular(2)),
                ),

                // Header Modal: Icon file + Title + X
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.edit_calendar_rounded, color: AppColors.userLimeAccent, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Ajukan Koreksi Presensi',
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
                      // Alert Banner (Gambar 2)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E2838),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF2563EB).withValues(alpha: 0.4)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline_rounded, color: Color(0xFF60A5FA), size: 16),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pengajuan koreksi hanya untuk presensi yang terlewat atau terjadi kendala sistem pada saat absen. Koreksi akan diverifikasi oleh pembimbing.',
                                style: TextStyle(fontSize: 11, color: Color(0xFFBFDBFE), height: 1.35),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 1. Tanggal yang Dikoreksi *
                      const Text('Tanggal yang Dikoreksi *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: tglKoreksi,
                            firstDate: DateTime(2025),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => tglKoreksi = picked);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.userCardSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.userCardBorder),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${tglKoreksi.day.toString().padLeft(2, '0')}/${tglKoreksi.month.toString().padLeft(2, '0')}/${tglKoreksi.year}',
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.userTextWhite),
                                ),
                              ),
                              const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.userLimeAccent),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 2. Jenis Koreksi *
                      const Text('Jenis Koreksi *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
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
                            value: jenisKoreksi,
                            isExpanded: true,
                            dropdownColor: AppColors.userCardBg,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.userTextMuted),
                            style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                            items: listJenis.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => jenisKoreksi = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3. Jam Masuk & Jam Pulang Seharusnya * (Gambar 2)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Jam Masuk Seharusnya *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: jamMasukCtrl,
                                  style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                                  decoration: InputDecoration(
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
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Jam Pulang Seharusnya *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                TextField(
                                  controller: jamPulangCtrl,
                                  style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                                  decoration: InputDecoration(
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

                      // 4. Alasan Pengajuan Koreksi * (Gambar 2)
                      const Text('Alasan Pengajuan Koreksi *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: alasanCtrl,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Jelaskan secara detail alasan mengapa koreksi ini diajukan...',
                          hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.all(10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 5. Bukti Pendukung (Foto/Screenshot) (Gambar 2)
                      const Text('Bukti Pendukung (Foto/Screenshot)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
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
                      const Text('Format: JPG, PNG, PDF. Maks 5MB.', style: TextStyle(fontSize: 10, color: AppColors.userTextMuted)),
                    ],
                  ),
                ),

                // Footer Buttons (Batal & Kirim Pengajuan - Gambar 2)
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
                            'tanggal': '${tglKoreksi.day}/${tglKoreksi.month}/${tglKoreksi.year}',
                            'jenis': jenisKoreksi,
                            'jamMasuk': jamMasukCtrl.text.trim(),
                            'jamPulang': jamPulangCtrl.text.trim(),
                            'alasan': alasanCtrl.text.trim(),
                          });
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.send_rounded, size: 14),
                        label: const Text('Kirim Pengajuan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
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

  // ===========================================================================
  // 8. MODAL DIALOG "DETAIL PRESENSI" (GAMBAR 3)
  // ===========================================================================
  static void showDetailPresensiModal({
    required BuildContext context,
    required Map<String, dynamic> data,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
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
              decoration: BoxDecoration(color: AppColors.userCardBorder, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, color: AppColors.userLimeAccent, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Detail Presensi',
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
                  // Info Tanggal & Status (Gambar 3)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data['tanggal'] ?? 'Senin, 02 November 2026',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: const Color(0x2610B981), borderRadius: BorderRadius.circular(6)),
                        child: const Text(
                          'Hadir - Tepat Waktu',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Grid: Check-In Masuk & Check-Out Pulang (Gambar 3)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildDetailCheckBlock(
                          title: 'CHECK-IN MASUK',
                          jam: data['jamMasuk'] ?? '07:45 WIB',
                          status: 'Tepat Waktu',
                          jarak: '12m dari titik pusat',
                          koordinat: '-7.689201, 109.102345',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDetailCheckBlock(
                          title: 'CHECK-OUT PULANG',
                          jam: data['jamPulang'] ?? '16:05 WIB',
                          status: 'Tepat Waktu',
                          jarak: '18m dari titik pusat',
                          koordinat: '-7.689188, 109.102312',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Total Waktu Kerja
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Text('Total Waktu Kerja:', style: TextStyle(fontSize: 12, color: AppColors.userTextMuted)),
                        ),
                        Text('8 Jam 20 Menit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Catatan Sistem (Gambar 3)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_rounded, size: 16, color: AppColors.userLimeAccent),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Presensi terverifikasi otomatis via GPS geofence PLTU Adipala.',
                            style: TextStyle(fontSize: 11, color: AppColors.userTextMuted, height: 1.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.userCardSubtle,
                    foregroundColor: AppColors.userTextWhite,
                    side: const BorderSide(color: AppColors.userCardBorder),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDetailCheckBlock({
    required String title,
    required String jam,
    required String status,
    required String jarak,
    required String koordinat,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.userCardSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(jam, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
          const SizedBox(height: 2),
          Text(status, style: const TextStyle(fontSize: 10, color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('📍 $jarak', style: const TextStyle(fontSize: 10, color: AppColors.userTextMuted)),
          Text(koordinat, style: const TextStyle(fontSize: 9.5, color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
}
