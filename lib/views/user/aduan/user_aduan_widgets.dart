import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';

/// ============================================================================
/// FILE: user_aduan_widgets.dart
/// FOLDER: lib/views/user/aduan/
/// DESKRIPSI:
/// Berisi widget UI untuk menu "Aduan Masalah & Kendala" Peserta Magang
/// (Berdasarkan Gambar 4 dan Gambar 5).
/// ============================================================================

class UserAduanWidgets {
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
              'Aduan Masalah & Kendala',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
            const SizedBox(height: 3),
            const Text(
              'Saluran resmi bagi peserta untuk melaporkan kendala teknis, lingkungan kerja, K3, atau administrasi secara rahasia dan aman.',
              style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. KARTU HEADER & TOMBOL "+ BUAT ADUAN BARU" (GAMBAR 4)
  // ===========================================================================
  static Widget buildActionHeader({required VoidCallback onBuatAduan}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aduan Masalah & Kendala',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                ),
                SizedBox(height: 2),
                Text(
                  'Sampaikan keluhan fasilitas, sistem, atau K3 secara aman.',
                  style: TextStyle(fontSize: 11, color: AppColors.userTextMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onBuatAduan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Buat Aduan Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.userLimeAccent,
              foregroundColor: const Color(0xFF181B20),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 3. EMPTY STATE ADUAN (SESUAI GAMBAR 4)
  // ===========================================================================
  static Widget buildEmptyState({required VoidCallback onBuatAduan}) {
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
          // Icon Speech Bubble Lime (Gambar 4)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.userCardBorder),
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded, size: 40, color: AppColors.userLimeAccent),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum Ada Aduan yang Diajukan',
            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
          ),
          const SizedBox(height: 4),
          const Text(
            'Jika Anda menghadapi kendala teknis atau masalah selama magang, jangan ragu untuk menyampaikan aduan.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted, height: 1.35),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: onBuatAduan,
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Buat Aduan Sekarang'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.userLimeAccent,
              foregroundColor: const Color(0xFF181B20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 4. KARTU ITEM ADUAN (KETIKA ADA TIKET)
  // ===========================================================================
  static Widget buildAduanItemCard({
    required Map<String, dynamic> data,
    required VoidCallback onDetail,
  }) {
    final String judul = data['judul'] ?? '-';
    final String kategori = data['kategori'] ?? 'Kendala Teknis';
    final String prioritas = data['prioritas'] ?? 'Sedang';
    final String tanggal = data['tanggal'] ?? '-';
    final String deskripsi = data['deskripsi'] ?? '-';
    final String status = data['status'] ?? 'Menunggu Respon';

    Color prioritasColor = const Color(0xFFFBBF24);
    if (prioritas.contains('Tinggi') || prioritas.contains('Darurat')) {
      prioritasColor = const Color(0xFFEF4444);
    } else if (prioritas.contains('Rendah')) {
      prioritasColor = const Color(0xFF60A5FA);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: prioritasColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  prioritas.split(' ')[0],
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: prioritasColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('$kategori • $tanggal', style: const TextStyle(fontSize: 11, color: AppColors.userTextMuted)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF1E2838), borderRadius: BorderRadius.circular(4)),
                child: Text(status, style: const TextStyle(fontSize: 10, color: Color(0xFF60A5FA), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            deskripsi,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFFCBD5E1), height: 1.3),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // 5. MODAL DIALOG "BUAT ADUAN MASALAH MAGANG" (SESUAI GAMBAR 5)
  // ===========================================================================
  static void showBuatAduanModal({
    required BuildContext context,
    required Function(Map<String, dynamic> data) onSubmit,
  }) {
    String selectedKategori = 'Kendala Perangkat / Sistem';
    final List<String> listKategori = [
      'Kendala Perangkat / Sistem',
      'Fasilitas & Lingkungan Kerja',
      'Keselamatan & Kesehatan Kerja (K3)',
      'Kendala Tugas / Pembimbing',
      'Administrasi & Presensi',
      'Lainnya',
    ];

    String selectedPrioritas = 'Sedang (Perlu penanganan, kegiatan jalan)';
    final List<String> listPrioritas = [
      'Rendah (Pertanyaan / saran umum)',
      'Sedang (Perlu penanganan, kegiatan jalan)',
      'Tinggi (Menghambat pekerjaan)',
      'Darurat (Bahaya keselamatan / insiden K3)',
    ];

    String selectedKerahasiaan = 'Perusahaan & Kampus';
    final List<String> listKerahasiaan = [
      'Perusahaan & Kampus',
      'Hanya Pembimbing & Admin Lapangan',
      'Anonim / Rahasia Penuh',
    ];

    final judulCtrl = TextEditingController();
    final deskripsiCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            decoration: const BoxDecoration(
              color: AppColors.userCardBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Top Handle
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.userCardBorder, borderRadius: BorderRadius.circular(2)),
                ),

                // Header Modal: Icon speech bubble + Title + X (Gambar 5)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Row(
                    children: [
                      const Icon(Icons.chat_bubble_rounded, color: AppColors.userLimeAccent, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Buat Aduan Masalah Magang',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.userTextMuted, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.userCardBorder),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // 1. Kategori Aduan * & Tingkat Prioritas * (Gambar 5)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Kategori Aduan *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.userCardSubtle,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.userCardBorder),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedKategori,
                                      isExpanded: true,
                                      dropdownColor: AppColors.userCardBg,
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.userTextMuted),
                                      style: const TextStyle(fontSize: 11, color: AppColors.userTextWhite),
                                      items: listKategori.map((k) => DropdownMenuItem(value: k, child: Text(k, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => selectedKategori = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tingkat Prioritas *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.userCardSubtle,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.userCardBorder),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedPrioritas,
                                      isExpanded: true,
                                      dropdownColor: AppColors.userCardBg,
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.userTextMuted),
                                      style: const TextStyle(fontSize: 11, color: AppColors.userTextWhite),
                                      items: listPrioritas.map((p) => DropdownMenuItem(value: p, child: Text(p, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => selectedPrioritas = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 2. Judul Aduan * (Gambar 5)
                      const Text('Judul Aduan *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: judulCtrl,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Contoh: Akun jaringan lokal tidak dapat mengakses server PLC',
                          hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 3. Deskripsi Masalah Lengkap * (Gambar 5)
                      const Text('Deskripsi Masalah Lengkap *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                      const SizedBox(height: 4),
                      TextField(
                        controller: deskripsiCtrl,
                        maxLines: 4,
                        style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                        decoration: InputDecoration(
                          hintText: 'Jelaskan detail waktu kejadian, kronologi, dampak terhadap pekerjaan Anda...',
                          hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                          filled: true,
                          fillColor: AppColors.userCardSubtle,
                          contentPadding: const EdgeInsets.all(10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 4. Tingkat Kerahasiaan Akses * & Lampiran Bukti (Gambar 5)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tingkat Kerahasiaan *', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.userCardSubtle,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.userCardBorder),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedKerahasiaan,
                                      isExpanded: true,
                                      dropdownColor: AppColors.userCardBg,
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.userTextMuted),
                                      style: const TextStyle(fontSize: 11, color: AppColors.userTextWhite),
                                      items: listKerahasiaan.map((k) => DropdownMenuItem(value: k, child: Text(k, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                                      onChanged: (val) {
                                        if (val != null) setModalState(() => selectedKerahasiaan = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Lampiran Bukti', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite)),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.userCardSubtle,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.userCardBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                        decoration: BoxDecoration(color: const Color(0xFF333A44), borderRadius: BorderRadius.circular(6)),
                                        child: const Text('Choose File', style: TextStyle(fontSize: 10.5, color: AppColors.userTextWhite)),
                                      ),
                                      const SizedBox(width: 6),
                                      const Expanded(
                                        child: Text('No file chosen', style: TextStyle(fontSize: 10.5, color: AppColors.userTextMuted), overflow: TextOverflow.ellipsis),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Footer Buttons (Batal & Kirim Aduan Resmi - Gambar 5)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.userCardBorder)),
                  ),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Batal', style: TextStyle(color: AppColors.userTextMuted)),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (judulCtrl.text.trim().isEmpty) return;
                          onSubmit({
                            'judul': judulCtrl.text.trim(),
                            'kategori': selectedKategori,
                            'prioritas': selectedPrioritas,
                            'kerahasiaan': selectedKerahasiaan,
                            'deskripsi': deskripsiCtrl.text.trim(),
                            'tanggal': '05 Nov 2026',
                            'status': 'Menunggu Respon',
                          });
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.send_rounded, size: 14),
                        label: const Text('Kirim Aduan Resmi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.userLimeAccent,
                          foregroundColor: const Color(0xFF181B20),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
