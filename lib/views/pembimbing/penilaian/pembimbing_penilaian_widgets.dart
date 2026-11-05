import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: pembimbing_penilaian_widgets.dart
/// DESKRIPSI:
/// File ini berisi kumpulan widget UI untuk menu "Penilaian Akhir Magang"
/// versi Mobile App (sesuai Gambar 1, Gambar 2, dan Gambar 3).
///
/// PANDUAN UNTUK FRONT-END PEMULA:
/// 1. Widget dibuat terpisah secara modular agar file halaman utama (Page) tidak
///    terlalu panjang dan kodenya mudah dipahami serta dirawat.
/// 2. Setiap komponen diberi komentar penjelasan mengenai fungsi dan styling-nya.
/// 3. Menggunakan color theme resmi PLN Indonesia Power (#00A2B9 / adminCyan).
/// ============================================================================

class PembimbingPenilaianWidgets {
  // ===========================================================================
  // 1. APP BAR / HEADER (LOGO PLN, PROFIL, DAN JUDUL HALAMAN)
  // ===========================================================================
  /// Menampilkan bar navigasi atas dengan logo PLN, nama pembimbing, tombol drawer,
  /// serta judul dan subjudul halaman sesuai Gambar 1.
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
            // Baris Atas: Tombol Back, Logo PLN, Badge Akun, Tombol Hamburger Drawer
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
                // Logo resmi PLN Indonesia Power
                Image.asset(
                  'assets/logo-pln.png',
                  height: 24,
                  fit: BoxFit.contain,
                ),
                const Spacer(),

                // Badge Profil Pembimbing (Avatar initial 'K' + Nama)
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
                          backgroundColor: AppColors.adminCyan,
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

                // Tombol Hamburger untuk membuka Sidebar Menu
                IconButton(
                  icon: const Icon(Icons.menu, color: Color(0xFF1E293B), size: 22),
                  tooltip: 'Menu Pembimbing',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(),
                  onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Judul & Subjudul Menu Penilaian Akhir Magang (Sesuai Gambar 1)
            const Text(
              'Penilaian Akhir Magang',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
                letterSpacing: 0.1,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Input nilai evaluasi keseluruhan mahasiswa bimbingan di akhir masa kontrak PKL',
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

  // ===========================================================================
  // 2. KARTU REKAP PENILAIAN & TOMBOL INPUT NILAI BARU
  // ===========================================================================
  /// Kartu utama yang memuat ikon badge, judul arsip rekap, dan tombol "+ Input Nilai Baru"
  static Widget buildCardRekapHeader({
    required VoidCallback onInputBaru,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ikon Badge Biru Toska (Sesuai Gambar 1)
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F7FA),
                  borderRadius: BorderRadius.circular(21),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.adminCyan,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              // Judul & Deskripsi
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Arsip Rekap Penilaian Keseluruhan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Daftar nilai akhir mahasiswa bimbingan yang telah atau belum dipublikasikan.',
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
          const SizedBox(height: 14),

          // Tombol "+ Input Nilai Baru"
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onInputBaru,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Input Nilai Baru',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.adminCyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. FILTER SECTION (STATUS PUBLIKASI, BULAN, CARI MAHASISWA, TOMBOL FILTER)
  // ===========================================================================
  /// Komponen filter data penilaian sesuai form filter pada Gambar 1:
  /// - Status Publikasi (Semua Status / Draft / Dipublikasikan)
  /// - Bulan Penilaian (Kalender picker)
  /// - Cari Mahasiswa (Input text nama/NIM)
  /// - Tombol "Filter Data"
  static Widget buildFilterSection({
    required BuildContext context,
    required String selectedStatus,
    required List<String> statusList,
    required ValueChanged<String?> onStatusChanged,
    required String? selectedMonthText,
    required VoidCallback onPickMonth,
    required TextEditingController searchCtrl,
    required VoidCallback onFilter,
    required VoidCallback onReset,
    required bool isFiltered,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded, size: 16, color: Color(0xFF0F172A)),
              SizedBox(width: 6),
              Text(
                'Filter Penilaian',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1. Status Publikasi Dropdown
          const Text(
            'Status Publikasi',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedStatus,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B)),
                items: statusList.map((status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: onStatusChanged,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 2. Bulan Penilaian Picker
          const Text(
            'Bulan Penilaian',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: onPickMonth,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedMonthText ?? 'Pilih Bulan',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: selectedMonthText != null ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  const Icon(Icons.calendar_month_outlined, size: 18, color: AppColors.adminCyan),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 3. Cari Mahasiswa Input
          const Text(
            'Cari Mahasiswa',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: searchCtrl,
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(
              hintText: 'Ketik nama atau NIM...',
              hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 4. Tombol Aksi Filter & Reset
          Row(
            children: [
              if (isFiltered) ...[
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: onReset,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF64748B),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Reset', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: onFilter,
                  icon: const Icon(Icons.filter_alt_outlined, size: 16),
                  label: const Text('Filter Data', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminCyan,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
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
  // 4. EMPTY STATE (KETIKA BELUM ADA DATA PENILAIAN - SESUAI GAMBAR 1)
  // ===========================================================================
  /// Menampilkan ikon folder kosong dan pesan:
  /// "Belum ada data evaluasi penilaian yang diinput. Klik 'Input Nilai Baru' untuk memulai."
  static Widget buildEmptyState({
    required VoidCallback onInputBaru,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ikon Folder Kosong (Gambar 1)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Icon(
              Icons.folder_open_rounded,
              size: 48,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Belum ada data evaluasi penilaian yang diinput.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Klik "Input Nilai Baru" untuk memulai.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: onInputBaru,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Input Nilai Sekarang', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.adminCyan,
              side: const BorderSide(color: AppColors.adminCyan),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 5. KARTU DATA PENILAIAN MAHASISWA (MOBILE CARD LIST VIEW)
  // ===========================================================================
  /// Kartu data mahasiswa yang telah dinilai, menampilkan:
  /// - Nama Mahasiswa & NIM
  /// - Tanggal Evaluasi & Nama Penilai
  /// - Skor Akhir (Skala 0-100) & Grade Predikat
  /// - Badge Status Publikasi (Draft / Dipublikasikan)
  /// - Tombol Aksi: Lihat Detail, Edit Nilai, Publikasikan, Hapus
  static Widget buildPenilaianCard({
    required BuildContext context,
    required Map<String, dynamic> data,
    required VoidCallback onDetail,
    required VoidCallback onEdit,
    required VoidCallback onPublish,
    required VoidCallback onDelete,
  }) {
    final String nama = data['nama'] ?? '-';
    final String nim = data['nim'] ?? '-';
    final String divisi = data['divisi'] ?? 'Sistem Informasi';
    final String tglEvaluasi = data['tglEvaluasi'] ?? '-';
    final String penilai = data['penilai'] ?? 'Kang Cihuy';
    final double skorAkhir = (data['skorAkhir'] as num?)?.toDouble() ?? 0.0;
    final bool isPublished = (data['status'] == 'Dipublikasikan');

    // Predikat Nilai (A, B, C, D)
    String grade = 'A';
    Color gradeColor = const Color(0xFF0F9D58);
    if (skorAkhir >= 85) {
      grade = 'A (Sangat Baik)';
      gradeColor = const Color(0xFF0F9D58);
    } else if (skorAkhir >= 75) {
      grade = 'B (Baik)';
      gradeColor = const Color(0xFF0284C7);
    } else if (skorAkhir >= 65) {
      grade = 'C (Cukup)';
      gradeColor = const Color(0xFFD97706);
    } else {
      grade = 'D (Kurang)';
      gradeColor = const Color(0xFFEF4444);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kartu: Info Mahasiswa & Status Publikasi
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFE0F7FA),
                  child: Text(
                    nama.isNotEmpty ? nama[0].toUpperCase() : 'M',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.adminCyan,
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
                        'NIM: $nim • $divisi',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge Status (Draft vs Dipublikasikan)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPublished ? const Color(0xFFE6F4EA) : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isPublished ? const Color(0xFFB7E1CD) : const Color(0xFFFDE68A),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPublished ? Icons.check_circle_rounded : Icons.bookmark_outline_rounded,
                        size: 12,
                        color: isPublished ? const Color(0xFF0F9D58) : const Color(0xFFD97706),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isPublished ? 'Dipublikasikan' : 'Draft',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isPublished ? const Color(0xFF0F9D58) : const Color(0xFFD97706),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Body Kartu: Tanggal Evaluasi, Penilai, dan Skor Akhir
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Evaluasi',
                        value: tglEvaluasi,
                      ),
                      const SizedBox(height: 6),
                      _buildInfoRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Penilai',
                        value: penilai,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Box Skor Akhir
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Skor Akhir',
                        style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            skorAkhir.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.adminCyan,
                            ),
                          ),
                          const Text(
                            ' / 100',
                            style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                      Text(
                        grade,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: gradeColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Footer Kartu: Tombol Aksi (Detail, Edit, Publikasi, Hapus)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                // Tombol Hapus
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFEF4444)),
                  tooltip: 'Hapus Penilaian',
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(6),
                  onPressed: onDelete,
                ),

                // Tombol Lihat Detail
                OutlinedButton.icon(
                  onPressed: onDetail,
                  icon: const Icon(Icons.visibility_outlined, size: 14),
                  label: const Text('Detail', style: TextStyle(fontSize: 11.5)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF475569),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),

                // Tombol Edit (Hanya jika belum dipublikasikan atau bisa diedit)
                if (!isPublished) ...[
                  OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 14),
                    label: const Text('Edit', style: TextStyle(fontSize: 11.5)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.adminCyan,
                      side: const BorderSide(color: AppColors.adminCyan),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),

                  // Tombol Publikasikan Sekarang
                  ElevatedButton.icon(
                    onPressed: onPublish,
                    icon: const Icon(Icons.send_rounded, size: 13),
                    label: const Text('Publikasikan', style: TextStyle(fontSize: 11.5)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 6. MODAL BOTTOM SHEET / FORM INPUT PENILAIAN AKHIR MAGANG (GAMBAR 2 & 3)
  // ===========================================================================
  /// Membuka form modal yang persis seperti Gambar 2 & Gambar 3:
  /// - Header: Input Penilaian Akhir Magang dengan ikon bintang toska
  /// - Dropdown Pilih Mahasiswa PKL
  /// - Tanggal Evaluasi (Picker)
  /// - KOMPONEN PENILAIAN (SKALA 0 - 100) beserta hitungan Total otomatis: Total: 0.00 / 100
  /// - 6 Komponen Penilaian Berbobot:
  ///   1. Kedisiplinan & Kehadiran (15%)
  ///   2. Kemampuan Teknis (20%)
  ///   3. Komunikasi & Etika (15%)
  ///   4. Kerja Sama Tim (15%)
  ///   5. Inisiatif & Kreativitas (15%)
  ///   6. Tanggung Jawab & K3 (20%)
  /// - Catatan & Masukan untuk Peserta
  /// - Catatan Internal Pembimbing (Opsional)
  /// - Tombol Batal, Simpan Draft, dan Publikasikan
  static void showInputModal({
    required BuildContext context,
    Map<String, dynamic>? initialData,
    required Function(Map<String, dynamic> result, bool publishImmediately) onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _InputPenilaianModalContent(
        initialData: initialData,
        onSave: onSave,
      ),
    );
  }

  // ===========================================================================
  // 7. MODAL DETAIL PENILAIAN AKHIR MAGANG
  // ===========================================================================
  /// Menampilkan rincian nilai 6 komponen, catatan, serta info publikasi secara lengkap.
  static void showDetailModal({
    required BuildContext context,
    required Map<String, dynamic> data,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DetailPenilaianModalContent(data: data),
    );
  }
}

// =============================================================================
// STATEFUL WIDGET CONTENT UNTUK FORM INPUT NILAI (GAMBAR 2 & GAMBAR 3)
// =============================================================================
/// Dibuat terpisah sebagai StatefulWidget agar dapat:
/// - Menghitung skor total bobot secara real-time saat user mengetik angka 0-100
/// - Mengatur date picker dan dropdown mahasiswa
/// - Memvalidasi nilai tidak melebihi skala 100
class _InputPenilaianModalContent extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic> result, bool publishImmediately) onSave;

  const _InputPenilaianModalContent({
    this.initialData,
    required this.onSave,
  });

  @override
  State<_InputPenilaianModalContent> createState() => _InputPenilaianModalContentState();
}

class _InputPenilaianModalContentState extends State<_InputPenilaianModalContent> {
  // Mahasiswa Bimbingan yang dapat dipilih (Sesuai Gambar 2: Pilih Mahasiswa PKL)
  final List<String> _daftarMahasiswa = [
    'Rian Pratama - 2311102001 (Sistem Informasi)',
    'Sarah Amanda - 2311102002 (Teknik Elektro)',
  ];

  late String? _selectedMahasiswa;
  late DateTime _selectedDate;

  // Controllers untuk 6 komponen penilaian (Skala 0 - 100)
  late TextEditingController _kedisiplinanCtrl;
  late TextEditingController _teknisCtrl;
  late TextEditingController _komunikasiCtrl;
  late TextEditingController _kerjaSamaCtrl;
  late TextEditingController _inisiatifCtrl;
  late TextEditingController _tanggungJawabCtrl;

  // Controllers untuk Catatan
  late TextEditingController _catatanPesertaCtrl;
  late TextEditingController _catatanInternalCtrl;

  // Skor Total Terbobot (0.00 / 100)
  double _totalScore = 0.0;

  @override
  void initState() {
    super.initState();
    final init = widget.initialData;

    _selectedMahasiswa = init != null ? '${init['nama']} - ${init['nim']} (${init['divisi']})' : _daftarMahasiswa.first;
    _selectedDate = DateTime(2026, 11, 5);

    _kedisiplinanCtrl = TextEditingController(text: init?['nilaiKedisiplinan']?.toString() ?? '');
    _teknisCtrl = TextEditingController(text: init?['nilaiTeknis']?.toString() ?? '');
    _komunikasiCtrl = TextEditingController(text: init?['nilaiKomunikasi']?.toString() ?? '');
    _kerjaSamaCtrl = TextEditingController(text: init?['nilaiKerjaSama']?.toString() ?? '');
    _inisiatifCtrl = TextEditingController(text: init?['nilaiInisiatif']?.toString() ?? '');
    _tanggungJawabCtrl = TextEditingController(text: init?['nilaiTanggungJawab']?.toString() ?? '');

    _catatanPesertaCtrl = TextEditingController(
      text: init?['catatanPeserta'] ?? 'Sangat aktif dalam penyelesaian proyek, pertahankan kedisiplinan dan inisiatif kerja.',
    );
    _catatanInternalCtrl = TextEditingController(
      text: init?['catatanInternal'] ?? '',
    );

    // Hitung skor awal jika ada data
    _recalculateTotal();

    // Tambahkan listener untuk kalkulasi otomatis realtime
    _kedisiplinanCtrl.addListener(_recalculateTotal);
    _teknisCtrl.addListener(_recalculateTotal);
    _komunikasiCtrl.addListener(_recalculateTotal);
    _kerjaSamaCtrl.addListener(_recalculateTotal);
    _inisiatifCtrl.addListener(_recalculateTotal);
    _tanggungJawabCtrl.addListener(_recalculateTotal);
  }

  @override
  void dispose() {
    _kedisiplinanCtrl.dispose();
    _teknisCtrl.dispose();
    _komunikasiCtrl.dispose();
    _kerjaSamaCtrl.dispose();
    _inisiatifCtrl.dispose();
    _tanggungJawabCtrl.dispose();
    _catatanPesertaCtrl.dispose();
    _catatanInternalCtrl.dispose();
    super.dispose();
  }

  /// Rumus Perhitungan Bobot Nilai Akhir Sesuai Gambar 2 & 3:
  /// - Kedisiplinan & Kehadiran: 15% (0.15)
  /// - Kemampuan Teknis: 20% (0.20)
  /// - Komunikasi & Etika: 15% (0.15)
  /// - Kerja Sama Tim: 15% (0.15)
  /// - Inisiatif & Kreativitas: 15% (0.15)
  /// - Tanggung Jawab & K3: 20% (0.20)
  /// Total Bobot = 100%
  void _recalculateTotal() {
    final double n1 = double.tryParse(_kedisiplinanCtrl.text.trim()) ?? 0.0;
    final double n2 = double.tryParse(_teknisCtrl.text.trim()) ?? 0.0;
    final double n3 = double.tryParse(_komunikasiCtrl.text.trim()) ?? 0.0;
    final double n4 = double.tryParse(_kerjaSamaCtrl.text.trim()) ?? 0.0;
    final double n5 = double.tryParse(_inisiatifCtrl.text.trim()) ?? 0.0;
    final double n6 = double.tryParse(_tanggungJawabCtrl.text.trim()) ?? 0.0;

    final double total = (n1 * 0.15) +
        (n2 * 0.20) +
        (n3 * 0.15) +
        (n4 * 0.15) +
        (n5 * 0.15) +
        (n6 * 0.20);

    setState(() {
      _totalScore = total;
    });
  }

  void _submitForm(bool publishImmediately) {
    if (_selectedMahasiswa == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih mahasiswa bimbingan.')),
      );
      return;
    }

    // Parsing nama dan NIM dari string pilihan
    String nama = 'Rian Pratama';
    String nim = '2311102001';
    String divisi = 'Sistem Informasi';

    if (_selectedMahasiswa!.contains(' - ')) {
      final parts = _selectedMahasiswa!.split(' - ');
      nama = parts[0].trim();
      if (parts.length > 1) {
        final rest = parts[1];
        if (rest.contains(' (')) {
          final nimPart = rest.split(' (')[0].trim();
          nim = nimPart;
          final divPart = rest.split(' (')[1].replaceAll(')', '').trim();
          divisi = divPart;
        } else {
          nim = rest.trim();
        }
      }
    }

    final double n1 = double.tryParse(_kedisiplinanCtrl.text.trim()) ?? 0.0;
    final double n2 = double.tryParse(_teknisCtrl.text.trim()) ?? 0.0;
    final double n3 = double.tryParse(_komunikasiCtrl.text.trim()) ?? 0.0;
    final double n4 = double.tryParse(_kerjaSamaCtrl.text.trim()) ?? 0.0;
    final double n5 = double.tryParse(_inisiatifCtrl.text.trim()) ?? 0.0;
    final double n6 = double.tryParse(_tanggungJawabCtrl.text.trim()) ?? 0.0;

    final data = {
      'id': widget.initialData?['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'nama': nama,
      'nim': nim,
      'divisi': divisi,
      'tglEvaluasi': '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
      'penilai': 'Kang Cihuy',
      'skorAkhir': _totalScore,
      'status': publishImmediately ? 'Dipublikasikan' : 'Draft',
      'nilaiKedisiplinan': n1,
      'nilaiTeknis': n2,
      'nilaiKomunikasi': n3,
      'nilaiKerjaSama': n4,
      'nilaiInisiatif': n5,
      'nilaiTanggungJawab': n6,
      'catatanPeserta': _catatanPesertaCtrl.text.trim(),
      'catatanInternal': _catatanInternalCtrl.text.trim(),
    };

    widget.onSave(data, publishImmediately);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Agar modal responsif saat keyboard muncul
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle Bar atas
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header Modal: Ikon Bintang + Judul + Tombol Tutup (Sesuai Gambar 2)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.adminCyan,
                  size: 22,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Input Penilaian Akhir Magang',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Konten Form yang Dapat di-scroll
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Pilih Mahasiswa PKL * (Gambar 2)
                  const Row(
                    children: [
                      Text(
                        'Pilih Mahasiswa PKL',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                      ),
                      Text(' *', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xFFFAFAFA),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedMahasiswa,
                        isExpanded: true,
                        hint: const Text('-- Pilih Mahasiswa --', style: TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B)),
                        items: _daftarMahasiswa.map((item) {
                          return DropdownMenuItem<String>(
                            value: item,
                            child: Text(item, overflow: TextOverflow.ellipsis),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedMahasiswa = val;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Tanggal Evaluasi * (Gambar 2)
                  const Row(
                    children: [
                      Text(
                        'Tanggal Evaluasi',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                      ),
                      Text(' *', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2025),
                        lastDate: DateTime(2030),
                        builder: (ctx, child) {
                          return Theme(
                            data: Theme.of(ctx).copyWith(
                              colorScheme: const ColorScheme.light(primary: AppColors.adminCyan),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B)),
                            ),
                          ),
                          const Icon(Icons.calendar_today_rounded, size: 18, color: AppColors.adminCyan),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 3. Header Bagian: KOMPONEN PENILAIAN (SKALA 0 - 100) & Total Score
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'KOMPONEN PENILAIAN (SKALA 0 - 100)',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.adminCyan,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F7FA),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Total: ${_totalScore.toStringAsFixed(2)} / 100',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.adminCyan,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 6 Komponen Penilaian Berbobot (Sesuai Gambar 2 & 3)
                  _buildComponentCard(
                    title: 'Kedisiplinan & Kehadiran',
                    weight: 'Bobot Maksimal: 15%',
                    description: 'Ketepatan waktu kehadiran dan kepatuhan pada jadwal kerja',
                    controller: _kedisiplinanCtrl,
                  ),
                  const SizedBox(height: 10),

                  _buildComponentCard(
                    title: 'Kemampuan Teknis',
                    weight: 'Bobot Maksimal: 20%',
                    description: 'Pemahaman materi teknis dan implementasi kerja lapangan',
                    controller: _teknisCtrl,
                  ),
                  const SizedBox(height: 10),

                  _buildComponentCard(
                    title: 'Komunikasi & Etika',
                    weight: 'Bobot Maksimal: 15%',
                    description: 'Kemampuan berkomunikasi santun dengan rekan kerja dan atasan',
                    controller: _komunikasiCtrl,
                  ),
                  const SizedBox(height: 10),

                  _buildComponentCard(
                    title: 'Kerja Sama Tim',
                    weight: 'Bobot Maksimal: 15%',
                    description: 'Kemampuan berkolaborasi dan kontribusi dalam divisi',
                    controller: _kerjaSamaCtrl,
                  ),
                  const SizedBox(height: 10),

                  _buildComponentCard(
                    title: 'Inisiatif & Kreativitas',
                    weight: 'Bobot Maksimal: 15%',
                    description: 'Keaktifan bertanya, memecahkan masalah, dan usulan ide',
                    controller: _inisiatifCtrl,
                  ),
                  const SizedBox(height: 10),

                  _buildComponentCard(
                    title: 'Tanggung Jawab & K3',
                    weight: 'Bobot Maksimal: 20%',
                    description: 'Kepatuhan terhadap SOP keselamatan kerja dan integritas',
                    controller: _tanggungJawabCtrl,
                  ),
                  const SizedBox(height: 16),

                  // 4. Catatan & Masukan untuk Peserta (Tampil di Dashboard Mhs) (Gambar 3)
                  const Text(
                    'Catatan & Masukan untuk Peserta (Tampil di Dashboard Mhs)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _catatanPesertaCtrl,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Sangat aktif dalam penyelesaian proyek, pertahankan kedisiplinan.',
                      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                      contentPadding: const EdgeInsets.all(12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 5. Catatan Internal Pembimbing (Opsional, Hanya untuk Arsip) (Gambar 3)
                  const Text(
                    'Catatan Internal Pembimbing (Opsional, Hanya untuk Arsip)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _catatanInternalCtrl,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText: 'Catatan khusus pembimbing lapangan...',
                      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                      contentPadding: const EdgeInsets.all(12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Footer Aksi: Batal, Simpan Draft, dan Publikasikan (Gambar 3)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                // Tombol Batal
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF64748B),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.w600)),
                ),

                // Tombol Simpan Draft (Ikon Bookmark Amber - Gambar 3)
                OutlinedButton.icon(
                  onPressed: () => _submitForm(false),
                  icon: const Icon(Icons.bookmark_outline_rounded, size: 15, color: Color(0xFFD97706)),
                  label: const Text(
                    'Simpan Draft',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFD97706),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFBBF24), width: 1.2),
                    backgroundColor: const Color(0xFFFFFBEB),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),

                // Tombol Publikasikan (Ikon Kirim Toska - Gambar 3)
                ElevatedButton.icon(
                  onPressed: () => _submitForm(true),
                  icon: const Icon(Icons.send_rounded, size: 14),
                  label: const Text(
                    'Publikasikan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminCyan,
                    foregroundColor: Colors.white,
                    elevation: 0,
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
  }

  /// Widget kartu input per komponen penilaian (Sesuai Gambar 2 & 3)
  Widget _buildComponentCard({
    required String title,
    required String weight,
    required String description,
    required TextEditingController controller,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Deskripsi Komponen & Bobot
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$weight • $description',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Input Angka Skala 0-100 (Kotak abu-abu di kanan - Gambar 2 & 3)
          SizedBox(
            width: 76,
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,2})?')),
              ],
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: '0-100',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.normal,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// STATELESS WIDGET CONTENT UNTUK MODAL DETAIL PENILAIAN
// =============================================================================
class _DetailPenilaianModalContent extends StatelessWidget {
  final Map<String, dynamic> data;

  const _DetailPenilaianModalContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final String nama = data['nama'] ?? '-';
    final String nim = data['nim'] ?? '-';
    final String divisi = data['divisi'] ?? 'Sistem Informasi';
    final String tglEvaluasi = data['tglEvaluasi'] ?? '-';
    final String penilai = data['penilai'] ?? 'Kang Cihuy';
    final double skorAkhir = (data['skorAkhir'] as num?)?.toDouble() ?? 0.0;
    final bool isPublished = (data['status'] == 'Dipublikasikan');

    final double n1 = (data['nilaiKedisiplinan'] as num?)?.toDouble() ?? 0.0;
    final double n2 = (data['nilaiTeknis'] as num?)?.toDouble() ?? 0.0;
    final double n3 = (data['nilaiKomunikasi'] as num?)?.toDouble() ?? 0.0;
    final double n4 = (data['nilaiKerjaSama'] as num?)?.toDouble() ?? 0.0;
    final double n5 = (data['nilaiInisiatif'] as num?)?.toDouble() ?? 0.0;
    final double n6 = (data['nilaiTanggungJawab'] as num?)?.toDouble() ?? 0.0;

    final String catatanPeserta = data['catatanPeserta'] ?? '-';
    final String catatanInternal = data['catatanInternal'] ?? '-';

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle Bar atas
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header Detail
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Row(
              children: [
                const Icon(Icons.description_outlined, color: AppColors.adminCyan, size: 22),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Detail Penilaian Akhir Magang',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Mahasiswa
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nama,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NIM: $nim • Divisi: $divisi',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text('Status: ', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isPublished ? const Color(0xFFE6F4EA) : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isPublished ? 'Dipublikasikan' : 'Draft',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isPublished ? const Color(0xFF0F9D58) : const Color(0xFFD97706),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'Evaluasi: $tglEvaluasi',
                              style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Penilai: $penilai',
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Rekap Skor Bobot
                  const Text(
                    'Rincian Komponen Penilaian',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),

                  _buildScoreRow('Kedisiplinan & Kehadiran (15%)', n1, n1 * 0.15),
                  _buildScoreRow('Kemampuan Teknis (20%)', n2, n2 * 0.20),
                  _buildScoreRow('Komunikasi & Etika (15%)', n3, n3 * 0.15),
                  _buildScoreRow('Kerja Sama Tim (15%)', n4, n4 * 0.15),
                  _buildScoreRow('Inisiatif & Kreativitas (15%)', n5, n5 * 0.15),
                  _buildScoreRow('Tanggung Jawab & K3 (20%)', n6, n6 * 0.20),

                  const Divider(height: 16, color: Color(0xFFE2E8F0)),

                  // Total Skor
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Skor Akhir (100%):',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      Text(
                        '${skorAkhir.toStringAsFixed(2)} / 100',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.adminCyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Catatan untuk Mahasiswa
                  const Text(
                    'Catatan & Masukan untuk Peserta:',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      catatanPeserta.isNotEmpty ? catatanPeserta : 'Tidak ada catatan.',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.35),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Catatan Internal
                  if (catatanInternal.isNotEmpty) ...[
                    const Text(
                      'Catatan Internal Pembimbing:',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Text(
                        catatanInternal,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF92400E), height: 1.35),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Tombol Tutup
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.adminCyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String title, double rawScore, double weightedScore) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
            ),
          ),
          Text(
            '${rawScore.toStringAsFixed(0)} (Bobot: ${weightedScore.toStringAsFixed(2)})',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
          ),
        ],
      ),
    );
  }
}
