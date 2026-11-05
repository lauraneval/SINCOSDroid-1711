import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../login/login_page.dart';
import '../presensi/user_presensi_page.dart';
import '../logbook/user_logbook_page.dart';
import '../cuti_izin/user_cuti_izin_page.dart';
import '../aduan/user_aduan_page.dart';
import '../arsip_nilai/user_arsip_nilai_page.dart';
import '../info_perusahaan/user_info_perusahaan_page.dart';
import '../profil/user_profil_page.dart';
import 'user_dashboard_widgets.dart';

/// ============================================================================
/// FILE: user_dashboard_page.dart
/// FOLDER: lib/views/user/dashboard/
/// DESKRIPSI:
/// Halaman Dashboard Utama Khusus Peserta Magang (Gambar 1 & Gambar 2).
/// Menampilkan greeting, status kegiatan harian, rekap kehadiran, logbook,
/// pengumuman perusahaan, pintasan aksi cepat, notifikasi, dan floating chatbot.
/// ============================================================================

class UserDashboardPage extends StatefulWidget {
  final String nama;
  final String nim;
  final String kampus;
  final String prodi;
  final String email;
  final String role;

  const UserDashboardPage({
    super.key,
    this.nama = 'Rian Pratama',
    this.nim = '2311102001',
    this.kampus = 'Telkom University',
    this.prodi = 'Sistem Informasi',
    this.email = 'rian.pratama@pltu.com',
    this.role = 'Peserta Magang',
  });

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.userCardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.userCardBorder),
        ),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Color(0xFFEF4444)),
            SizedBox(width: 8),
            Text(
              'Konfirmasi Keluar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
            ),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari Portal Peserta Magang?',
          style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.userTextMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: AppColors.userTextMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _showChatbotModal() {
    final List<Map<String, String>> faqList = [
      {
        'q': 'Apakah PLTU Adipala menerima mahasiswa magang?',
        'a': 'Ya, PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala menerima mahasiswa perguruan tinggi (D3/D4/S1) maupun siswa SMK untuk program PKL/Magang.',
        'cat': 'Umum',
      },
      {
        'q': 'Apa saja persyaratan untuk mengajukan magang?',
        'a': 'Persyaratan utama: 1) Surat Permohonan / Pengantar resmi bertandatangan dari pihak Kampus, 2) Proposal Magang, 3) Curriculum Vitae (CV) mahasiswa.',
        'cat': 'Pendaftaran',
      },
      {
        'q': 'Bagaimana toleransi keterlambatan presensi dan absensi?',
        'a': 'Jam masuk resmi adalah pukul 08:00 WIB dengan toleransi keterlambatan sistem hingga pukul 08:15 WIB. Lewat dari jam tersebut tercatat terlambat.',
        'cat': 'Pelaksanaan',
      },
      {
        'q': 'Batas waktu pengisian logbook harian magang?',
        'a': 'Seluruh peserta magang diwajibkan mengisi logbook aktivitas harian paling lambat pukul 17:00 WIB pada setiap hari kerja untuk diverifikasi pembimbing.',
        'cat': 'Pelaksanaan',
      },
      {
        'q': 'Bagaimana prosedur jika ingin izin tidak hadir atau sakit?',
        'a': 'Silakan buka menu Cuti & Izin, pilih jenis pengajuan (Sakit/Akademik), tentukan tanggal, tuliskan alasan, dan unggah surat keterangan dokter atau kampus.',
        'cat': 'Pelaksanaan',
      },
      {
        'q': 'Berapa lama durasi pelaksanaan magang?',
        'a': 'Durasi pelaksanaan magang di PLTU Adipala umumnya berkisar antara 1 bulan hingga 3 bulan sesuai dengan ketetapan SKS kurikulum kampus.',
        'cat': 'Pelaksanaan',
      },
      {
        'q': 'Apa saja kewajiban K3 selama di area PLTU Adipala?',
        'a': 'Wajib memakai APD lengkap (Safety Shoes, Safety Helmet, Kacamata Pelindung, Rompi) saat inspeksi unit pembangkit, patuhi rambu bahaya, dan jangan masuk area terlarang.',
        'cat': 'K3 & Teknis',
      },
      {
        'q': 'Bagaimana jika mengalami kendala sistem atau fasilitas?',
        'a': 'Gunakan menu Aduan Masalah untuk melaporkan kendala teknis atau hubungi Helpdesk Sistem Informasi di Ext. 101.',
        'cat': 'K3 & Teknis',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filteredFaq = faqList.where((item) {
              if (searchQuery.isNotEmpty) {
                return item['q']!.toLowerCase().contains(searchQuery.toLowerCase()) ||
                    item['a']!.toLowerCase().contains(searchQuery.toLowerCase());
              }
              return true;
            }).toList();

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              decoration: const BoxDecoration(
                color: AppColors.userCardBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                border: Border(top: BorderSide(color: AppColors.userCardBorder)),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.userCardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.smart_toy_rounded, color: Color(0xFF38BDF8), size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tanya Kami - Pusat Bantuan & FAQ',
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                            ),
                            Text(
                              'Pertanyaan umum seputar kegiatan magang di PLTU Adipala',
                              style: TextStyle(fontSize: 10.5, color: AppColors.userTextMuted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.userTextMuted, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Kolom Pencarian FAQ
                  TextField(
                    onChanged: (val) {
                      setModalState(() {
                        searchQuery = val.trim();
                      });
                    },
                    style: const TextStyle(fontSize: 12, color: AppColors.userTextWhite),
                    decoration: InputDecoration(
                      hintText: 'Cari pertanyaan atau kata kunci...',
                      hintStyle: const TextStyle(color: AppColors.userTextMuted, fontSize: 11.5),
                      prefixIcon: const Icon(Icons.search_rounded, size: 16, color: AppColors.userTextMuted),
                      filled: true,
                      fillColor: AppColors.userCardSubtle,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.userCardBorder)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Daftar Pertanyaan FAQ (Accordion ExpansionTile)
                  Expanded(
                    child: ListView.separated(
                      itemCount: filteredFaq.length,
                      separatorBuilder: (ctx, idx) => const SizedBox(height: 8),
                      itemBuilder: (ctx, idx) {
                        final item = filteredFaq[idx];
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.userCardSubtle,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.userCardBorder),
                          ),
                          child: Theme(
                            data: Theme.of(ctx).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              leading: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.userLimeAccent.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item['cat']!,
                                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.userLimeAccent),
                                ),
                              ),
                              title: Text(
                                item['q']!,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.userTextWhite),
                              ),
                              iconColor: AppColors.userLimeAccent,
                              collapsedIconColor: AppColors.userTextMuted,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                                  child: Text(
                                    item['a']!,
                                    style: const TextStyle(fontSize: 11.5, color: Color(0xFFCBD5E1), height: 1.4),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'dashboard',
        onLogout: _confirmLogout,
      ),
      floatingActionButton: UserDashboardWidgets.buildFloatingChatbot(
        onTap: _showChatbotModal,
      ),
      body: Column(
        children: [
          // 1. Topbar PLN & Profil Rian Pratama (Gambar 1 & 2)
          UserDashboardWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            nama: widget.nama,
            role: widget.role,
            notifCount: 1,
            onNotifTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('1 Notifikasi baru: Logbook disetujui oleh Kang Cihuy.'),
                  backgroundColor: Color(0xFF1E293B),
                ),
              );
            },
            onProfilTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserProfilPage()),
              );
            },
          ),

          // 2. Konten Dashboard (Scrollable)
          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 500));
                setState(() {});
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80), // extra bottom padding for floating chatbot
                children: [
                  // Greeting Banner (Gambar 1)
                  UserDashboardWidgets.buildGreetingBanner(
                    nama: widget.nama,
                    nim: widget.nim,
                    kampus: widget.kampus,
                    prodi: widget.prodi,
                    onPresensiTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserPresensiPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Status Kegiatan Hari Ini (Gambar 1)
                  UserDashboardWidgets.buildStatusKegiatanCard(
                    onCheckInTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserPresensiPage()),
                      );
                    },
                    onLogbookTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserLogbookPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Rekap Kehadiran (Bar Chart Hadir, Telat, Izin - Gambar 1 & 2)
                  UserDashboardWidgets.buildRekapKehadiranCard(
                    onTapDetail: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserPresensiPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Pengumuman Perusahaan (Gambar 1)
                  UserDashboardWidgets.buildPengumumanCard(
                    onTapDetail: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserInfoPerusahaanPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Summary Metric Cards (Logbook, Aduan, Rata-rata Nilai, Izin - Gambar 1 & 2)
                  UserDashboardWidgets.buildMetricCardsGrid(
                    onLogbookTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserLogbookPage()),
                      );
                    },
                    onAduanTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserAduanPage()),
                      );
                    },
                    onNilaiTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserArsipNilaiPage()),
                      );
                    },
                    onCutiTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserCutiIzinPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Aksi Cepat / Pintasan Menu (Gambar 1 & 2)
                  UserDashboardWidgets.buildAksiCepatCard(
                    onPresensi: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserPresensiPage()),
                      );
                    },
                    onLogbook: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserLogbookPage()),
                      );
                    },
                    onCuti: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserCutiIzinPage()),
                      );
                    },
                    onAduan: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserAduanPage()),
                      );
                    },
                    onNilai: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserArsipNilaiPage()),
                      );
                    },
                    onPanduan: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserInfoPerusahaanPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Aktivitas & Notifikasi Terbaru (Gambar 1 & 2)
                  UserDashboardWidgets.buildAktivitasNotifikasiCard(
                    onTapDetail: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Semua notifikasi telah ditandai dibaca.'),
                          backgroundColor: Color(0xFF1E293B),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
