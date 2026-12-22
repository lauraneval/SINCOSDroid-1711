import 'package:flutter/material.dart';
import '../user/user_common.dart';

class LoginWidgets {
  /// Banner identitas unit & sistem dari sisi hero web
  static Widget buildHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0B253A),
            Color(0xFF0F4765),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0B253A).withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3.5,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC15), // Garis kuning aksen PLN
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Monitoring Mahasiswa Magang/PKL',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Platform monitoring terpadu mahasiswa PKL untuk mendukung efisiensi pengelolaan data secara terstruktur.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  /// Label Field Form (persis style web: Email atau NIM, Password)
  static Widget buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B), // Slate-800
        ),
      ),
    );
  }

  /// Desain Kotak Input berlatar belakang biru muda lembut (#EEF6FF)
  static InputDecoration inputDecoration({
    required String hint,
    IconData? suffixIcon,
    Widget? suffixWidget,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFEEF6FF), // Warna biru muda sesuai gambar
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFF94A3B8),
        fontSize: 13,
      ),
      suffixIcon: suffixWidget ??
          (suffixIcon != null
              ? Icon(suffixIcon, color: const Color(0xFF64748B), size: 20)
              : null),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

  /// Divider dengan teks di tengah: "Belum terdaftar sebagai peserta?"
  static Widget buildDividerWithText(String text) {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: Color(0xFFE2E8F0),
            thickness: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: Color(0xFFE2E8F0),
            thickness: 1,
          ),
        ),
      ],
    );
  }

  /// Tombol "Tanya Kami": FAQ dari database lewat API publik /api/chatbot (sama dengan chatbot web untuk tamu).
  static void showTanyaKamiBottomSheet(BuildContext context) => UserUi.tampilkanChatbot(context);
}
