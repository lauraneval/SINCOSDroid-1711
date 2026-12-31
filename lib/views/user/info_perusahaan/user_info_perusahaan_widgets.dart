import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../utils/formatters.dart';
import '../user_common.dart';

/// Widgets for the company information page.

class UserInfoPerusahaanWidgets {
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
              'Informasi Perusahaan & Panduan Magang',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Panduan lengkap profil perusahaan, tata tertib operasional, jam kerja, kontak penting, dan dokumen PLTU Adipala.',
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

  static Widget buildProfilPerusahaanCard({
    required InfoPerusahaan info,
    BuildContext? context,
  }) {
    final sosmed = <(IconData, String, String)>[
      if ((info.instagram ?? '').isNotEmpty)
        (Icons.camera_alt_outlined, 'Instagram', info.instagram!),
      if ((info.youtube ?? '').isNotEmpty)
        (Icons.smart_display_outlined, 'YouTube', info.youtube!),
      if ((info.facebook ?? '').isNotEmpty)
        (Icons.facebook_rounded, 'Facebook', info.facebook!),
    ];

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
          const Row(
            children: [
              Icon(
                Icons.factory_rounded,
                color: AppColors.userLimeAccent,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Profil Perusahaan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.userTextWhite,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.userCardBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset(
                    'assets/logo-pln.png',
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.kantor.nama,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        (info.industri ?? 'Ketenagalistrikan & Energi')
                            .toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userLimeAccent,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Text(
            info.deskripsi ??
                'Informasi deskripsi perusahaan belum tersedia dalam sistem.',
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF475569),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),

          _buildInfoDetailRow(
            Icons.location_on_outlined,
            info.alamat ?? 'Alamat belum diatur',
          ),
          const SizedBox(height: 8),
          _buildInfoDetailRow(Icons.phone_outlined, info.telepon ?? '-'),
          const SizedBox(height: 8),
          _buildInfoDetailRow(Icons.email_outlined, info.email ?? '-'),
          const SizedBox(height: 8),
          _buildInfoDetailRow(
            Icons.language_rounded,
            info.website ?? 'Website belum tersedia',
          ),
          if (sosmed.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (ikon, label, url) in sosmed)
                  ActionChip(
                    avatar: Icon(
                      ikon,
                      size: 16,
                      color: AppColors.userLimeAccent,
                    ),
                    label: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: AppColors.userCardSubtle,
                    side: const BorderSide(color: AppColors.userCardBorder),
                    onPressed: context == null
                        ? null
                        : () => UserUi.bukaUrl(context, url),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static Widget buildInformasiCard({
    required BuildContext context,
    required List<Informasi> informasi,
  }) {
    IconData ikon(String kategori) => switch (kategori) {
      'announcement' => Icons.campaign_outlined,
      'work_rule' => Icons.rule_rounded,
      'safety' => Icons.health_and_safety_outlined,
      'contact' => Icons.contact_phone_outlined,
      'document' => Icons.description_outlined,
      _ => Icons.info_outline_rounded,
    };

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
          const Row(
            children: [
              Icon(
                Icons.campaign_rounded,
                color: AppColors.userLimeAccent,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Pengumuman & Informasi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.userTextWhite,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (informasi.isEmpty)
            UserUi.kosong('Belum ada informasi yang diterbitkan.'),
          for (final info in informasi)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.userCardSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.userCardBorder),
              ),
              child: Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                  leading: Icon(
                    ikon(info.kategori),
                    color: AppColors.userLimeAccent,
                    size: 18,
                  ),
                  iconColor: AppColors.userLimeAccent,
                  collapsedIconColor: AppColors.userTextMuted,
                  title: Text(
                    info.judul,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  subtitle: Text(
                    '${info.kategoriLabel}${info.terbitAt != null ? ' · ${Fmt.tanggalPendek(Fmt.wib(info.terbitAt!))}' : ''}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            info.konten,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF475569),
                              height: 1.45,
                            ),
                          ),
                          if (info.lampiranUrl != null)
                            TextButton.icon(
                              onPressed: () =>
                                  UserUi.bukaUrl(context, info.lampiranUrl!),
                              icon: const Icon(
                                Icons.download_rounded,
                                size: 15,
                              ),
                              label: const Text(
                                'Unduh lampiran',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.userLimeAccent,
                                padding: EdgeInsets.zero,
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
    );
  }

  static Widget _buildInfoDetailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.userLimeAccent),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.userTextMuted,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  static Widget buildPenempatanJadwalCard({
    required String divisi,
    required String pembimbing,
    required String tglMulai,
    required String tglSelesai,
    required KonfigurasiKantor kantor,
    required VoidCallback onBukaPresensi,
  }) {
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
          const Row(
            children: [
              Icon(
                Icons.person_pin_rounded,
                color: AppColors.userLimeAccent,
                size: 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Penempatan & Jadwal Magang',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(child: _buildMiniDataBox('DIVISI PENEMPATAN', divisi)),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniDataBox('PEMBIMBING LAPANGAN', pembimbing),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMiniDataBox('TANGGAL MULAI MAGANG', tglMulai),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMiniDataBox('TANGGAL SELESAI MAGANG', tglSelesai),
              ),
            ],
          ),
          const SizedBox(height: 14),

          const Text(
            'Jadwal Kerja Operasional:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 8),
          _buildJadwalItem(
            'Hari Kerja',
            kantor.hariKerja.replaceAll(',', ', '),
          ),
          _buildJadwalItem(
            'Jam Masuk',
            '${kantor.jamMulai} WIB (Toleransi keterlambatan presensi ${kantor.batasTerlambat} WIB)',
          ),
          _buildJadwalItem('Jam Pulang', '${kantor.jamSelesai} WIB'),
          _buildJadwalItem(
            'Istirahat',
            '12:00 - 13:00 WIB (Jumat: 11:30 - 13:00)',
          ),
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onBukaPresensi,
              icon: const Icon(Icons.location_on_rounded, size: 15),
              label: const Text(
                'Buka Halaman Presensi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.userLimeAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildMiniDataBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.userCardSubtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextMuted,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildJadwalItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.userLimeAccent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.userTextMuted,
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

  static Widget buildTataTertibCard() {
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
          const Row(
            children: [
              Icon(
                Icons.gavel_rounded,
                color: AppColors.userLimeAccent,
                size: 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tata Tertib Magang',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _buildRuleItem(
            title: 'Pakaian Rapi',
            desc:
                'Memakai kemeja berkerah rapi, celana/rok bahan gelap, dan sepatu tertutup. Dilarang memakai kaos oblong atau sandal.',
          ),
          _buildRuleItem(
            title: 'Identitas PKL',
            desc:
                'Wajib mengalungkan ID Card resmi selama berada di kawasan perkantoran dan pembangkit.',
          ),
          _buildRuleItem(
            title: 'Kerahasiaan Data',
            desc:
                'Menjaga kerahasiaan dokumen teknis, blueprint instalasi, dan kredensial jaringan PLTU Adipala.',
          ),
          _buildRuleItem(
            title: 'Perangkat & Internet',
            desc:
                'Menggunakan akses internet dan laptop kantor hanya untuk kegiatan riset dan tugas magang resmi.',
          ),
        ],
      ),
    );
  }

  static Widget _buildRuleItem({required String title, required String desc}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.userCardSubtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: Color(0xFF10B981),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.userTextMuted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildK3ProcedureCard() {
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
          const Row(
            children: [
              Icon(
                Icons.health_and_safety_rounded,
                color: Color(0xFFD97706),
                size: 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Prosedur Keselamatan Kerja (K3)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _buildHazardItem(
            title: 'Alat Pelindung Diri (APD)',
            desc:
                'Memakai helm safety, kacamata pengaman, dan safety shoes saat inspeksi ke area boiler / turbin.',
          ),
          _buildHazardItem(
            title: 'Patuhi Rambu Bahaya',
            desc:
                'Perhatikan tanda bahaya tegangan tinggi (HV), area bising (ear protection), dan jalur evakuasi darurat.',
          ),
          _buildHazardItem(
            title: 'Dampingan Pembimbing',
            desc:
                'Dilarang memasuki area confined space atau mengoperasikan tuas instrumen tanpa pendampingan teknisi resmi.',
          ),
          _buildHazardItem(
            title: 'Tanggap Darurat',
            desc:
                'Jika mendengar sirine bahaya, segera berkumpul di Assembly Point terdekat secara tenang dan tertib.',
          ),
        ],
      ),
    );
  }

  static Widget _buildHazardItem({
    required String title,
    required String desc,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.userCardSubtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: Color(0xFFD97706),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.userTextMuted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildKontakDokumenCard({
    required Function(String filename) onUnduhDokumen,
  }) {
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
          const Row(
            children: [
              Icon(
                Icons.contacts_rounded,
                color: AppColors.userLimeAccent,
                size: 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kontak Penting & Dokumen Panduan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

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
                const Text(
                  'Kontak Cepat Internal',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 8),
                _buildKontakInternalItem(
                  'Pos Keamanan Utama',
                  '(0282) 555-111',
                ),
                const Divider(height: 14, color: AppColors.userCardBorder),
                _buildKontakInternalItem(
                  'Tanggap Darurat & Medis K3',
                  '(0282) 555-911',
                ),
                const Divider(height: 14, color: AppColors.userCardBorder),
                _buildKontakInternalItem(
                  'Helpdesk Sistem Informasi',
                  'Ext. 101',
                ),
                const Divider(height: 14, color: AppColors.userCardBorder),
                _buildKontakInternalItem(
                  'Bagian SDM & Kepegawaian',
                  'sdm.adipala@indonesiapower.co.id',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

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
                const Text(
                  'Unduhan Dokumen Magang',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
                const SizedBox(height: 8),
                _buildDocDownloadButton(
                  icon: Icons.picture_as_pdf_rounded,
                  iconColor: const Color(0xFFEF4444),
                  filename: 'Buku Panduan Pelaksanaan PKL.pdf',
                  onTap: () =>
                      onUnduhDokumen('Buku Panduan Pelaksanaan PKL.pdf'),
                ),
                const SizedBox(height: 8),
                _buildDocDownloadButton(
                  icon: Icons.description_rounded,
                  iconColor: const Color(0xFF2563EB),
                  filename: 'Form Orientasi & Komitmen K3.pdf',
                  onTap: () =>
                      onUnduhDokumen('Form Orientasi & Komitmen K3.pdf'),
                ),
                const SizedBox(height: 8),
                _buildDocDownloadButton(
                  icon: Icons.article_rounded,
                  iconColor: const Color(0xFF0284C7),
                  filename: 'Format Laporan Akhir PKL.docx',
                  onTap: () => onUnduhDokumen('Format Laporan Akhir PKL.docx'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildKontakInternalItem(String title, String phoneOrEmail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: AppColors.userTextWhite,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          phoneOrEmail,
          style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted),
        ),
      ],
    );
  }

  static Widget _buildDocDownloadButton({
    required IconData icon,
    required Color iconColor,
    required String filename,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.userCardBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.userCardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                filename,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.userTextWhite,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(
              Icons.download_rounded,
              size: 16,
              color: AppColors.userLimeAccent,
            ),
          ],
        ),
      ),
    );
  }
}
