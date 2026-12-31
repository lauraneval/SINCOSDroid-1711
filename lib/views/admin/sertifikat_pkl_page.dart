import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'sertifikat_pkl_widgets.dart';

class SertifikatPklPage extends StatefulWidget {
  const SertifikatPklPage({super.key});

  @override
  State<SertifikatPklPage> createState() => _SertifikatPklPageState();
}

class _SertifikatPklPageState extends State<SertifikatPklPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final _searchCtrl = TextEditingController();
  DateTime? _tglMulai;
  DateTime? _tglSelesai;
  String _selectedJurusan = 'Semua Jurusan';
  String _selectedUniversitas = 'Semua Universitas';
  String _selectedDivisi = 'Semua Divisi';
  String _selectedStatus = 'Semua Status';
  String _selectedJenisKelamin = 'Semua';
  String _selectedUrutan = 'Terbaru Ditambahkan';

  ReferensiAdmin? _ref;
  List<String> _nama(String semua, List<ItemRef>? data) => [
    semua,
    ...?data?.map((e) => e.nama),
  ];
  List<String> get _listJurusan => _nama('Semua Jurusan', _ref?.jurusan);
  List<String> get _listUniversitas =>
      _nama('Semua Universitas', _ref?.universitas);
  List<String> get _listDivisi => _nama('Semua Divisi', _ref?.divisi);

  final List<String> _listStatus = [
    'Semua Status',
    'Sertifikat Terbit',
    'Belum Terbit',
  ];

  final List<String> _listJenisKelamin = ['Semua', 'Laki-laki', 'Perempuan'];

  final List<String> _listUrutan = ['Terbaru Ditambahkan', 'Nama (A-Z)', 'NIM'];

  // Students who have completed their internship, mapped for the certificate widgets.
  final List<Map<String, dynamic>> _dataSertifikat = [];
  bool _memuat = true;
  String? _error;

  Map<String, dynamic> _baris(SertifikatMhs s) {
    final m = s.mahasiswa;
    final p = m.penempatan;
    return {
      'id': m.id,
      'nim': m.nim,
      'nama': m.nama,
      'universitas': m.universitas ?? '-',
      'jurusan': m.jurusan ?? '-',
      'divisi': p?.divisi ?? '-',
      'statusMagang': AdminUi.labelStatus(p?.status ?? 'Selesai Magang'),
      'tglMulai': p?.tanggalMulai,
      'tglSelesai': p?.tanggalSelesai,
      'idCard': s.idCardTerverifikasi ? 'Terverifikasi' : 'Belum Diverifikasi',
      'idCardOk': s.idCardTerverifikasi,
      'fileLaporan': s.laporanUrl != null
          ? 'Laporan sudah diunggah'
          : 'Belum ada laporan',
      'laporanUrl': s.laporanUrl,
      'sertifikatReady': s.terbit,
      'sertifikatUrl': s.sertifikatUrl,
      'tanggalTerbit': s.tanggalTerbit,
      'syarat': s.syaratTerpenuhi,
      'jenisKelamin': m.jenisKelamin ?? '-',
    };
  }

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      _ref ??= await AdminService.referensi();
      final semua = <SertifikatMhs>[];
      var page = 1;
      while (true) {
        final h = await AdminService.sertifikat(page: page);
        semua.addAll(h.items);
        if (!h.adaLagi || page >= 20) break;
        page++;
      }
      if (!mounted) return;
      setState(() {
        _dataSertifikat
          ..clear()
          ..addAll(semua.map(_baris));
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

  void _perbarui(SertifikatMhs s) {
    final i = _dataSertifikat.indexWhere((d) => d['id'] == s.mahasiswa.id);
    if (i >= 0) setState(() => _dataSertifikat[i] = _baris(s));
  }

  /// Runs a certificate action (upload or verification) and refreshes the row.
  Future<void> _aksi(Future<(SertifikatMhs, String)> Function() f) =>
      AdminUi.jalankan(context, () async {
        final (s, msg) = await f();
        _perbarui(s);
        return msg;
      });

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmLogout() => AdminUi.keluar(context);

  Future<void> _pickDate({required bool isMulai}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.adminCyan,
              onPrimary: Colors.white,
              onSurface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isMulai) {
          _tglMulai = picked;
        } else {
          _tglSelesai = picked;
        }
      });
    }
  }

  void _resetFilter() {
    setState(() {
      _searchCtrl.clear();
      _tglMulai = null;
      _tglSelesai = null;
      _selectedJurusan = 'Semua Jurusan';
      _selectedUniversitas = 'Semua Universitas';
      _selectedDivisi = 'Semua Divisi';
      _selectedStatus = 'Semua Status';
      _selectedJenisKelamin = 'Semua';
      _selectedUrutan = 'Terbaru Ditambahkan';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filter sertifikat berhasil di-reset'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataSertifikat.where((item) {
      final matchesSearch =
          q.isEmpty ||
          item['nama'].toString().toLowerCase().contains(q) ||
          item['nim'].toString().toLowerCase().contains(q) ||
          item['universitas'].toString().toLowerCase().contains(q);
      final matchesJurusan =
          _selectedJurusan == 'Semua Jurusan' ||
          item['jurusan'] == _selectedJurusan;
      final matchesUniv =
          _selectedUniversitas == 'Semua Universitas' ||
          item['universitas'] == _selectedUniversitas;
      final matchesDivisi =
          _selectedDivisi == 'Semua Divisi' ||
          item['divisi'] == _selectedDivisi;
      final matchesStatus =
          _selectedStatus == 'Semua Status' ||
          (item['sertifikatReady'] == true) ==
              (_selectedStatus == 'Sertifikat Terbit');
      final DateTime? mulai = item['tglMulai'];
      final DateTime? selesai = item['tglSelesai'];
      final matchesTgl =
          (_tglMulai == null ||
              (mulai != null && !mulai.isBefore(_tglMulai!))) &&
          (_tglSelesai == null ||
              (selesai != null && !selesai.isAfter(_tglSelesai!)));
      final matchesJk =
          _selectedJenisKelamin == 'Semua' ||
          item['jenisKelamin'] == _selectedJenisKelamin;

      return matchesSearch &&
          matchesJurusan &&
          matchesUniv &&
          matchesDivisi &&
          matchesStatus &&
          matchesJk &&
          matchesTgl;
    }).toList()..sort(
      (a, b) => switch (_selectedUrutan) {
        'Nama (A-Z)' => '${a['nama']}'.toLowerCase().compareTo(
          '${b['nama']}'.toLowerCase(),
        ),
        'NIM' => '${a['nim']}'.compareTo('${b['nim']}'),
        _ => (b['id'] as int).compareTo(a['id'] as int),
      },
    );
  }

  Future<void> _handleDownload(Map<String, dynamic> item) async {
    final id = item['id'] as int;
    if (item['sertifikatReady'] == true) {
      final pilih = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: AppColors.adminCyan),
              SizedBox(width: 8),
              Text('Sertifikat PKL'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Mahasiswa: ${item['nama']}'),
              Text('NIM: ${item['nim']}'),
              if (item['tanggalTerbit'] != null)
                Text('Terbit: ${AdminUi.tanggal(item['tanggalTerbit'])}'),
              const SizedBox(height: 10),
              const Text(
                'Sertifikat telah diterbitkan dan dikirim ke email mahasiswa.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'ganti'),
              child: const Text('Ganti File'),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(ctx, 'unduh'),
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text('Unduh'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.adminCyan,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
      if (!mounted || pilih == null) return;
      if (pilih == 'unduh') {
        return AdminUi.bukaUrl(context, item['sertifikatUrl']);
      }
    } else if (item['syarat'] != true) {
      final kurang = [
        if (item['laporanUrl'] == null) 'laporan akhir PKL belum diunggah',
        if (item['idCardOk'] != true) 'ID Card belum diverifikasi',
      ].join(' dan ');
      AdminUi.pesan(
        context,
        'Sertifikat belum dapat diterbitkan: $kurang. Buka "File Laporan" untuk melengkapi.',
        error: true,
      );
      return;
    }
    final berkas = await AdminUi.pilihBerkas(
      context,
      ekstensi: ['pdf', 'jpg', 'jpeg', 'png'],
      maksMb: 5,
    );
    if (berkas == null || !mounted) return;
    await _aksi(() => AdminService.uploadSertifikat(id, berkas));
  }

  // "File Laporan": view or upload the report and verify the ID card.
  void _handleViewLaporan(Map<String, dynamic> item) {
    final id = item['id'] as int;
    final adaLaporan = item['laporanUrl'] != null;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  color: AppColors.adminCyan,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Laporan Akhir PKL: ${item['nama']}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('File: ${item['fileLaporan']}'),
            Text('Divisi: ${item['divisi']}'),
            Text('ID Card PKL: ${item['idCard']}'),
            const SizedBox(height: 20),
            if (adaLaporan) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    AdminUi.bukaUrl(context, item['laporanUrl']);
                  },
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('Lihat Dokumen Laporan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminCyan,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final berkas = await AdminUi.pilihBerkas(
                    context,
                    ekstensi: ['pdf'],
                    maksMb: 10,
                  );
                  if (berkas != null && mounted) {
                    await _aksi(() => AdminService.uploadLaporan(id, berkas));
                  }
                },
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: Text(
                  adaLaporan
                      ? 'Ganti Laporan (PDF maks 10MB)'
                      : 'Upload Laporan (PDF maks 10MB)',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.adminCyan,
                  side: const BorderSide(color: AppColors.adminCyan),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (item['idCardOk'] != true) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    if (!adaLaporan) {
                      AdminUi.pesan(
                        context,
                        'Mahasiswa harus mengupload laporan terlebih dahulu.',
                        error: true,
                      );
                      return;
                    }
                    _aksi(() => AdminService.verifikasiIdCard(id));
                  },
                  icon: const Icon(Icons.badge_outlined, size: 16),
                  label: const Text('Verifikasi ID Card'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF10B981),
                    side: const BorderSide(color: Color(0xFF10B981)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(
        context,
        currentRoute: 'sertifikat',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Sertifikat Mahasiswa',
            subtitle:
                'Kelola laporan, verifikasi ID Card, dan penerbitan sertifikat PKL',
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
                    if (_memuat && _dataSertifikat.isEmpty) AdminUi.memuat(),
                    if (_error != null && _dataSertifikat.isEmpty)
                      AdminUi.gagal(_error!, _muat),
                    SertifikatPklWidgets.buildFilterCard(
                      searchCtrl: _searchCtrl,
                      tglMulai: _tglMulai,
                      tglSelesai: _tglSelesai,
                      selectedJurusan: _selectedJurusan,
                      selectedUniversitas: _selectedUniversitas,
                      selectedDivisi: _selectedDivisi,
                      selectedStatus: _selectedStatus,
                      selectedJenisKelamin: _selectedJenisKelamin,
                      selectedUrutan: _selectedUrutan,
                      listJurusan: _listJurusan,
                      listUniversitas: _listUniversitas,
                      listDivisi: _listDivisi,
                      listStatus: _listStatus,
                      listJenisKelamin: _listJenisKelamin,
                      listUrutan: _listUrutan,
                      onPickMulai: () => _pickDate(isMulai: true),
                      onPickSelesai: () => _pickDate(isMulai: false),
                      onJurusanChanged: (v) => setState(
                        () => _selectedJurusan = v ?? 'Semua Jurusan',
                      ),
                      onUniversitasChanged: (v) => setState(
                        () => _selectedUniversitas = v ?? 'Semua Universitas',
                      ),
                      onDivisiChanged: (v) =>
                          setState(() => _selectedDivisi = v ?? 'Semua Divisi'),
                      onStatusChanged: (v) =>
                          setState(() => _selectedStatus = v ?? 'Semua Status'),
                      onJkChanged: (v) =>
                          setState(() => _selectedJenisKelamin = v ?? 'Semua'),
                      onUrutanChanged: (v) => setState(
                        () => _selectedUrutan = v ?? 'Terbaru Ditambahkan',
                      ),
                      onReset: _resetFilter,
                      onApply: () => setState(() {}),
                    ),
                    const SizedBox(height: 20),

                    SertifikatPklWidgets.buildDataCard(
                      context: context,
                      items: filtered,
                      onDownload: _handleDownload,
                      onViewLaporan: _handleViewLaporan,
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
