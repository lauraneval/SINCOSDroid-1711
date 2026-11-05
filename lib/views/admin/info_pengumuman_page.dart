import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'info_pengumuman_widgets.dart';
import '../login/login_page.dart';

class InfoPengumumanPage extends StatefulWidget {
  const InfoPengumumanPage({super.key});

  @override
  State<InfoPengumumanPage> createState() => _InfoPengumumanPageState();
}

class _InfoPengumumanPageState extends State<InfoPengumumanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Controllers Profil & Radius Presensi (Sesuai Image 3)
  late final TextEditingController _namaUnitCtrl;
  late final TextEditingController _bidangCtrl;
  late final TextEditingController _radiusCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _alamatCtrl;
  TimeOfDay _jamMasuk = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _jamPulang = const TimeOfDay(hour: 16, minute: 0);

  // Daftar Informasi & Pengumuman (Sesuai Image 4)
  late List<Map<String, dynamic>> _dataPengumuman;

  @override
  void initState() {
    super.initState();
    _namaUnitCtrl = TextEditingController(text: 'PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala');
    _bidangCtrl = TextEditingController(text: 'Ketenagalistrikan & Energi Terbarukan');
    _radiusCtrl = TextEditingController(text: '150');
    _latCtrl = TextEditingController(text: '-7.6808102');
    _lngCtrl = TextEditingController(text: '109.1366922');
    _alamatCtrl = TextEditingController(text: 'Jl. Laut, Desa Bunton, Kecamatan Adipala, Kabupaten Cilacap, Jawa Tengah 53271');

    _dataPengumuman = [
      {
        'kategori': 'Tata Tertib',
        'judul': 'Tata Tertib Pelaksanaan PKL & Magang PLTU Adipala',
        'ringkasan': '1. Jam kerja mahasiswa PKL: Senin - Jumat pukul 08:00 WIB s/d 16:00 WIB. 2. Berpakaian rapi, sopan, dan mengenakan ID Card resmi.',
        'tanggal': '03/11/2026',
      },
      {
        'kategori': 'Prosedur K3',
        'judul': 'Panduan Keselamatan & Kesehatan Kerja (K3) PLTU Adipala',
        'ringkasan': 'Patuhi rambu-rambu bahaya listrik tegangan tinggi, area bertekanan, dan area kebisingan. Selalu gunakan APD lengkap selama di area pembangkit.',
        'tanggal': '03/11/2026',
      },
      {
        'kategori': 'Kontak Penting',
        'judul': 'Daftar Kontak Penting & Darurat UBP Jateng 2 Adipala',
        'ringkasan': '• Pembimbing Lapangan: Kang Cihuy (Ext. 204) • Helpdesk IT / Sistem Informasi: Ext. 101 • Unit K3 & Lingkungan: Ext. 118',
        'tanggal': '03/11/2026',
      },
      {
        'kategori': 'Pengumuman',
        'judul': 'Pengumuman Pengisian Logbook Harian Terintegrasi',
        'ringkasan': 'Seluruh mahasiswa magang diwajibkan mengisi logbook kegiatan harian sebelum pukul 17:00 WIB setiap hari kerja operasional.',
        'tanggal': '03/11/2026',
      },
    ];
  }

  @override
  void dispose() {
    _namaUnitCtrl.dispose();
    _bidangCtrl.dispose();
    _radiusCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _alamatCtrl.dispose();
    super.dispose();
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun admin?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime({required bool isMasuk}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isMasuk ? _jamMasuk : _jamPulang,
    );
    if (picked != null) {
      setState(() {
        if (isMasuk) {
          _jamMasuk = picked;
        } else {
          _jamPulang = picked;
        }
      });
    }
  }

  void _simpanPengaturan() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan profil perusahaan & radius geofencing berhasil disimpan!'),
        backgroundColor: AppColors.adminCyan,
      ),
    );
  }

  void _bukaModalTambah() {
    InfoPengumumanWidgets.showTambahInformasiModal(
      context: context,
      onSave: (newItem) {
        setState(() {
          _dataPengumuman.insert(0, newItem);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Informasi "${newItem['judul']}" berhasil ditambahkan!'),
            backgroundColor: AppColors.adminCyan,
          ),
        );
      },
    );
  }

  void _hapusPengumuman(int index) {
    final item = _dataPengumuman[index];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Informasi?'),
        content: Text('Apakah Anda yakin ingin menghapus "${item['judul']}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _dataPengumuman.removeAt(index);
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Informasi berhasil dihapus'),
                  backgroundColor: AppColors.dangerRed,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(context, currentRoute: 'pengumuman'),
      body: Column(
        children: [
          // 1. TOPBAR DENGAN LOGO PLN INDONESIA POWER (Image 3)
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Informasi & Pengumuman Perusahaan',
            subtitle: 'Kelola profil PLTU Adipala, koordinat geofencing absensi, tata tertib, dan prosedur K3',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          // 2. KONTEN SCROLLABLE
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CARD 1: PENGATURAN PROFIL & RADIUS PRESENSI (Image 3)
                  InfoPengumumanWidgets.buildProfilRadiusCard(
                    namaUnitCtrl: _namaUnitCtrl,
                    bidangCtrl: _bidangCtrl,
                    radiusCtrl: _radiusCtrl,
                    latCtrl: _latCtrl,
                    lngCtrl: _lngCtrl,
                    alamatCtrl: _alamatCtrl,
                    jamMasuk: _jamMasuk,
                    jamPulang: _jamPulang,
                    onPickJamMasuk: () => _pickTime(isMasuk: true),
                    onPickJamPulang: () => _pickTime(isMasuk: false),
                    onSavePengaturan: _simpanPengaturan,
                  ),
                  const SizedBox(height: 20),

                  // CARD 2: DAFTAR INFORMASI & PENGUMUMAN (Image 4)
                  InfoPengumumanWidgets.buildDaftarPengumumanCard(
                    context: context,
                    items: _dataPengumuman,
                    onTambahTap: _bukaModalTambah,
                    onHapusTap: _hapusPengumuman,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
