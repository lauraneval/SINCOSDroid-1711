import 'package:flutter/material.dart';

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

  /// Bottom Sheet Interaktif saat tombol "Tanya Kami" ditekan (FAQ)
  static void showTanyaKamiBottomSheet(BuildContext context) {
    final List<Map<String, String>> faqList = [
      {
        'kode': 'FAQ-01',
        'pertanyaan': 'Apakah PLTU Adipala menerima mahasiswa magang?',
        'jawaban':
            'Ya, PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala menerima mahasiswa perguruan tinggi (D3/D4/S1) maupun siswa SMK untuk melaksanakan program PKL/Magang.',
        'kategori': 'Umum',
      },
      {
        'kode': 'FAQ-02',
        'pertanyaan': 'Apa saja persyaratan untuk mengajukan magang?',
        'jawaban':
            'Persyaratan utama pengajuan magang di PLTU Adipala: 1) Surat Permohonan / Pengantar resmi bertandatangan dari pihak Kampus atau Sekolah, 2) Proposal Magang, 3) CV Mahasiswa.',
        'kategori': 'Pendaftaran',
      },
      {
        'kode': 'FAQ-03',
        'pertanyaan': 'Bagaimana prosedur pengajuan magang?',
        'jawaban':
            'Prosedur pengajuan magang: 1) Klik tombol "Daftar Akun Baru" pada halaman portal ini, 2) Lengkapi formulir biodata pribadi dan unggah berkas pendukung, 3) Tunggu proses verifikasi tim admin SDM.',
        'kategori': 'Pendaftaran',
      },
      {
        'kode': 'FAQ-04',
        'pertanyaan': 'Apakah semua jurusan dapat mengikuti magang?',
        'jawaban':
            'PLTU Adipala terbuka untuk berbagai disiplin ilmu sesuai kebutuhan unit, di antaranya: Teknik Mesin, Teknik Elektro, Teknik Informatika, Sistem Informasi, Lingkungan/K3, dan Manajemen SDM.',
        'kategori': 'Pendaftaran',
      },
      {
        'kode': 'FAQ-05',
        'pertanyaan': 'Berapa kuota penerimaan mahasiswa magang?',
        'jawaban':
            'Kuota penerimaan peserta magang disesuaikan dengan kapasitas ruang kerja dan rasio ketersediaan Pembimbing Lapangan di setiap divisi penempatan PLTU Adipala.',
        'kategori': 'Pendaftaran',
      },
      {
        'kode': 'FAQ-06',
        'pertanyaan': 'Berapa lama durasi pelaksanaan magang?',
        'jawaban':
            'Durasi pelaksanaan magang di PLTU Adipala umumnya berkisar antara 1 bulan hingga 3 bulan (atau disesuaikan dengan ketetapan SKS kurikulum kampus).',
        'kategori': 'Pelaksanaan',
      },
      {
        'kode': 'FAQ-07',
        'pertanyaan': 'Bagaimana cara mengetahui status pengajuan magang?',
        'jawaban':
            'Sebagai peserta yang telah mendaftar, Anda dapat langsung login dan memantau status verifikasi berkas magang pada Dashboard portal peserta secara berkala.',
        'kategori': 'Pelaksanaan',
      },
      {
        'kode': 'FAQ-08',
        'pertanyaan': 'Kegiatan apa saja yang dilakukan selama magang?',
        'jawaban':
            'Kegiatan magang meliputi: Induction Safety & K3L pembangkit, observasi dan praktik langsung pada sistem operasional atau pemeliharaan unit, serta bimbingan tugas khusus dari pembimbing.',
        'kategori': 'Pelaksanaan',
      },
      {
        'kode': 'FAQ-09',
        'pertanyaan': 'Apa saja aturan selama menjalani magang?',
        'jawaban':
            'Aturan utama selama magang di PLTU Adipala: 1) Wajib melakukan presensi kehadiran tepat waktu via portal, 2) Mengisi logbook kegiatan harian, 3) Mematuhi SOP K3 dan memakai APD lengkap.',
        'kategori': 'Aturan',
      },
      {
        'kode': 'FAQ-10',
        'pertanyaan': 'Bagaimana cara menghubungi admin magang?',
        'jawaban':
            'Anda dapat menghubungi tim Administrator SDM PLTU Adipala melalui Bagian SDM & Humas PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala via email sdm.adipala@indonesiapower.co.id (Senin - Jumat | 08.00 - 16.00 WIB).',
        'kategori': 'Kontak',
      },
      {
        'kode': 'FAQ-11',
        'pertanyaan': 'Bagaimana toleransi keterlambatan presensi dan absensi?',
        'jawaban':
            'Jam masuk resmi adalah pukul 08:00 WIB dengan toleransi keterlambatan sistem hingga pukul 08:15 WIB. Lewat dari jam tersebut tercatat terlambat.',
        'kategori': 'Pelaksanaan',
      },
      {
        'kode': 'FAQ-12',
        'pertanyaan': 'Batas waktu pengisian logbook harian magang?',
        'jawaban':
            'Seluruh peserta magang diwajibkan mengisi logbook aktivitas harian paling lambat pukul 17:00 WIB pada setiap hari kerja untuk diverifikasi pembimbing.',
        'kategori': 'Pelaksanaan',
      },
      {
        'kode': 'FAQ-13',
        'pertanyaan': 'Bagaimana prosedur jika ingin izin tidak hadir atau sakit?',
        'jawaban':
            'Silakan buka menu Cuti & Izin setelah login, pilih jenis pengajuan (Sakit/Akademik), tentukan tanggal, tuliskan alasan, dan unggah surat keterangan dokter atau kampus.',
        'kategori': 'Pelaksanaan',
      },
      {
        'kode': 'FAQ-14',
        'pertanyaan': 'Apa saja kewajiban K3 selama di area PLTU Adipala?',
        'jawaban':
            'Wajib memakai APD lengkap (Safety Shoes, Safety Helmet, Kacamata Pelindung, Rompi) saat inspeksi unit pembangkit, patuhi rambu bahaya, dan jangan masuk area terlarang.',
        'kategori': 'K3 & Teknis',
      },
      {
        'kode': 'FAQ-15',
        'pertanyaan': 'Bagaimana jika mengalami kendala sistem atau fasilitas?',
        'jawaban':
            'Gunakan menu Aduan Masalah untuk melaporkan kendala teknis atau hubungi Helpdesk Sistem Informasi di Ext. 101 atau email sdm.adipala@indonesiapower.co.id.',
        'kategori': 'K3 & Teknis',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String searchQuery = '';
        String selectedCategory = 'Semua';

        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final filteredFaq = faqList.where((item) {
              final matchCategory = selectedCategory == 'Semua' ||
                  item['kategori'] == selectedCategory;
              final q = (item['pertanyaan'] ?? '').toLowerCase();
              final a = (item['jawaban'] ?? '').toLowerCase();
              final query = searchQuery.toLowerCase();
              final matchSearch = searchQuery.isEmpty ||
                  q.contains(query) ||
                  a.contains(query);
              return matchCategory && matchSearch;
            }).toList();

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(modalCtx).size.height * 0.85,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.fromLTRB(
                18,
                14,
                18,
                MediaQuery.of(modalCtx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle Drag Bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F7FA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.smart_toy_rounded,
                          color: Color(0xFF00A2B9),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tanya Kami - Pusat Bantuan & FAQ',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Pertanyaan umum seputar kegiatan magang di PLTU Adipala',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF64748B),
                          size: 22,
                        ),
                        onPressed: () => Navigator.pop(modalCtx),
                        splashRadius: 20,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Kolom Pencarian FAQ
                  TextField(
                    onChanged: (val) {
                      setModalState(() {
                        searchQuery = val.trim();
                      });
                    },
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF0F172A),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Cari pertanyaan atau kata kunci...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: Color(0xFF00A2B9),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: Color(0xFF00A2B9),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Filter Kategori Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        'Semua',
                        'Umum',
                        'Pendaftaran',
                        'Pelaksanaan',
                        'Aturan',
                        'Kontak',
                        'K3 & Teknis',
                      ].map((cat) {
                        final isSelected = selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            onTap: () {
                              setModalState(() {
                                selectedCategory = cat;
                              });
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF00A2B9)
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF00A2B9)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Daftar Pertanyaan FAQ (Accordion ExpansionTile)
                  Expanded(
                    child: filteredFaq.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.help_outline_rounded,
                                    size: 40,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Tidak ada pertanyaan yang cocok',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Coba gunakan kata kunci atau kategori lain',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: filteredFaq.length,
                            separatorBuilder: (sepCtx, idx) =>
                                const SizedBox(height: 8),
                            itemBuilder: (itemCtx, idx) {
                              final item = filteredFaq[idx];
                              return Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Theme(
                                  data: Theme.of(itemCtx).copyWith(
                                    dividerColor: Colors.transparent,
                                  ),
                                  child: ExpansionTile(
                                    tilePadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 2,
                                    ),
                                    leading: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0F7FA),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        item['kategori'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF00A2B9),
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      item['pertanyaan'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                    iconColor: const Color(0xFF00A2B9),
                                    collapsedIconColor:
                                        const Color(0xFF94A3B8),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            14, 0, 14, 14),
                                        child: Text(
                                          item['jawaban'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            height: 1.45,
                                            color: Color(0xFF475569),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
