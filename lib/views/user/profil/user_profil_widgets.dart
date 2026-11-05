import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: user_profil_widgets.dart
/// FOLDER: lib/views/user/profil/
/// DESKRIPSI:
/// Berisi widget UI untuk menu "Profil Saya & Data Penempatan" Peserta Magang
/// (Sesuai Gambar 4).
/// ============================================================================

class UserProfilWidgets {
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
              'Profil Saya & Data Penempatan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 3),
            const Text(
              'Informasi identitas peserta magang, riwayat penempatan divisi, dan kontak darurat resmi.',
              style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. KARTU IDENTITAS PESERTA MAGANG (SESUAI GAMBAR 4 - KIRI)
  // ===========================================================================
  static Widget buildIdentitasPesertaCard({
    required String nama,
    required String nim,
    required String kampus,
    required String prodi,
    required String email,
    required String phone,
    String jenisKelamin = 'Laki-laki',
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
              Icon(Icons.badge_rounded, color: AppColors.userLimeAccent, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Identitas Peserta Magang',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Avatar & Nama & NIM & Badge Status
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFF2E3820),
                child: Text(
                  nama.isNotEmpty ? nama[0].toUpperCase() : 'R',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NIM: $nim',
                      style: const TextStyle(fontSize: 12, color: AppColors.userTextMuted),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0x2610B981),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0x4D10B981)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF10B981)),
                          SizedBox(width: 4),
                          Text(
                            'Aktif Magang',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.userCardBorder),
          const SizedBox(height: 12),

          // Detail Baris Informasi (Gambar 4)
          _buildInfoRow('Asal Kampus / Universitas:', kampus),
          const SizedBox(height: 8),
          _buildInfoRow('Program Studi / Jurusan:', prodi),
          const SizedBox(height: 8),
          _buildInfoRow('Jenis Kelamin:', jenisKelamin),
          const SizedBox(height: 8),
          _buildInfoRow('Alamat Email:', email),
          const SizedBox(height: 8),
          _buildInfoRow('Nomor WhatsApp:', phone),
        ],
      ),
    );
  }

  static Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.userTextMuted),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Text(
            value,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 3. KARTU KONTAK & KONTAK DARURAT (SESUAI GAMBAR 4 - KANAN)
  // ===========================================================================
  static Widget buildKontakDaruratCard({
    required TextEditingController phoneCtrl,
    required TextEditingController daruratNamaCtrl,
    required TextEditingController daruratPhoneCtrl,
    required VoidCallback onSimpan,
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
              Icon(Icons.phone_in_talk_rounded, color: AppColors.userLimeAccent, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kontak & Kontak Darurat',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 1. Nomor Telepon / WhatsApp Saya *
          const Text(
            'Nomor Telepon / WhatsApp Saya *',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 4),
          _buildInputField(controller: phoneCtrl, hint: '081234567801'),
          const SizedBox(height: 12),

          // 2. Nama Kontak Darurat (Orang Tua / Wali) *
          const Text(
            'Nama Kontak Darurat (Orang Tua / Wali) *',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 4),
          _buildInputField(controller: daruratNamaCtrl, hint: 'Bapak Joko Pratama (Orang Tua)'),
          const SizedBox(height: 12),

          // 3. Nomor Telepon Kontak Darurat *
          const Text(
            'Nomor Telepon Kontak Darurat *',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 4),
          _buildInputField(controller: daruratPhoneCtrl, hint: '081298765001'),
          const SizedBox(height: 6),
          const Text(
            'Nomor ini akan dihubungi pihak perusahaan dalam kondisi mendesak atau darurat.',
            style: TextStyle(fontSize: 10.5, color: AppColors.userTextMuted),
          ),
          const SizedBox(height: 16),

          // Tombol "Simpan Perubahan Kontak" (Gambar 4)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSimpan,
              icon: const Icon(Icons.save_rounded, size: 16),
              label: const Text('Simpan Perubahan Kontak', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.userLimeAccent,
                foregroundColor: const Color(0xFF181B20),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildInputField({required TextEditingController controller, required String hint}) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 12.5, color: AppColors.userTextWhite),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 12),
        filled: true,
        fillColor: AppColors.userCardSubtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userLimeAccent, width: 1.2)),
      ),
    );
  }

  // ===========================================================================
  // 4. KARTU RINCIAN PENEMPATAN PKL DI PLTU ADIPALA (SESUAI GAMBAR 4 - BAWAH)
  // ===========================================================================
  static Widget buildRincianPenempatanCard({
    required String divisi,
    required String pembimbing,
    required String periode,
    String status = 'Sedang Magang',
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
              Icon(Icons.business_center_rounded, color: AppColors.userLimeAccent, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Rincian Penempatan PKL di PLTU Adipala',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Grid 4 Box Penempatan (Gambar 4)
          Row(
            children: [
              Expanded(child: _buildPenempatanBox('DIVISI MAGANG', divisi)),
              const SizedBox(width: 8),
              Expanded(child: _buildPenempatanBox('PEMBIMBING LAPANGAN', pembimbing)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildPenempatanBox('PERIODE MAGANG', periode)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatusPenempatanBox('STATUS PENGAJUAN', status)),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildPenempatanBox(String label, String value) {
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
          Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
        ],
      ),
    );
  }

  static Widget _buildStatusPenempatanBox(String label, String status) {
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
          Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userTextMuted, letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0x2610B981),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0x4D10B981)),
            ),
            child: Text(
              status,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
            ),
          ),
        ],
      ),
    );
  }
}
