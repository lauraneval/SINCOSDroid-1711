import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class PesertaMagangWidgets {
  static Widget buildStatCards({
    int total = 0,
    int sedang = 0,
    int akan = 0,
    int tanpaAkun = 0,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildStatCard(
            'Total Peserta',
            '$total',
            Icons.school_outlined,
            const Color(0xFFE0F2FE),
            const Color(0xFF0284C7),
          ),
          _buildStatCard(
            'Sedang Magang',
            '$sedang',
            Icons.how_to_reg_outlined,
            AppColors.activeGreenBg,
            AppColors.activeGreen,
          ),
          _buildStatCard(
            'Akan Magang',
            '$akan',
            Icons.schedule_outlined,
            AppColors.accentAmber,
            AppColors.accentAmberText,
          ),
          _buildStatCard(
            'Belum Ada Akun',
            '$tanpaAkun',
            Icons.key_outlined,
            const Color(0xFFFEE2E2),
            const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  static Widget _buildStatCard(
    String title,
    String val,
    IconData icon,
    Color bg,
    Color iconColor,
  ) {
    return Container(
      width: 135,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textGrey,
                  ),
                  maxLines: 1,
                ),
              ),
              CircleAvatar(
                radius: 12,
                backgroundColor: bg,
                child: Icon(icon, size: 14, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            val,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildSearchAndFilter({
    required TextEditingController controller,
    required String selectedFilter,
    required ValueChanged<String> onFilterChanged,
    List<String>? filterList,
  }) {
    final filters =
        filterList ??
        [
          'Semua Divisi',
          'SDM & Umum',
          'Sistem Informasi',
          'Aktif',
          'Belum Ada Akun',
        ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Cari nama, NIM...',
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            prefixIcon: const Icon(Icons.search, color: AppColors.textGrey),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
          ),
        ),
        const SizedBox(height: 10),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: filters.map((f) {
              final isSelected = selectedFilter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f),
                  selected: isSelected,
                  labelStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected ? Colors.white : AppColors.textDark,
                  ),
                  selectedColor: AppColors.adminCyan,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.adminCyan
                          : AppColors.cardBorder,
                    ),
                  ),
                  onSelected: (_) => onFilterChanged(f),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  static Widget buildPesertaCard({
    required Map<String, dynamic> peserta,
    VoidCallback? onDetail,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
    VoidCallback? onResetPass,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onDetail,
                borderRadius: BorderRadius.circular(20),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF0F9D58),
                  child: Text(
                    peserta['nama'][0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: onDetail,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        peserta['nama'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        'NIM: ${peserta['nim']}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.activeGreenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  peserta['status'],
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.activeGreen,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 10),

          _buildDetailRow(
            Icons.school_outlined,
            'Kampus',
            '${peserta['kampus']} - ${peserta['prodi']}',
          ),
          const SizedBox(height: 5),
          _buildDetailRow(
            Icons.business_outlined,
            'Divisi',
            peserta['divisi'],
            valueColor: AppColors.adminCyan,
          ),
          const SizedBox(height: 5),
          _buildDetailRow(
            Icons.person_outline,
            'Pembimbing',
            peserta['pembimbing'],
          ),
          const SizedBox(height: 5),
          _buildDetailRow(
            Icons.date_range_outlined,
            'Periode',
            peserta['periode'],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 14,
                        color: AppColors.activeGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Akun: ${peserta['akunPortal']}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.activeGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: onResetPass,
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceGrey,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.key, size: 12, color: AppColors.textGrey),
                          SizedBox(width: 4),
                          Text(
                            'Reset Pass',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Row(
                children: [
                  _buildSquareActionBtn(
                    icon: Icons.visibility_outlined,
                    bgColor: const Color(0xFFE0F2FE),
                    iconColor: const Color(0xFF0284C7),
                    tooltip: 'Lihat Detail Peserta',
                    onTap: onDetail,
                  ),
                  const SizedBox(width: 8),

                  _buildSquareActionBtn(
                    icon: Icons.edit_outlined,
                    bgColor: AppColors.adminCyanLight,
                    iconColor: AppColors.adminCyan,
                    tooltip: 'Edit Data Peserta',
                    onTap: onEdit,
                  ),
                  // Delete is hidden for active interns and alumni.
                  if (onDelete != null) ...[
                    const SizedBox(width: 8),
                    _buildSquareActionBtn(
                      icon: Icons.delete_outline,
                      bgColor: AppColors.dangerRedLight,
                      iconColor: AppColors.dangerRed,
                      tooltip: 'Hapus Peserta',
                      onTap: onDelete,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildSquareActionBtn({
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
      ),
    );
  }

  static Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.textGrey),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  static void showResetPasswordDialog({
    required BuildContext context,
    required Map<String, dynamic> peserta,
    required ValueChanged<String> onPasswordSaved,
  }) {
    final passwordCtrl = TextEditingController(
      text: peserta['passwordAwal'] ?? 'mhs123',
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.key, color: AppColors.adminCyan, size: 22),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Reset Password Akun',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Masukkan password baru untuk mahasiswa yang bersangkutan.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 18),

                const Text(
                  'Nama Mahasiswa',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Text(
                    peserta['nama'] ?? '-',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Password Baru',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: passwordCtrl,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.adminCyan),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.adminCyan),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.adminCyan,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        side: const BorderSide(color: AppColors.cardBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        final newPass = passwordCtrl.text.trim();
                        if (newPass.isEmpty) return;
                        Navigator.pop(ctx);
                        onPasswordSaved(newPass);
                      },
                      icon: const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Simpan Password Baru',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.adminCyan,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
