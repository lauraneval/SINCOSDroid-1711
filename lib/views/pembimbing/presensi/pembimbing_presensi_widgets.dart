import 'package:flutter/material.dart';

/// Kumpulan widget untuk halaman Presensi & Koreksi Pembimbing Lapangan (Gambar 1).
/// Didesain modular, bersih, responsif di layar mobile, dan mudah dipahami.
class PembimbingPresensiWidgets {
  // =========================================================================
  // 1. APP BAR / HEADER DENGAN LOGO PLN & PROFIL KANG CIHUY
  // =========================================================================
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
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Back, Logo PLN, Profil Kang Cihuy, Hamburger Menu
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B), size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Kembali',
                  onPressed: onBack,
                ),
                const SizedBox(width: 8),
                Image.asset(
                  'assets/logo-pln.png',
                  height: 24,
                  fit: BoxFit.contain,
                ),
                const Spacer(),

                // Profil Badge
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: const Color(0xFF00A2B9),
                          child: Text(
                            nama.isNotEmpty ? nama[0].toUpperCase() : 'K',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            nama,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                IconButton(
                  icon: const Icon(Icons.menu, color: Color(0xFF1E293B), size: 22),
                  tooltip: 'Menu Pembimbing',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Judul & Subtitle Sesuai Gambar 1
            const Text(
              'Monitoring Presensi & Validasi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pantau kehadiran harian dan setujui permohonan koreksi absensi anak bimbingan Anda.',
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

  // =========================================================================
  // 2. 4 KARTU STATISTIK (TOTAL, HADIR TEPAT, TERLAMBAT, IZIN/SAKIT)
  // =========================================================================
  static Widget buildStatCards({
    required int totalBimbingan,
    required int hadirTepat,
    required int terlambat,
    required int izinSakit,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCardItem(
                title: 'Total Anak Bimbingan',
                value: totalBimbingan.toString().padLeft(2, '0'),
                icon: Icons.people_alt_rounded,
                iconColor: const Color(0xFF00A2B9),
                bgColor: const Color(0xFFE0F7FA),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCardItem(
                title: 'Hadir Tepat Hari Ini',
                value: hadirTepat.toString().padLeft(2, '0'),
                icon: Icons.how_to_reg_rounded,
                iconColor: const Color(0xFF0F9D58),
                bgColor: const Color(0xFFE6F4EA),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildStatCardItem(
                title: 'Terlambat Hari Ini',
                value: terlambat.toString().padLeft(2, '0'),
                icon: Icons.history_rounded,
                iconColor: const Color(0xFFD97706),
                bgColor: const Color(0xFFFEF3C7),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCardItem(
                title: 'Izin / Cuti Sakit Hari Ini',
                value: izinSakit.toString().padLeft(2, '0'),
                icon: Icons.local_hospital_rounded,
                iconColor: const Color(0xFF0284C7),
                bgColor: const Color(0xFFE0F2FE),
              ),
            ),
          ],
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 3. CARD FILTER & JUDUL DAFTAR KEHADIRAN HARIAN (GAMBAR 1)
  // =========================================================================
  static Widget buildFilterSection({
    required BuildContext context,
    required DateTime selectedDate,
    required String selectedMahasiswa,
    required List<String> listMahasiswa,
    required String selectedStatus,
    required List<String> listStatus,
    required ValueChanged<DateTime> onDateChanged,
    required ValueChanged<String?> onMahasiswaChanged,
    required ValueChanged<String?> onStatusChanged,
    required VoidCallback onFilterTap,
  }) {
    final tglStr = '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
    final headerDateStr = '${selectedDate.day.toString().padLeft(2, '0')} ${_getBulanName(selectedDate.month)} ${selectedDate.year}';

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
          // Header Card: Icon Checklist & Judul Daftar Kehadiran Harian
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.format_list_bulleted_rounded,
                  color: Color(0xFF00A2B9),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daftar Kehadiran Harian ($headerDateStr)',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Memantau presensi dan geofencing anak bimbingan pada tanggal yang Anda pilih.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 14),

          // 1. Pilih Tanggal
          const Text(
            'Pilih Tanggal',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                onDateChanged(picked);
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Text(
                    tglStr,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                  ),
                  const Spacer(),
                  const Icon(Icons.calendar_month_rounded, size: 18, color: Color(0xFF00A2B9)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. Filter Mahasiswa
          const Text(
            'Filter Mahasiswa',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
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
                value: selectedMahasiswa,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                items: listMahasiswa.map((mhs) {
                  return DropdownMenuItem<String>(
                    value: mhs,
                    child: Text(mhs, maxLines: 1, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: onMahasiswaChanged,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 3. Status Kehadiran
          const Text(
            'Status Kehadiran',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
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
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                items: listStatus.map((st) {
                  return DropdownMenuItem<String>(
                    value: st,
                    child: Text(st),
                  );
                }).toList(),
                onChanged: onStatusChanged,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Tombol Filter (Cyan / Teal PLN)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onFilterTap,
              icon: const Icon(Icons.filter_alt_rounded, size: 16),
              label: const Text('Filter', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A2B9),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 4. KARTU PRESENSI MAHASISWA (MOBILE CARD SESUAI GAMBAR 1)
  // =========================================================================
  static Widget buildPresensiCard({
    required BuildContext context,
    required Map<String, dynamic> item,
    required VoidCallback onTapDetail,
  }) {
    final nama = item['nama'] ?? '-';
    final nim = item['nim'] ?? '-';
    final tanggal = item['tanggal'] ?? '-';
    final jamMasuk = item['jamMasuk'] ?? '-';
    final jamPulang = item['jamPulang'] ?? '-';
    final status = item['status'] ?? 'Hadir Tepat';
    final jarak = item['jarak'] ?? '20m dari area';
    final catatan = item['catatan'] ?? '-';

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
      child: InkWell(
        onTap: onTapDetail,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Mahasiswa & Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF00A2B9).withAlpha(30),
                    child: Text(
                      nama.isNotEmpty ? nama[0].toUpperCase() : 'M',
                      style: const TextStyle(
                        color: Color(0xFF005A5B),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nama,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NIM: $nim',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF00A2B9),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status Badge: ✓ Hadir Tepat
                  _buildStatusBadge(status),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: Color(0xFFF1F5F9), height: 1),
              const SizedBox(height: 10),

              // Info Tanggal & Jam Masuk / Jam Pulang (Warna Hijau & Biru)
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.event_note_rounded, size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            tanggal,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Jam Masuk
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F4EA),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.login_rounded, size: 12, color: Color(0xFF0F9D58)),
                        const SizedBox(width: 4),
                        Text(
                          jamMasuk,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F9D58),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Jam Pulang
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2FE),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.logout_rounded, size: 12, color: Color(0xFF0284C7)),
                        const SizedBox(width: 4),
                        Text(
                          jamPulang,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0284C7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Bukti & Jarak Geofencing
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF00A2B9)),
                  const SizedBox(width: 4),
                  Text(
                    jarak,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF00A2B9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Catatan
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: Text(
                  catatan,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF475569),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper Badge Status
  static Widget _buildStatusBadge(String status) {
    Color bg = const Color(0xFFE6F4EA);
    Color text = const Color(0xFF0F9D58);
    String label = '✓ Hadir Tepat';

    if (status.contains('Terlambat')) {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFFD97706);
      label = '⚠ Terlambat';
    } else if (status.contains('Izin') || status.contains('Sakit')) {
      bg = const Color(0xFFE0F2FE);
      text = const Color(0xFF0284C7);
      label = 'ℹ Izin/Sakit';
    } else if (status.contains('Alpha') || status.contains('Tidak Hadir')) {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFEF4444);
      label = '✕ Tidak Hadir';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: text.withAlpha(50)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: text,
        ),
      ),
    );
  }

  // =========================================================================
  // 5. DETAIL POPUP / BOTTOM SHEET PRESENSI
  // =========================================================================
  static void showDetailPresensiModal(BuildContext context, Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Rincian Presensi Mahasiswa',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 8),
              _buildDetailRow('Mahasiswa', item['nama'] ?? '-'),
              _buildDetailRow('NIM', item['nim'] ?? '-'),
              _buildDetailRow('Tanggal', item['tanggal'] ?? '-'),
              _buildDetailRow('Jam Masuk', item['jamMasuk'] ?? '-'),
              _buildDetailRow('Jam Pulang', item['jamPulang'] ?? '-'),
              _buildDetailRow('Status', item['status'] ?? '-'),
              _buildDetailRow('Geofencing / Jarak', item['jarak'] ?? '20m dari area'),
              _buildDetailRow('Catatan', item['catatan'] ?? '-'),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A2B9),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            ),
          ),
          const Text(': ', style: TextStyle(color: Color(0xFF64748B))),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
            ),
          ),
        ],
      ),
    );
  }

  static String _getBulanName(int bulan) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    if (bulan >= 1 && bulan <= 12) {
      return months[bulan - 1];
    }
    return '';
  }
}
