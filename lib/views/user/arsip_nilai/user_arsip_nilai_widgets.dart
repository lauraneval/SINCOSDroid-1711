import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../utils/formatters.dart';

/// Widgets for the evaluation archive page.

class UserArsipNilaiWidgets {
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
              'Arsip Nilai & Rekapitulasi Evaluasi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Pantau hasil nilai keseluruhan berdasarkan kontrak magang dan evaluasi performa yang telah dipublikasikan.',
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

  static Widget buildSummaryCards({
    String skorAkhir = '-',
    String predikat = '-',
    String statusMagang = '-',
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.military_tech_rounded,
            iconBg: const Color(0xFFF3E8FF),
            iconColor: const Color(0xFF9333EA),
            title: 'Skor Akhir Magang',
            value: skorAkhir,
          ),
        ),
        const SizedBox(width: 8),

        Expanded(
          child: _buildStatCard(
            icon: Icons.trending_up_rounded,
            iconBg: const Color(0xFFE6F4EA),
            iconColor: AppColors.userLimeAccent,
            title: 'Predikat Kelulusan',
            value: predikat,
          ),
        ),
        const SizedBox(width: 8),

        Expanded(
          child: _buildStatCard(
            icon: Icons.verified_outlined,
            iconBg: const Color(0xFFE0F2FE),
            iconColor: const Color(0xFF2563EB),
            title: 'Status Mahasiswa',
            value: statusMagang,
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
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextMuted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
        ],
      ),
    );
  }

  /// Alumni whose certificate has not been issued by an admin yet.
  static Widget buildSertifikatMenungguCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: const Row(
        children: [
          Icon(Icons.hourglass_top_rounded, color: Color(0xFFB45309), size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Sertifikat magang sedang diproses admin. Anda akan menerima notifikasi & email saat sertifikat diterbitkan.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF92400E),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Internship certificate card: number, issue date and PDF download.
  static Widget buildSertifikatCard({
    required Map<String, dynamic> data,
    required VoidCallback onUnduh,
  }) {
    final nomor = data['nomor'] as String?;
    final tanggal = DateTime.tryParse(data['tanggal_terbit'] as String? ?? '');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: Color(0xFF047857),
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sertifikat Magang Telah Terbit',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF065F46),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (nomor != null) 'No. $nomor',
                    if (tanggal != null) Fmt.tanggalPendek(tanggal),
                  ].join(' • '),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF047857),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onUnduh,
            icon: const Icon(Icons.download_rounded, size: 16),
            label: const Text(
              'Unduh',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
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
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.star_outline_rounded,
            size: 52,
            color: AppColors.userLimeAccent,
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Penilaian yang Dipublikasikan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Penilaian akhir magang yang telah diterbitkan oleh pembimbing akan tampil secara otomatis di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.userTextMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildEvaluasiCard({required Evaluasi data}) {
    final double skorAkhir = data.totalNilai;
    final String predikat = 'Predikat ${data.grade} (${data.predikatTeks})';
    final String penilai = data.evaluator?.nama ?? '-';
    final String tanggal = data.tanggal != null
        ? Fmt.tanggalPendek(data.tanggal!)
        : '-';
    final String catatan = (data.catatan ?? '').isNotEmpty
        ? data.catatan!
        : '-';
    final komponen = data.detail
        .map(
          (d) => {
            'nama': d.kriteria,
            'bobot': d.bobot ?? '-',
            'nilai': Fmt.skor(d.nilai),
          },
        )
        .toList();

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
                    const Text(
                      'Nilai Akhir Magang',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.userTextMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: Fmt.skor(skorAkhir),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.userLimeAccent,
                            ),
                          ),
                          const TextSpan(
                            text: ' / 100',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.userTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.userLimeAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  predikat,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userLimeAccent,
                  ),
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
                child: Text(
                  'Penilai: $penilai',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.userTextMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Tanggal: $tanggal',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.userTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (komponen.isNotEmpty) ...[
            const Text(
              'Rincian Komponen Penilaian Berbobot:',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 8),
            ...komponen.map(
              (k) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${k['nama']} (${k['bobot']}%)',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                    Text(
                      '${k['nilai']}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userLimeAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 14,
                  color: Color(0xFFD97706),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Catatan: $catatan',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF92400E),
                      height: 1.3,
                    ),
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
