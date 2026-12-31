import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_widgets.dart';
import 'info_pengumuman_widgets.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';

class InfoPengumumanPage extends StatefulWidget {
  const InfoPengumumanPage({super.key});

  @override
  State<InfoPengumumanPage> createState() => _InfoPengumumanPageState();
}

class _InfoPengumumanPageState extends State<InfoPengumumanPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final TextEditingController _namaUnitCtrl;
  late final TextEditingController _bidangCtrl;
  late final TextEditingController _radiusCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _alamatCtrl;
  final _websiteCtrl = TextEditingController();
  final _instagramCtrl = TextEditingController();
  final _youtubeCtrl = TextEditingController();
  final _facebookCtrl = TextEditingController();
  TimeOfDay _jamMasuk = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _jamPulang = const TimeOfDay(hour: 16, minute: 0);

  final List<Map<String, dynamic>> _dataPengumuman = [];
  Map<String, dynamic> _company = {};
  bool _memuat = true;
  String? _error;

  // Category labels in the mobile form mapped to the web categories.
  static const Map<String, String> _kategori = {
    'Umum': 'general',
    'Tata Tertib': 'work_rule',
    'Prosedur K3': 'safety',
    'Pengumuman': 'announcement',
    'Kontak Penting': 'contact',
    'Dokumen & Panduan': 'document',
  };

  @override
  void initState() {
    super.initState();
    _namaUnitCtrl = TextEditingController();
    _bidangCtrl = TextEditingController();
    _radiusCtrl = TextEditingController();
    _latCtrl = TextEditingController();
    _lngCtrl = TextEditingController();
    _alamatCtrl = TextEditingController();
    _muat();
  }

  static TimeOfDay _jam(dynamic s, TimeOfDay def) {
    final p = '${s ?? ''}'.split(':');
    if (p.length < 2) return def;
    return TimeOfDay(
      hour: int.tryParse(p[0]) ?? def.hour,
      minute: int.tryParse(p[1]) ?? def.minute,
    );
  }

  static String _hm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _isiPerusahaan(Map<String, dynamic>? c) {
    if (c == null) return;
    _company = c;
    _namaUnitCtrl.text = c['name'] ?? '';
    _bidangCtrl.text = c['industry'] ?? '';
    _radiusCtrl.text = '${c['attendance_radius_meters'] ?? ''}';
    _latCtrl.text = '${c['latitude'] ?? ''}';
    _lngCtrl.text = '${c['longitude'] ?? ''}';
    _alamatCtrl.text = c['address'] ?? '';
    _websiteCtrl.text = c['website'] ?? '';
    _instagramCtrl.text = c['instagram_url'] ?? '';
    _youtubeCtrl.text = c['youtube_url'] ?? '';
    _facebookCtrl.text = c['facebook_url'] ?? '';
    _jamMasuk = _jam(c['work_start_time'], _jamMasuk);
    _jamPulang = _jam(c['work_end_time'], _jamPulang);
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final h = await AdminService.pengumuman();
      if (!mounted) return;
      setState(() {
        _dataPengumuman
          ..clear()
          ..addAll(
            h.items.map(
              (i) => {
                'id': i.id,
                'kategori': i.kategoriLabel,
                'judul': i.judul,
                'ringkasan': i.konten,
                'tanggal': i.terbitAt != null
                    ? '${i.terbitAt!.day.toString().padLeft(2, '0')}/${i.terbitAt!.month.toString().padLeft(2, '0')}/${i.terbitAt!.year}'
                    : '-',
              },
            ),
          );
        _isiPerusahaan(h.meta['company'] as Map<String, dynamic>?);
        _memuat = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _memuat = false;
      });
    }
  }

  @override
  void dispose() {
    _namaUnitCtrl.dispose();
    _bidangCtrl.dispose();
    _radiusCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _alamatCtrl.dispose();
    for (final c in [
      _websiteCtrl,
      _instagramCtrl,
      _youtubeCtrl,
      _facebookCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _confirmLogout() => AdminUi.keluar(context);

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

  Future<void> _simpanPengaturan() async {
    final lat = double.tryParse(_latCtrl.text.trim().replaceAll(',', '.'));
    final lng = double.tryParse(_lngCtrl.text.trim().replaceAll(',', '.'));
    final radius = int.tryParse(_radiusCtrl.text.trim());
    if (_namaUnitCtrl.text.trim().isEmpty ||
        _bidangCtrl.text.trim().isEmpty ||
        _alamatCtrl.text.trim().isEmpty) {
      AdminUi.pesan(
        context,
        'Nama unit, bidang usaha, dan alamat wajib diisi.',
        error: true,
      );
      return;
    }
    if (lat == null || lng == null || radius == null || radius < 10) {
      AdminUi.pesan(
        context,
        'Latitude/longitude harus angka dan radius minimal 10 meter.',
        error: true,
      );
      return;
    }
    FocusScope.of(context).unfocus();
    await AdminUi.jalankan(context, () async {
      final (data, msg) = await AdminService.updatePerusahaan({
        'name': _namaUnitCtrl.text.trim(),
        'industry': _bidangCtrl.text.trim(),
        'address': _alamatCtrl.text.trim(),
        'latitude': lat,
        'longitude': lng,
        'attendance_radius_meters': radius,
        'work_start_time': _hm(_jamMasuk),
        'work_end_time': _hm(_jamPulang),
        // Fields that the mobile form does not edit are sent back unchanged so they are not cleared.
        'phone': ?_company['phone'],
        'email': ?_company['email'],
        'website': _websiteCtrl.text.trim(),
        'instagram_url': _instagramCtrl.text.trim(),
        'youtube_url': _youtubeCtrl.text.trim(),
        'facebook_url': _facebookCtrl.text.trim(),
        'description': ?_company['description'],
      });
      if (mounted) {
        setState(
          () => _isiPerusahaan(data['company'] as Map<String, dynamic>?),
        );
      }
      return msg;
    });
  }

  void _bukaModalTambah() {
    InfoPengumumanWidgets.showTambahInformasiModal(
      context: context,
      onSave: (newItem) async {
        final ok = await AdminUi.jalankan(
          context,
          () => AdminService.tambahPengumuman(
            judul: newItem['judul'],
            kategori: _kategori[newItem['kategori']] ?? 'general',
            isi: newItem['ringkasan'],
          ),
        );
        if (ok) _muat();
        return ok;
      },
    );
  }

  Future<void> _hapusPengumuman(int index) async {
    final item = _dataPengumuman[index];
    final ok = await AdminUi.konfirmasi(
      context,
      judul: 'Hapus Informasi?',
      isi: 'Apakah Anda yakin ingin menghapus "${item['judul']}"?',
      tombol: 'Hapus',
    );
    if (!ok || !mounted) return;
    if (await AdminUi.jalankan(
      context,
      () => AdminService.hapusPengumuman(item['id'] as int),
    )) {
      _muat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(
        context,
        currentRoute: 'pengumuman',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Informasi & Pengumuman Perusahaan',
            subtitle:
                'Kelola profil PLTU Adipala, koordinat geofencing absensi, tata tertib, dan prosedur K3',
            showBackButton: true,
            onBackTap: () => Navigator.pop(context),
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: _muat,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_memuat && _dataPengumuman.isEmpty) AdminUi.memuat(),
                    if (_error != null && _dataPengumuman.isEmpty)
                      AdminUi.gagal(_error!, _muat),
                    InfoPengumumanWidgets.buildProfilRadiusCard(
                      namaUnitCtrl: _namaUnitCtrl,
                      bidangCtrl: _bidangCtrl,
                      radiusCtrl: _radiusCtrl,
                      latCtrl: _latCtrl,
                      lngCtrl: _lngCtrl,
                      alamatCtrl: _alamatCtrl,
                      tautan: [
                        ('Website (https://...)', _websiteCtrl),
                        (
                          'Instagram (https://instagram.com/...)',
                          _instagramCtrl,
                        ),
                        ('YouTube (https://youtube.com/@...)', _youtubeCtrl),
                        ('Facebook (https://facebook.com/...)', _facebookCtrl),
                      ],
                      jamMasuk: _jamMasuk,
                      jamPulang: _jamPulang,
                      onPickJamMasuk: () => _pickTime(isMasuk: true),
                      onPickJamPulang: () => _pickTime(isMasuk: false),
                      onSavePengaturan: _simpanPengaturan,
                    ),
                    const SizedBox(height: 20),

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
          ),
        ],
      ),
    );
  }
}
