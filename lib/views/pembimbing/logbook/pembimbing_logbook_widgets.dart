import 'package:flutter/material.dart';

/// Kumpulan widget modular untuk menu Logbook PKL dan Modal Tinjau & Validasi (Gambar 2 & 3).
class PembimbingLogbookWidgets {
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

            // Judul & Subtitle Sesuai Gambar 2
            const Text(
              'Monitoring & Validasi Logbook Harian',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tinjau dan berikan feedback pada laporan aktivitas kerja harian mahasiswa magang Anda.',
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
  // 2. 3 KARTU STATISTIK (MENUNGGU VALIDASI, TELAH DISETUJUI, PERLU REVISI)
  // =========================================================================
  static Widget buildStatCards({
    required int menungguValidasi,
    required int telahDisetujui,
    required int perluRevisi,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCardItem(
            title: 'Menunggu Validasi',
            value: menungguValidasi.toString().padLeft(2, '0'),
            icon: Icons.hourglass_top_rounded,
            iconColor: const Color(0xFFD97706),
            bgColor: const Color(0xFFFEF3C7),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCardItem(
            title: 'Telah Disetujui',
            value: telahDisetujui.toString().padLeft(2, '0'),
            icon: Icons.check_circle_outline_rounded,
            iconColor: const Color(0xFF0F9D58),
            bgColor: const Color(0xFFE6F4EA),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCardItem(
            title: 'Perlu Revisi',
            value: perluRevisi.toString().padLeft(2, '0'),
            icon: Icons.sync_rounded,
            iconColor: const Color(0xFFEF4444),
            bgColor: const Color(0xFFFEE2E2),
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

  // =========================================================================
  // 3. CARD FILTER & PENCARIAN LOGBOOK (GAMBAR 2)
  // =========================================================================
  static Widget buildFilterSection({
    required BuildContext context,
    required String selectedMahasiswa,
    required List<String> listMahasiswa,
    required String selectedStatus,
    required List<String> listStatus,
    required DateTime? selectedDate,
    required TextEditingController searchCtrl,
    required ValueChanged<String?> onMahasiswaChanged,
    required ValueChanged<String?> onStatusChanged,
    required ValueChanged<DateTime?> onDateChanged,
    required VoidCallback onSearchTap,
  }) {
    final tglStr = selectedDate != null
        ? '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}'
        : 'Pilih tanggal...';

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
          // 1. Pilih Mahasiswa
          const Text(
            'Pilih Mahasiswa',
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

          // 2. Status Validasi
          const Text(
            'Status Validasi',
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
          const SizedBox(height: 12),

          // 3. Tanggal Kegiatan
          const Text(
            'Tanggal Kegiatan',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              onDateChanged(picked);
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
                    style: TextStyle(
                      fontSize: 13,
                      color: selectedDate != null ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
                    ),
                  ),
                  const Spacer(),
                  if (selectedDate != null)
                    GestureDetector(
                      onTap: () => onDateChanged(null),
                      child: const Icon(Icons.close, size: 16, color: Color(0xFF64748B)),
                    )
                  else
                    const Icon(Icons.calendar_month_rounded, size: 18, color: Color(0xFF00A2B9)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 4. Cari Kegiatan + Tombol Cari
          const Text(
            'Cari Kegiatan',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchCtrl,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Cari judul/aktivitas...',
                    hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF00A2B9)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: onSearchTap,
                icon: const Icon(Icons.search, size: 16),
                label: const Text('Cari', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A2B9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 4. KARTU ITEM LOGBOOK MAHASISWA (GAMBAR 2)
  // =========================================================================
  static Widget buildLogbookCard({
    required BuildContext context,
    required Map<String, dynamic> item,
    required VoidCallback onTinjau,
  }) {
    final nama = item['nama'] ?? '-';
    final nim = item['nim'] ?? '-';
    final waktu = item['waktu'] ?? '-';
    final tanggal = item['tanggal'] ?? '-';
    final judul = item['judul'] ?? '-';
    final aktivitas = item['aktivitas'] ?? '-';
    final status = item['status'] ?? 'Disetujui';
    final catatan = item['catatan'] ?? '';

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
            // Baris Atas: Mahasiswa, NIM & Status Badge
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
                _buildStatusBadge(status),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 10),

            // Waktu Kegiatan
            Row(
              children: [
                const Icon(Icons.access_time_rounded, size: 14, color: Color(0xFF64748B)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '$tanggal  •  $waktu',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Judul Kegiatan
            Text(
              judul,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),

            // Uraian Singkat Aktivitas
            Text(
              aktivitas,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                height: 1.35,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),

            // Catatan Pembimbing
            if (catatan.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.comment_outlined, size: 14, color: Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Catatan: $catatan',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF334155),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Tombol Aksi "👁 Tinjau"
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: onTinjau,
                icon: const Icon(Icons.visibility_outlined, size: 15),
                label: const Text('Tinjau', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00A2B9),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
    Color bg = const Color(0xFFE6F4EA);
    Color text = const Color(0xFF0F9D58);
    String label = '✓ Disetujui';

    if (status.contains('Menunggu')) {
      bg = const Color(0xFFFEF3C7);
      text = const Color(0xFFD97706);
      label = '⏳ Menunggu Validasi';
    } else if (status.contains('Revisi')) {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFEF4444);
      label = '⚠ Perlu Revisi';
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
  // 5. MODAL DIALOG / BOTTOM SHEET "TINJAU & VALIDASI LOGBOOK" (GAMBAR 3)
  // =========================================================================
  static void showTinjauValidasiModal({
    required BuildContext context,
    required Map<String, dynamic> item,
    required Function(String status, String catatan) onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _TinjauValidasiDialogContent(item: item, onSave: onSave),
    );
  }
}

/// Widget Stateful untuk Modal Tinjau & Validasi Logbook Sesuai Gambar 3
class _TinjauValidasiDialogContent extends StatefulWidget {
  final Map<String, dynamic> item;
  final Function(String status, String catatan) onSave;

  const _TinjauValidasiDialogContent({
    required this.item,
    required this.onSave,
  });

  @override
  State<_TinjauValidasiDialogContent> createState() => _TinjauValidasiDialogContentState();
}

class _TinjauValidasiDialogContentState extends State<_TinjauValidasiDialogContent> {
  late String _statusVerifikasi;
  late TextEditingController _catatanCtrl;

  final List<String> _statusOptions = [
    'Disetujui (Approved)',
    'Perlu Revisi',
    'Menunggu Validasi',
  ];

  @override
  void initState() {
    super.initState();
    final rawStatus = widget.item['status'] ?? 'Disetujui';
    if (rawStatus.contains('Revisi')) {
      _statusVerifikasi = 'Perlu Revisi';
    } else if (rawStatus.contains('Menunggu')) {
      _statusVerifikasi = 'Menunggu Validasi';
    } else {
      _statusVerifikasi = 'Disetujui (Approved)';
    }

    _catatanCtrl = TextEditingController(
      text: widget.item['catatan'] ?? 'Pekerjaan sangat baik dan deskriptif. Pertahankan!',
    );
  }

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final nama = item['nama'] ?? 'Rian Pratama';
    final nim = item['nim'] ?? '2311102001';
    final tglIso = item['tglIso'] ?? '2026-11-01';
    final jamDetail = item['jamDetail'] ?? '08:00:00 - 16:00:00 WIB';
    final judul = item['judul'] ?? 'Implementasi Modul Pemantauan Jaringan & Telemetry PLTU';
    final uraian = item['aktivitas'] ?? 'Mempelajari arsitektur database operasional monitoring PLTU dan konfigurasi telemetry sensor suhu boiler.';
    final output = item['output'] ?? 'Data telemetri berhasil terhubung dengan sistem visualisasi dashboard lokal.';
    final kendala = item['kendala'] ?? 'Tidak ada kendala berarti selama kegiatan.';
    final solusi = item['solusi'] ?? 'Melakukan koordinasi aktif bersama tim divisi.';
    final rencana = item['rencana'] ?? 'Melanjutkan tindak lanjut kegiatan harian sesuai arahan pembimbing.';

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header Modal: Judul "Tinjau & Validasi Logbook" & Tombol Close
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tinjau & Validasi Logbook',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFE2E8F0), height: 1),

          // Konten Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                // Info Mahasiswa Box (Gambar 3)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'NIM: $nim',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            tglIso,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00A2B9),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            jamDetail,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // JUDUL AKTIVITAS
                const Text(
                  'JUDUL AKTIVITAS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 14),

                // URAIAN AKTIVITAS KERJA
                const Text(
                  'URAIAN AKTIVITAS KERJA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                _buildInfoBox(uraian),
                const SizedBox(height: 14),

                // Baris Grid 1: HASIL KEGIATAN & KENDALA
                Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'HASIL KEGIATAN (OUTPUT)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildInfoBox(output),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'KENDALA & HAMBATAN',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildInfoBox(kendala),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Baris Grid 2: SOLUSI DITERAPKAN & RENCANA SELANJUTNYA
                Column(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SOLUSI DITERAPKAN',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildInfoBox(solusi),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RENCANA SELANJUTNYA',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF64748B),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildInfoBox(rencana),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Garis Pemisah Putus-putus
                Container(
                  height: 1,
                  color: const Color(0xFFCBD5E1),
                ),
                const SizedBox(height: 16),

                // Bagian Keputusan Validasi Pembimbing (Gambar 3)
                Row(
                  children: const [
                    Icon(Icons.person_outline_rounded, color: Color(0xFF00A2B9), size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Keputusan Validasi Pembimbing',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00A2B9),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Status Verifikasi *
                const Text(
                  'Status Verifikasi *',
                  style: TextStyle(
                    fontSize: 12,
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
                      value: _statusVerifikasi,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                      items: _statusOptions.map((st) {
                        return DropdownMenuItem<String>(
                          value: st,
                          child: Text(st, style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B))),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _statusVerifikasi = val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Catatan Review / Alasan Revisi
                const Text(
                  'Catatan Review / Alasan Revisi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _catatanCtrl,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF00A2B9)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Tombol Aksi Simpan & Batal
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF64748B),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          widget.onSave(_statusVerifikasi, _catatanCtrl.text.trim());
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00A2B9),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        child: const Text('Simpan Keputusan', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox(String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        content,
        style: const TextStyle(
          fontSize: 12.5,
          color: Color(0xFF334155),
          height: 1.4,
        ),
      ),
    );
  }
}
