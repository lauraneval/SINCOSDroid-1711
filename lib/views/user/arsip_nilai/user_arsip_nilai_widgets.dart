import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: user_arsip_nilai_widgets.dart
/// FOLDER: lib/views/user/arsip_nilai/
/// DESKRIPSI:
/// Berisi kumpulan widget UI untuk menu "Arsip Nilai & Rekapitulasi Evaluasi"
/// Peserta Magang (Sesuai Gambar 6).
/// ============================================================================

class UserArsipNilaiWidgets {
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
              'Arsip Nilai & Rekapitulasi Evaluasi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 3),
            const Text(
              'Pantau hasil penilaian harian dan performa magang yang telah dipublikasikan oleh pembimbing lapangan.',
              style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. 3 KARTU SUMMARY ARSIP NILAI (SESUAI GAMBAR 6)
  // ===========================================================================
  static Widget buildSummaryCards({
    String rataRata = '-',
    String nilaiTertinggi = '-',
    int sesiPublikasi = 0,
  }) {
    return Row(
      children: [
        // 1. Rata-rata Nilai Keseluruhan (Purple)
        Expanded(
          child: _buildStatCard(
            icon: Icons.military_tech_rounded,
            iconBg: const Color(0xFF2E2238),
            iconColor: const Color(0xFFC084FC),
            title: 'Rata-rata Nilai Keseluruhan',
            value: rataRata,
          ),
        ),
        const SizedBox(width: 8),

        // 2. Nilai Tertinggi Dicapai (Lime)
        Expanded(
          child: _buildStatCard(
            icon: Icons.trending_up_rounded,
            iconBg: const Color(0xFF2E3820),
            iconColor: AppColors.userLimeAccent,
            title: 'Nilai Tertinggi Dicapai',
            value: nilaiTertinggi,
          ),
        ),
        const SizedBox(width: 8),

        // 3. Sesi Penilaian Dipublikasikan (Blue)
        Expanded(
          child: _buildStatCard(
            icon: Icons.verified_outlined,
            iconBg: const Color(0xFF1E2838),
            iconColor: const Color(0xFF60A5FA),
            title: 'Sesi Penilaian Dipublikasikan',
            value: '$sesiPublikasi',
          ),
        ),
      ],
    );
  }

  static Widget _buildStatCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(6)),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.userTextMuted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. EMPTY STATE NILAI BELUM DIPUBLIKASIKAN (SESUAI GAMBAR 6)
  // ===========================================================================
  static Widget buildEmptyState() {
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
          // Icon Bintang Garis Hijau Lime (Sesuai Gambar 6)
          const Icon(
            Icons.star_outline_rounded,
            size: 52,
            color: AppColors.userLimeAccent,
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Penilaian yang Dipublikasikan',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 4),
          const Text(
            'Nilai harian yang telah ditinjau dan dipublikasikan oleh pembimbing akan tampil secara otomatis di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. KARTU DETAIL EVALUASI (KETIKA TELAH DIPUBLIKASIKAN)
  // ===========================================================================
  static Widget buildEvaluasiCard({
    required Map<String, dynamic> data,
  }) {
    final double skorAkhir = (data['skorAkhir'] as num?)?.toDouble() ?? 88.50;
    final String predikat = data['predikat'] ?? 'Predikat A (Sangat Baik)';
    final String penilai = data['penilai'] ?? 'Kang Cihuy';
    final String tanggal = data['tanggal'] ?? '05 Nov 2026';
    final String catatan = data['catatan'] ?? 'Pekerjaan sangat baik, pertahankan dedikasi dan inisiatif kerja.';
    final List<Map<String, dynamic>> komponen = (data['komponen'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Skor Akhir Evaluasi', style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted)),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: skorAkhir.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent),
                          ),
                          const TextSpan(text: ' / 100', style: TextStyle(fontSize: 13, color: AppColors.userTextMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.userLimeAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  predikat,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.userCardBorder),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('Penilai: $penilai', style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              Text('Tanggal: $tanggal', style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
            ],
          ),
          const SizedBox(height: 14),

          // Rincian 6 Komponen Nilai
          if (komponen.isNotEmpty) ...[
            const Text(
              'Rincian Komponen Penilaian Berbobot:',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 8),
            ...komponen.map((k) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${k['nama']} (${k['bobot']}%)',
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFFCBD5E1)),
                        ),
                      ),
                      Text(
                        '${k['nilai']}',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 10),
          ],

          // Catatan Pembimbing
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF2C2818),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.chat_bubble_outline_rounded, size: 14, color: Color(0xFFFBBF24)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Catatan: $catatan',
                    style: const TextStyle(fontSize: 11, color: Color(0xFFFDE68A), height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
