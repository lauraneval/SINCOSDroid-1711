import 'package:flutter/material.dart';
import '../../utils/formatters.dart';
import '../../constants/app_colors.dart';
import '../../models/peserta.dart';
import '../../services/api_client.dart';
import '../../services/pembimbing_service.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'nilai_harian_widgets.dart';
import 'sertifikat_penilaian_sheet.dart';

/// Evaluations for all students (/admin/nilai): list, draft and publish.
class NilaiHarianPage extends StatefulWidget {
  const NilaiHarianPage({super.key});

  @override
  State<NilaiHarianPage> createState() => _NilaiHarianPageState();
}

class _NilaiHarianPageState extends State<NilaiHarianPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = 'Semua Status';
  DateTime? _selectedBulan;
  final _searchCtrl = TextEditingController();

  static const Map<String, String?> _statusFilter = {
    'Semua Status': null,
    'Dipublikasikan': 'published',
    'Draf / Belum Publikasi': 'draft',
  };
  List<String> get _listStatus => _statusFilter.keys.toList();

  ReferensiPembimbing? _ref;
  List<String> get _listMahasiswa =>
      _ref?.mahasiswa.map((m) => '${m.nama} - ${m.nim}').toList() ?? [];

  final List<Evaluasi> _dataNilai = [];
  bool _memuat = true;
  bool _adaLagi = false;
  int _page = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat({bool lanjut = false}) async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      _ref ??= await PembimbingService.referensi(segarkan: true);
      final page = lanjut ? _page + 1 : 1;
      final h = await PembimbingService.nilai(
        page: page,
        status: _statusFilter[_selectedStatus],
      );
      if (!mounted) return;
      setState(() {
        if (!lanjut) _dataNilai.clear();
        _dataNilai.addAll(h.items);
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

  Future<void> _pickBulan() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBulan ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      helpText: 'Pilih tanggal (difilter per bulan)',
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
    // Cancelling clears the month filter.
    setState(() => _selectedBulan = picked);
  }

  Map<String, dynamic> _baris(Evaluasi e) => {
    'id': e.id,
    'nama': e.pemilik?.nama ?? '-',
    'nim': e.pemilik?.nim ?? '-',
    'tanggal': e.tanggal != null
        ? '${e.tanggal!.day.toString().padLeft(2, '0')}/${e.tanggal!.month.toString().padLeft(2, '0')}/${e.tanggal!.year}'
        : '-',
    'penilai': e.evaluator?.nama ?? '-',
    'skor': e.totalNilai,
    'status': e.status == 'published'
        ? 'Dipublikasikan'
        : 'Draf / Belum Publikasi',
    'catatan': (e.catatan ?? '').isEmpty ? '-' : e.catatan,
  };

  /// Saves the input modal through the API (draft or publish). Returns false on
  /// failure so the modal stays open.
  Future<bool> _simpan(Map<String, dynamic> data) async {
    final idx = _listMahasiswa.indexOf(data['mahasiswaTerpilih'] as String);
    if (idx < 0 || _ref == null) return false;
    final komponen = data['komponen'] as Map<String, dynamic>;
    final skor = <int, num>{};
    for (final k in _ref!.kriteria) {
      final n = k.nama.toLowerCase();
      final kunci = komponen.keys.where((key) => n.contains(key)).firstOrNull;
      skor[k.id] = (komponen[kunci] as num?) ?? 0;
    }
    try {
      final (_, msg) = await PembimbingService.simpanNilai(
        mahasiswaId: _ref!.mahasiswa[idx].id,
        tanggal: data['tanggalEvaluasi'] as DateTime,
        skor: skor,
        catatanPeserta: (data['catatan'] as String).isEmpty
            ? null
            : data['catatan'],
        catatanInternal: (data['catatanInternal'] as String).isEmpty
            ? null
            : data['catatanInternal'],
        publikasi: data['publikasi'] == true,
      );
      if (mounted) {
        AdminUi.pesan(context, msg);
        _muat();
      }
      return true;
    } on ApiException catch (e) {
      // Use a dialog so the message is not hidden behind the input modal.
      if (mounted) {
        await showDialog(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Gagal menyimpan nilai'),
            content: Text(e.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      return false;
    }
  }

  void _bukaModalInput() {
    if (_listMahasiswa.isEmpty) {
      AdminUi.pesan(
        context,
        'Belum ada data mahasiswa untuk dinilai.',
        error: true,
      );
      return;
    }
    NilaiHarianWidgets.showInputNilaiModal(
      context: context,
      listMahasiswa: _listMahasiswa,
      onSave: _simpan,
    );
  }

  void _bukaDetail(Map<String, dynamic> item) {
    final e = _dataNilai.where((x) => x.id == item['id']).firstOrNull;
    if (e == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Nilai ${item['nama']}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tanggal: ${item['tanggal']} • Penilai: ${item['penilai']}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              Text(
                'Status: ${item['status']}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 10),
              ...e.detail.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${d.kriteria}${d.bobot != null ? ' (${d.bobot}%)' : ''}',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                      Text(
                        d.nilai.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.adminCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Nilai Akhir',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    Fmt.skor(e.totalNilai),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.adminCyan,
                    ),
                  ),
                ],
              ),
              if ((e.catatan ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Catatan untuk peserta: ${e.catatan}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
              if ((e.catatanInternal ?? '').isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Catatan internal: ${e.catatanInternal}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF92400E),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          // Certificates are issued by the admin once the final evaluation is published.
          if (e.status == 'published' && e.pemilik != null)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                SertifikatPenilaianSheet.buka(
                  context,
                  mahasiswaId: e.pemilik!.id,
                  nama: e.pemilik!.nama,
                );
              },
              icon: const Icon(Icons.workspace_premium_rounded, size: 18),
              label: const Text('Sertifikat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.adminCyan,
                foregroundColor: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredItems {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _dataNilai
        .where(
          (e) =>
              _selectedBulan == null ||
              (e.tanggal != null &&
                  e.tanggal!.year == _selectedBulan!.year &&
                  e.tanggal!.month == _selectedBulan!.month),
        )
        .map(_baris)
        .where(
          (item) =>
              q.isEmpty ||
              item['nama'].toString().toLowerCase().contains(q) ||
              item['nim'].toString().toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: AdminDashboardWidgets.buildDrawer(
        context,
        currentRoute: 'nilai_harian',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Penilaian Akhir Magang',
            subtitle:
                'Input nilai evaluasi keseluruhan mahasiswa di akhir masa kontrak PKL',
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
                    NilaiHarianWidgets.buildHeaderCard(
                      onInputBaruTap: _bukaModalInput,
                    ),
                    const SizedBox(height: 16),

                    NilaiHarianWidgets.buildFilterCard(
                      selectedStatus: _selectedStatus,
                      listStatus: _listStatus,
                      selectedBulan: _selectedBulan,
                      searchCtrl: _searchCtrl,
                      onStatusChanged: (v) =>
                          setState(() => _selectedStatus = v ?? 'Semua Status'),
                      onPickBulan: _pickBulan,
                      onApply: () {
                        FocusScope.of(context).unfocus();
                        _muat();
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_memuat && _dataNilai.isEmpty) AdminUi.memuat(),
                    if (_error != null && _dataNilai.isEmpty)
                      AdminUi.gagal(_error!, _muat),

                    if (!_memuat || _dataNilai.isNotEmpty)
                      NilaiHarianWidgets.buildDaftarNilaiCard(
                        context: context,
                        items: filtered,
                        onInputBaruTap: _bukaModalInput,
                        onDetailTap: _bukaDetail,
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
