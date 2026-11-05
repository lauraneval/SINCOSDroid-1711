import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class AdminProfileWidgets {
  // 1. Widget Card Ringkasan Informasi Akun (Avatar, Nama, Role, Username, Email, Status)
  static Widget buildAccountSummaryCard({
    required String nama,
    required String username,
    required String email,
    required String role,
    required String status,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          // Avatar Lingkaran Biru Muda dengan Inisial 'S'
          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.adminCyanLight,
            child: Text(
              nama.isNotEmpty ? nama[0].toUpperCase() : 'S',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.adminCyan,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Nama Lengkap Admin
          Text(
            nama,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),

          // Badge Role Kuning/Amber
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.accentAmber,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              role,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.accentAmberText,
              ),
            ),
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 12),

          // Baris Detail Username
          _buildInfoRow(Icons.person_outline, 'Username', username),
          const SizedBox(height: 8),

          // Baris Detail Email
          _buildInfoRow(Icons.email_outlined, 'Email', email),
          const SizedBox(height: 8),

          // Baris Status Aktif
          Row(
            children: [
              const Icon(Icons.circle, size: 10, color: AppColors.textGrey),
              const SizedBox(width: 8),
              const Text('Status', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.activeGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.activeGreen,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Widget Cetakan Input Teks Profil & Password
  static Widget buildInputField({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool readOnly = false,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onTogglePassword,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: readOnly,
          obscureText: obscureText,
          style: TextStyle(
            fontSize: 13,
            color: readOnly ? AppColors.textGrey : AppColors.textDark,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: readOnly ? const Color(0xFFF9FAFB) : Colors.white,
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      obscureText ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.textGrey,
                      size: 20,
                    ),
                    onPressed: onTogglePassword,
                  )
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.cardBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.adminCyan, width: 1.5)),
          ),
        ),
      ],
    );
  }

  // Helper Baris Informasi Akun
  static Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textGrey),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
        ),
      ],
    );
  }
}