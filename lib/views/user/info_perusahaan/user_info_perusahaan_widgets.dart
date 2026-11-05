import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: user_info_perusahaan_widgets.dart
/// FOLDER: lib/views/user/info_perusahaan/
/// DESKRIPSI:
/// Berisi kumpulan widget UI untuk menu "Informasi Perusahaan & Panduan Magang"
/// Peserta Magang (Sesuai Gambar 1, Gambar 2, dan Gambar 3).
/// ============================================================================

class UserInfoPerusahaanWidgets {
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
              'Informasi Perusahaan & Panduan Magang',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 3),
            const Text(
              'Panduan lengkap profil perusahaan, tata tertib operasional, jam kerja, kontak penting, dan dokumen PLTU Adipala.',
              style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. KARTU PROFIL PERUSAHAAN (SESUAI GAMBAR 1 - KIRI)
  // ===========================================================================
  static Widget buildProfilPerusahaanCard() {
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
              Icon(Icons.factory_rounded, color: AppColors.userLimeAccent, size: 18),
              SizedBox(width: 8),
              Text(
                'Profil Perusahaan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Logo PLN Box & Nama Perusahaan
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
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                  child: Image.asset('assets/logo-pln.png', height: 24, fit: BoxFit.contain),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'KETENAGALISTRIKAN & ENERGI TERBARUKAN',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent, letterSpacing: 0.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Unit Bisnis Pembangkitan Jawa Tengah 2 Adipala mengoperasikan PLTU berbahan bakar batubara berkapasitas 1 x 660 MW dengan teknologi Supercritical yang andal dan ramah lingkungan.',
            style: TextStyle(fontSize: 11.5, color: Color(0xFFCBD5E1), height: 1.4),
          ),
          const SizedBox(height: 14),

          // Detail Kontak & Lokasi
          _buildInfoDetailRow(Icons.location_on_outlined, 'Jl. Laut, Desa Bunton, Kecamatan Adipala, Kabupaten Cilacap, Jawa Tengah 53271'),
          const SizedBox(height: 8),
          _buildInfoDetailRow(Icons.phone_outlined, '(0282) 555-PLTU'),
          const SizedBox(height: 8),
          _buildInfoDetailRow(Icons.email_outlined, 'sdm.adipala@indonesiapower.co.id'),
          const SizedBox(height: 8),
          _buildInfoDetailRow(Icons.language_rounded, 'https://plnindonesiapower.co.id'),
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
            style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted, height: 1.3),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 3. KARTU PENEMPATAN & JADWAL MAGANG (SESUAI GAMBAR 1 - KANAN)
  // ===========================================================================
  static Widget buildPenempatanJadwalCard({
    required String divisi,
    required String pembimbing,
    required String tglMulai,
    required String tglSelesai,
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
              Icon(Icons.person_pin_rounded, color: AppColors.userLimeAccent, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Penempatan & Jadwal Magang',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4 Grid Box Penempatan
          Row(
            children: [
              Expanded(child: _buildMiniDataBox('DIVISI PENEMPATAN', divisi)),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniDataBox('PEMBIMBING LAPANGAN', pembimbing)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildMiniDataBox('TANGGAL MULAI MAGANG', tglMulai)),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniDataBox('TANGGAL SELESAI MAGANG', tglSelesai)),
            ],
          ),
          const SizedBox(height: 14),

          // Jadwal Kerja Operasional
          const Text(
            'Jadwal Kerja Operasional:',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 8),
          _buildJadwalItem('Hari Kerja', 'Senin - Jumat'),
          _buildJadwalItem('Jam Masuk', '08:00 WIB (Toleransi keterlambatan presensi 08:15 WIB)'),
          _buildJadwalItem('Jam Pulang', '16:00 WIB'),
          _buildJadwalItem('Istirahat', '12:00 - 13:00 WIB (Jumat: 11:30 - 13:00)'),
          const SizedBox(height: 14),

          // Tombol "Buka Halaman Presensi" (Gambar 1)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onBukaPresensi,
              icon: const Icon(Icons.location_on_rounded, size: 15),
              label: const Text('Buka Halaman Presensi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.userLimeAccent,
                foregroundColor: const Color(0xFF181B20),
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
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
            decoration: const BoxDecoration(color: AppColors.userLimeAccent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$label: ', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                  TextSpan(text: value, style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. KARTU TATA TERTIB MAGANG (SESUAI GAMBAR 2 - KIRI)
  // ===========================================================================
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
              Icon(Icons.gavel_rounded, color: AppColors.userLimeAccent, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tata Tertib Magang',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _buildRuleItem(
            title: 'Pakaian Rapi',
            desc: 'Memakai kemeja berkerah rapi, celana/rok bahan gelap, dan sepatu tertutup. Dilarang memakai kaos oblong atau sandal.',
          ),
          _buildRuleItem(
            title: 'Identitas PKL',
            desc: 'Wajib mengalungkan ID Card resmi selama berada di kawasan perkantoran dan pembangkit.',
          ),
          _buildRuleItem(
            title: 'Kerahasiaan Data',
            desc: 'Menjaga kerahasiaan dokumen teknis, blueprint instalasi, dan kredensial jaringan PLTU Adipala.',
          ),
          _buildRuleItem(
            title: 'Perangkat & Internet',
            desc: 'Menggunakan akses internet dan laptop kantor hanya untuk kegiatan riset dan tugas magang resmi.',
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
          const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF10B981)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 5. KARTU PROSEDUR KESELAMATAN KERJA (K3) (SESUAI GAMBAR 2 - KANAN)
  // ===========================================================================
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
              Icon(Icons.health_and_safety_rounded, color: Color(0xFFFBBF24), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Prosedur Keselamatan Kerja (K3)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _buildHazardItem(
            title: 'Alat Pelindung Diri (APD)',
            desc: 'Memakai helm safety, kacamata pengaman, dan safety shoes saat inspeksi ke area boiler / turbin.',
          ),
          _buildHazardItem(
            title: 'Patuhi Rambu Bahaya',
            desc: 'Perhatikan tanda bahaya tegangan tinggi (HV), area bising (ear protection), dan jalur evakuasi darurat.',
          ),
          _buildHazardItem(
            title: 'Dampingan Pembimbing',
            desc: 'Dilarang memasuki area confined space atau mengoperasikan tuas instrumen tanpa pendampingan teknisi resmi.',
          ),
          _buildHazardItem(
            title: 'Tanggap Darurat',
            desc: 'Jika mendengar sirine bahaya, segera berkumpul di Assembly Point terdekat secara tenang dan tertib.',
          ),
        ],
      ),
    );
  }

  static Widget _buildHazardItem({required String title, required String desc}) {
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
          const Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFFBBF24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 6. KARTU KONTAK PENTING & UNDUHAN DOKUMEN (SESUAI GAMBAR 3)
  // ===========================================================================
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
              Icon(Icons.contacts_rounded, color: AppColors.userLimeAccent, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kontak Penting & Dokumen Panduan',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Kontak Cepat Internal (Gambar 3 - Kiri)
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
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
                const SizedBox(height: 8),
                _buildKontakInternalItem('Pos Keamanan Utama', '(0282) 555-111'),
                const Divider(height: 14, color: AppColors.userCardBorder),
                _buildKontakInternalItem('Tanggap Darurat & Medis K3', '(0282) 555-911'),
                const Divider(height: 14, color: AppColors.userCardBorder),
                _buildKontakInternalItem('Helpdesk Sistem Informasi', 'Ext. 101'),
                const Divider(height: 14, color: AppColors.userCardBorder),
                _buildKontakInternalItem('Bagian SDM & Kepegawaian', 'sdm.adipala@indonesiapower.co.id'),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Unduhan Dokumen Magang (Gambar 3 - Kanan)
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
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
                const SizedBox(height: 8),
                _buildDocDownloadButton(
                  icon: Icons.picture_as_pdf_rounded,
                  iconColor: const Color(0xFFEF4444),
                  filename: 'Buku Panduan Pelaksanaan PKL.pdf',
                  onTap: () => onUnduhDokumen('Buku Panduan Pelaksanaan PKL.pdf'),
                ),
                const SizedBox(height: 8),
                _buildDocDownloadButton(
                  icon: Icons.description_rounded,
                  iconColor: const Color(0xFF60A5FA),
                  filename: 'Form Orientasi & Komitmen K3.pdf',
                  onTap: () => onUnduhDokumen('Form Orientasi & Komitmen K3.pdf'),
                ),
                const SizedBox(height: 8),
                _buildDocDownloadButton(
                  icon: Icons.article_rounded,
                  iconColor: const Color(0xFF38BDF8),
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
        Text(title, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
        const SizedBox(height: 1),
        Text(phoneOrEmail, style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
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
                style: const TextStyle(fontSize: 11.5, color: AppColors.userTextWhite),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.download_rounded, size: 16, color: AppColors.userLimeAccent),
          ],
        ),
      ),
    );
  }
}
