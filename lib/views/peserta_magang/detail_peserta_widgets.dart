import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class DetailPesertaWidgets {
  // 1. Kartu Ringkasan Profil Mahasiswa
  static Widget buildProfileCard(Map<String, dynamic> peserta) {
    final nama = peserta['nama'] ?? 'Peserta';
    final initial = nama.isNotEmpty ? nama[0].toUpperCase() : 'M';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.adminCyan,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            nama,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'NIM: ${peserta['nim'] ?? '-'}',
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 10),

          // Badge Status Pelaksanaan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.activeGreenBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              peserta['status'] ?? 'Sedang Magang',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.activeGreen,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 14),

          // Detail Kampus & Divisi
          _buildInfoRow('Asal Kampus / Sekolah:', peserta['kampus'] ?? '-'),
          const SizedBox(height: 8),
          _buildInfoRow('Program Studi / Jurusan:', peserta['prodi'] ?? '-'),
          const SizedBox(height: 8),
          _buildInfoRow(
            'Divisi Magang Terakhir:',
            peserta['divisi'] ?? '-',
            valueColor: AppColors.adminCyan,
            isBold: true,
          ),
        ],
      ),
    );
  }

  // 2. Kartu Informasi Kontak & Pribadi
  static Widget buildContactInfoCard(Map<String, dynamic> peserta) {
    return _buildSectionCard(
      icon: Icons.contact_phone_outlined,
      title: 'Informasi Kontak & Pribadi',
      children: [
        _buildInfoRow('Nama Lengkap', peserta['nama'] ?? '-'),
        const SizedBox(height: 8),
        _buildInfoRow('Jenis Kelamin', peserta['jenisKelamin'] ?? 'Perempuan'),
        const SizedBox(height: 8),
        _buildInfoRow('Alamat Email', peserta['email'] ?? 'siti.nurhaliza@pltu.com'),
        const SizedBox(height: 8),
        _buildInfoRow('No. Telepon / WhatsApp', peserta['noHp'] ?? '081234567802'),
        const SizedBox(height: 8),
        _buildInfoRow(
          'Kontak Darurat (Wali)',
          '${peserta['kontakDarurat'] ?? 'Ibu Sri Wahyuni (Orang Tua)'}\nTelp: ${peserta['noHpDarurat'] ?? '081298765002'}',
        ),
      ],
    );
  }

  // 3. Kartu Penempatan & Pembimbing Lapangan
  static Widget buildPlacementCard(Map<String, dynamic> peserta) {
    final pembimbing = peserta['pembimbing'] ?? 'Budi Santoso, S.T.';
    final nip = peserta['nipPembimbing'] ?? 'budisantoso';
    final emailPembimbing = peserta['emailPembimbing'] ?? 'budi.santoso@pltu.com';

    return _buildSectionCard(
      icon: Icons.business_center_outlined,
      title: 'Penempatan & Pembimbing Lapangan',
      children: [
        _buildInfoRow('Divisi Penempatan', peserta['divisi'] ?? 'SDM & Umum', valueColor: AppColors.adminCyan, isBold: true),
        const SizedBox(height: 10),
        _buildInfoRow(
          'Pembimbing Lapangan',
          nip == '-' ? pembimbing : '$pembimbing\nNIP: $nip • $emailPembimbing',
        ),
        const SizedBox(height: 10),
        _buildInfoRow(
          'Periode Pelaksanaan',
          '${peserta['periode'] ?? '01 October 2026 s/d 31 January 2027'}\nTotal Durasi: ${peserta['durasi'] ?? '123 Hari'}',
        ),
      ],
    );
  }

  // 4. Kartu Akun Portal Peserta
  static Widget buildPortalAccountCard({
    required Map<String, dynamic> peserta,
    required TextEditingController passwordCtrl,
    required VoidCallback onResetPassword,
  }) {
    return _buildSectionCard(
      icon: Icons.vpn_key_outlined,
      title: 'Akun Portal Peserta',
      children: [
        // Status Akun Hijau
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.activeGreenBg.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.activeGreen.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle, size: 14, color: AppColors.activeGreen),
                  const SizedBox(width: 5),
                  const Text(
                    'AKUN AKTIF',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.activeGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('Username: ${peserta['nim'] ?? '2311102002'}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 2),
              Text('Email: ${peserta['email'] ?? 'siti.nurhaliza@pltu.com'}', style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text('Role: ', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Peserta',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentAmberText),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Kolom Reset Password
        const Text(
          'Ganti / Reset Password:',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: passwordCtrl,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onResetPassword,
            icon: const Icon(Icons.restart_alt, size: 16, color: AppColors.adminCyan),
            label: const Text('Reset Password', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.adminCyan)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 10),
              side: const BorderSide(color: AppColors.adminCyan),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ],
    );
  }

  // 5. Kartu Berkas Dokumen Persyaratan
  /// Berkas dari API; tersedia = dapat diketuk untuk dibuka ([onOpen]).
  static Widget buildDocumentsCard({String? cvUrl, String? proposalUrl, String? suratUrl, void Function(String url)? onOpen}) {
    Widget tile(IconData icon, String nama, String? url) => InkWell(
          onTap: url == null || onOpen == null ? null : () => onOpen(url),
          borderRadius: BorderRadius.circular(8),
          child: _buildDocumentTile(icon, url == null ? '$nama Tidak Tersedia' : '$nama • ketuk untuk membuka'),
        );
    return _buildSectionCard(
      icon: Icons.folder_outlined,
      title: 'Berkas Dokumen Persyaratan',
      children: [
        tile(Icons.description_outlined, 'CV', cvUrl),
        const SizedBox(height: 8),
        tile(Icons.assignment_outlined, 'Proposal', proposalUrl),
        const SizedBox(height: 8),
        tile(Icons.mail_outline, 'Surat Pengantar', suratUrl),
      ],
    );
  }

  // Helper Pembungkus Card Seksi
  static Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.adminCyan),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  // Helper Baris Info Key-Value
  static Widget _buildInfoRow(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? AppColors.textDark,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  // Helper Tombol Berkas Dokumen
  static Widget _buildDocumentTile(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textGrey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
          ),
        ],
      ),
    );
  }
}

