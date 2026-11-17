import 'package:flutter/material.dart';

class AppColors {
  // Warna Utama
  static const Color primaryDarkGreen = Color(0xFF005944);
  static const Color primaryTeal = Color(0xFF005A5B);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color scaffoldBackground = Color(0xFFF8F9FA);

  // Warna Teks
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textGrey = Color(0xFF757575);
  static const Color textLightGrey = Color(0xFF9E9E9E);

  // Warna Aksen & Permukaan
  static const Color surfaceGrey = Color(0xFFF5F5F5);
  static const Color cardBorder = Color(0xFFE5E7EB);
  static const Color mintLight = Color(0xFFE6F4F1);
  static const Color mintBackground = Color(0xFFE8F5E9);
  static const Color bannerGreen = Color(0xFFE7F6F1);
  static const Color bannerGreenBorder = Color(0xFFC7EADB);
  static const Color activeGreen = Color(0xFF0F9D58);
  static const Color activeGreenBg = Color(0xFFE6F4EA);
  static const Color accentAmber = Color(0xFFFEF3C7);
  static const Color accentAmberText = Color(0xFFD97706);

  // Warna Khusus Panel Admin & Aksi
  static const Color adminCyan = Color(0xFF00A2B9);
  static const Color adminCyanLight = Color(0xFFE0F7FA);
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color dangerRedLight = Color(0xFFFEE2E2);

  // Warna Khusus Portal Peserta Magang — tema TERANG (disamakan dengan palet admin/pembimbing).
  // Nama konstanta dipertahankan dari tema gelap lama agar widget tidak perlu diubah.
  static const Color userDarkBg = Color(0xFFF8F9FA); // latar halaman
  static const Color userCardBg = Color(0xFFFFFFFF); // kartu
  static const Color userCardBorder = Color(0xFFE2E8F0);
  static const Color userCardSubtle = Color(0xFFF8FAFC);
  static const Color userLimeAccent = Color(0xFF00A2B9); // aksen = adminCyan
  static const Color userLimeBg = Color(0x1F00A2B9);
  static const Color userTextWhite = Color(0xFF1E293B); // teks utama
  static const Color userTextMuted = Color(0xFF64748B);
}