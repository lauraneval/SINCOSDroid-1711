import 'package:flutter/material.dart';
import '../user/user_common.dart';

class RegisterWidgets {
  /// Header Atas: Tombol Back, Logo PLN Indonesia Power, dan Tombol "Masuk"
  static Widget buildHeaderBar(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
            onPressed: () => Navigator.pop(context),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          Image.asset(
            'assets/logo-pln.png',
            height: 28,
            fit: BoxFit.contain,
          ),
          const Spacer(),
          // Tombol "Tanya Kami" (chatbot FAQ publik, sama dengan widget chatbot di halaman pengajuan web)
          InkWell(
            onTap: () => UserUi.tampilkanChatbot(context),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF00A2B9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.smart_toy_outlined, color: Colors.white, size: 14),
                  SizedBox(width: 5),
                  Text('Tanya Kami', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Tombol responsif dengan FittedBox agar bebas overflow di semua ukuran layar HP
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.login_rounded, size: 14, color: Color(0xFF00A2B9)),
                label: const Text(
                  'Masuk',
                  style: TextStyle(
                    color: Color(0xFF00A2B9),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF00A2B9), width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Banner Hero Gelap (Formulir Pendaftaran Magang Baru)
  static Widget buildHeroSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 24.0),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0B253A),
            Color(0xFF0F4765),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge Periode Aktif
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.school, color: Colors.white, size: 14),
                SizedBox(width: 6),
                Text(
                  'Penerimaan Magang & PKL Periode Aktif',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Judul Utama
          const Text(
            'Formulir Pendaftaran Magang\nBaru',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),

          // Deskripsi
          Text(
            'Lengkapi data diri, latar belakang akademik, serta unggah berkas persyaratan resmi (CV, Proposal Magang, dan Surat Pengantar Kampus) untuk pengajuan praktik kerja di PLTU Adipala.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// Header Setiap Section (Nomor, Icon Lingkaran, Judul & Subjudul)
  static Widget buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFE0F7FA), // Light Cyan
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFB2EBF2)),
          ),
          child: Icon(icon, color: const Color(0xFF00A2B9), size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Label Input dengan Asterisk Merah untuk Field Wajib
  static Widget buildLabel(String text, {bool isRequired = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
          children: isRequired
              ? const [
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ]
              : [],
        ),
      ),
    );
  }

  /// Teks Bantuan di Bawah Input
  static Widget buildHelperText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, bottom: 2.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF64748B),
          height: 1.25,
        ),
      ),
    );
  }

  /// Dekorasi Input Standar Mobile (Clean Bordered with Soft Background)
  static InputDecoration inputDecoration({
    required String hint,
    Widget? suffixWidget,
    IconData? suffixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 13,
      ),
      suffixIcon: suffixWidget ??
          (suffixIcon != null
              ? Icon(suffixIcon, color: const Color(0xFF64748B), size: 20)
              : null),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF00A2B9), width: 1.5),
      ),
    );
  }

  /// Kartu Upload Dokumen Persyaratan
  static Widget buildUploadCard({
    required String title,
    required String formats,
    required IconData icon,
    required String? selectedFile,
    required VoidCallback onTap,
  }) {
    final bool isUploaded = selectedFile != null && selectedFile.isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUploaded ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isUploaded ? const Color(0xFF86EFAC) : const Color(0xFFCBD5E1),
            style: isUploaded ? BorderStyle.solid : BorderStyle.solid,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isUploaded ? const Color(0xFFDCFCE7) : const Color(0xFFE0F7FA),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isUploaded ? Icons.check_circle_outline : icon,
                color: isUploaded ? const Color(0xFF16A34A) : const Color(0xFF00A2B9),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      text: title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                      children: const [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    isUploaded ? 'File: $selectedFile' : formats,
                    style: TextStyle(
                      fontSize: 11,
                      color: isUploaded ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                      fontWeight: isUploaded ? FontWeight.w600 : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isUploaded ? const Color(0xFF16A34A) : const Color(0xFF00A2B9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isUploaded ? 'Ubah' : 'Pilih File',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kotak Informasi Akun Portal Magang (Aksen Kuning di Kiri)
  static Widget buildInfoBox() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFEBF8FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Garis kuning tebal di sisi kiri sesuai gambar
            Container(
              width: 5,
              decoration: const BoxDecoration(
                color: Color(0xFFFACC15),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Color(0xFF00A2B9),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Informasi Akun Portal Magang',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF334155),
                          height: 1.45,
                        ),
                        children: [
                          TextSpan(
                            text:
                                'Seluruh data pendaftaran dan berkas persyaratan (CV, Proposal, dan Surat Pengantar) Anda akan diverifikasi oleh pihak PLTU Adipala. Akun portal peserta magang akan dibuatkan secara resmi oleh ',
                          ),
                          TextSpan(
                            text: 'Administrator / Super Admin',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text:
                                ' setelah permohonan disetujui. Informasi akun dapat dicek langsung atau dikoordinasikan dengan pihak PLTU.',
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
      ),
    );
  }
}
