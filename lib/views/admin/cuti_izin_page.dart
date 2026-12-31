import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/peserta.dart';
import '../../services/api_client.dart';
import '../../services/pembimbing_service.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'cuti_izin_widgets.dart';

/// Leave and permission review for all students (/admin/cuti). When a request
/// is approved the server updates attendance for the affected working days.
class CutiIzinPage extends StatefulWidget {
  const CutiIzinPage({super.key});

  @override
  State<CutiIzinPage> createState() => _CutiIzinPageState();
}

class _CutiIzinPageState extends State<CutiIzinPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = 'Semua Status';
  String _selectedJenis = 'Semua Jenis';
  final _searchCtrl = TextEditingController();

  // Display label to API value (same as the web).
  static const Map<String, String?> _statusFilter = {
    'Semua Status': null,
    'Menunggu Persetujuan': 'submitted',
    'Disetujui': 'approved',
    'Ditolak': 'rejected',
    'Dibatalkan': 'cancelled',
  };
  static const Map<String, String?> _jenisFilter = {
    'Semua Jenis': null,
    'Izin Sakit': 'sick_leave',
    'Izin Kegiatan Akademik': 'academic_leave',
    'Cuti Pribadi': 'personal_leave',
    'Izin Dinas / Resmi': 'official_permission',
    'Keadaan Darurat': 'emergency',
    'Lainnya': 'other',
  };
  List<String> get _listStatus => _statusFilter.keys.toList();
  List<String> get _listJenis => _jenisFilter.keys.toList();

  final List<Map<String, dynamic>> _dataPengajuan = [];
  Map<String, dynamic> _meta = {};
  bool _memuat = true;
  bool _adaLagi = false;
  int _page = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  static String _label(String status) => _statusFilter.entries
      .firstWhere(
        (e) => e.value == status,
        orElse: () => MapEntry(status, status),
      )
      .key;

  Map<String, dynamic> _baris(Cuti c) => {
    'id': c.id,
    'nim': c.pemilik?.nim ?? '-',
    'nama': c.pemilik?.nama ?? '-',
    'jenisIzin': c.jenisLabel,
    'periode': '${AdminUi.tanggal(c.mulai)} s.d. ${AdminUi.tanggal(c.selesai)}',
    'durasi': '${c.hari} Hari',
    'alasan': c.alasan,
    'kontakDarurat': c.kontakDarurat ?? '-',
    'bukti': c.lampiranUrl != null ? 'Lampiran tersedia' : '-',
    'buktiUrl': c.lampiranUrl,
    'status': _label(c.status),
    'statusKey': c.status,
    'catatan': c.catatanReview ?? '',
  };

  Future<void> _muat({bool lanjut = false}) async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final page = lanjut ? _page + 1 : 1;
      final h = await PembimbingService.cuti(
        page: page,
        status: _statusFilter[_selectedStatus],
        jenis: _jenisFilter[_selectedJenis],
        cari: _searchCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        if (!lanjut) _dataPengajuan.clear();
        _dataPengajuan.addAll(h.items.map(_baris));
        _meta = h.meta;
        _page = page;
        _adaLagi = h.adaLagi;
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
    _searchCtrl.dispose();
    super.dispose();
  }

  void _confirmLogout() => AdminUi.keluar(context);

  Future<void> _review(
    Map<String, dynamic> item,
    bool setujui,
    String catatan,
  ) async {
    final ok = await AdminUi.jalankan(
      context,
      () => PembimbingService.reviewCuti(
        item['id'] as int,
        setujui: setujui,
        catatan: catatan,
      ),
    );
    if (ok) _muat();
  }

  void _bukaModalVerifikasi(Map<String, dynamic> item) {
    final bisaDireview =
        item['statusKey'] == 'submitted' || item['statusKey'] == 'under_review';
    final catatanCtrl = TextEditingController(text: item['catatan'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.adminCyan,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Verifikasi Pengajuan: ${item['nama']}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Jenis: ${item['jenisIzin']} · Periode: ${item['periode']}'),
            const SizedBox(height: 4),
            Text(
              'Alasan: ${item['alasan']}',
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            if (item['buktiUrl'] != null)
              TextButton.icon(
                onPressed: () => AdminUi.bukaUrl(context, item['buktiUrl']),
                icon: const Icon(Icons.attach_file_rounded, size: 16),
                label: const Text('Lihat Bukti Pendukung'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.adminCyan,
                  padding: EdgeInsets.zero,
                ),
              ),
            const SizedBox(height: 14),

            if (!bisaDireview)
              Text(
                'Pengajuan ini sudah berstatus ${item['status']}${(item['catatan'] ?? '').isNotEmpty ? ' • Catatan: ${item['catatan']}' : ''}.',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF475569),
                ),
              )
            else ...[
              const Text(
                'Catatan Admin (Opsional)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: catatanCtrl,
                maxLines: 2,
                style: const TextStyle(fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Tuliskan catatan verifikasi izin...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _review(item, false, catatanCtrl.text);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.dangerRed,
                        side: const BorderSide(color: AppColors.dangerRed),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Tolak Izin'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _review(item, true, catatanCtrl.text);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Setujui Izin'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  int _stat(String kunci) => (_meta[kunci] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(
        context,
        currentRoute: 'cuti_izin',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Ketidakhadiran Mahasiswa',
            subtitle:
                'Verifikasi pengajuan ketidakhadiran: izin sakit, akademik, atau cuti pribadi. Izin yang disetujui otomatis memperbarui presensi.',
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
                    CutiIzinWidgets.buildStatCards(
                      menungguPersetujuan: _stat('pending'),
                      disetujui: _stat('approved'),
                      ditolak: _stat('rejected'),
                    ),
                    const SizedBox(height: 16),

                    CutiIzinWidgets.buildFilterCard(
                      selectedStatus: _selectedStatus,
                      listStatus: _listStatus,
                      selectedJenis: _selectedJenis,
                      listJenis: _listJenis,
                      searchCtrl: _searchCtrl,
                      onStatusChanged: (v) =>
                          setState(() => _selectedStatus = v ?? 'Semua Status'),
                      onJenisChanged: (v) =>
                          setState(() => _selectedJenis = v ?? 'Semua Jenis'),
                      onApply: () {
                        FocusScope.of(context).unfocus();
                        _muat();
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_memuat && _dataPengajuan.isEmpty) AdminUi.memuat(),
                    if (_error != null && _dataPengajuan.isEmpty)
                      AdminUi.gagal(_error!, _muat),

                    if (!_memuat || _dataPengajuan.isNotEmpty)
                      CutiIzinWidgets.buildDaftarPengajuanCard(
                        context: context,
                        items: _dataPengajuan,
                        onAksiTap: _bukaModalVerifikasi,
                      ),
                    if (_adaLagi)
                      Center(
                        child: TextButton.icon(
                          onPressed: _memuat ? null : () => _muat(lanjut: true),
                          icon: const Icon(Icons.expand_more, size: 18),
                          label: Text(
                            _memuat ? 'Memuat...' : 'Muat lebih banyak',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.adminCyan,
                          ),
                        ),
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
