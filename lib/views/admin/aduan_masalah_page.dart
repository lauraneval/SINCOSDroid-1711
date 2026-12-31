import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/peserta.dart';
import '../../services/api_client.dart';
import '../../services/pembimbing_service.dart';
import '../../utils/formatters.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'aduan_masalah_widgets.dart';

/// Complaint handling for all students (/admin/aduan): responses, status and internal notes.
class AduanMasalahPage extends StatefulWidget {
  const AduanMasalahPage({super.key});

  @override
  State<AduanMasalahPage> createState() => _AduanMasalahPageState();
}

class _AduanMasalahPageState extends State<AduanMasalahPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedStatus = 'Semua Status';
  String _selectedPrioritas = 'Semua Prioritas';
  final _searchCtrl = TextEditingController();

  static const Map<String, String?> _statusFilter = {
    'Semua Status': null,
    'Baru': 'submitted',
    'Sedang Ditangani': 'in_progress',
    'Menunggu Respon Peserta': 'waiting_for_participant',
    'Selesai': 'resolved',
    'Ditutup': 'closed',
    'Ditolak': 'rejected',
  };
  static const Map<String, String?> _prioritasFilter = {
    'Semua Prioritas': null,
    'Mendesak': 'urgent',
    'Tinggi': 'high',
    'Sedang': 'medium',
    'Rendah': 'low',
  };
  // Response statuses, same as the web response form.
  static const Map<String, String> _statusTanggapan = {
    'in_progress': 'Sedang Ditangani',
    'waiting_for_participant': 'Menunggu Respon Peserta',
    'resolved': 'Selesai Ditangani',
    'closed': 'Aduan Ditutup',
    'rejected': 'Ditolak',
  };
  List<String> get _listStatus => _statusFilter.keys.toList();
  List<String> get _listPrioritas => _prioritasFilter.keys.toList();

  final List<Map<String, dynamic>> _dataAduan = [];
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

  /// Maps an API status to the card label (New / In progress / resolved).
  static String _label(String s) => switch (s) {
    'submitted' || 'verified' => 'Baru',
    'in_progress' || 'waiting_for_participant' => 'Sedang Ditangani',
    'resolved' || 'closed' => 'Selesai',
    'rejected' => 'Ditolak',
    _ => s,
  };

  Map<String, dynamic> _baris(Aduan a) {
    final publik = a.balasan.where((b) => !b.catatanInternal).toList();
    return {
      'id': a.id,
      'noAduan': a.nomor,
      'nim': a.pemilik?.nim ?? '-',
      'nama': a.pemilik?.nama ?? '-',
      'kategori': a.kategoriLabel,
      'prioritas': a.prioritasLabel,
      'judul': a.judul,
      'deskripsi': a.deskripsi,
      'bukti': a.lampiranUrl != null ? 'Lampiran tersedia' : '-',
      'buktiUrl': a.lampiranUrl,
      'status': _label(a.status),
      'statusKey': a.status,
      'statusLabel': a.statusLabel,
      'tanggapan': publik.isNotEmpty ? publik.last.pesan : '',
    };
  }

  Future<void> _muat({bool lanjut = false}) async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final page = lanjut ? _page + 1 : 1;
      final h = await PembimbingService.aduan(
        page: page,
        status: _statusFilter[_selectedStatus],
        prioritas: _prioritasFilter[_selectedPrioritas],
        cari: _searchCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        if (!lanjut) _dataAduan.clear();
        _dataAduan.addAll(h.items.map(_baris));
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

  Future<void> _bukaModalTindakLanjut(Map<String, dynamic> item) async {
    // Full response history, including internal notes, from the complaint detail.
    Aduan? detail;
    try {
      detail = await PembimbingService.detailAduan(item['id'] as int);
    } on ApiException catch (e) {
      if (mounted) AdminUi.pesan(context, e.message, error: true);
      return;
    }
    if (!mounted) return;

    final selesai = [
      'resolved',
      'closed',
      'rejected',
    ].contains(item['statusKey']);
    String currentStatus = _statusTanggapan.containsKey(item['statusKey'])
        ? item['statusKey']
        : 'in_progress';
    bool internal = false;
    bool mengirim = false;
    final tanggapanCtrl = TextEditingController();
    final riwayat = detail.balasan;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.handyman_outlined,
                      color: AppColors.adminCyan,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tindak Lanjut: ${item['noAduan']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Pelapor: ${item['nama']} (${item['nim']}) · Kategori: ${item['kategori']}',
                ),
                const SizedBox(height: 4),
                Text(
                  'Judul: ${item['judul']}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Status saat ini: ${item['statusLabel']} · Prioritas: ${item['prioritas']}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                if (item['buktiUrl'] != null)
                  TextButton.icon(
                    onPressed: () => AdminUi.bukaUrl(context, item['buktiUrl']),
                    icon: const Icon(Icons.attach_file_rounded, size: 16),
                    label: const Text('Lihat Lampiran Aduan'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.adminCyan,
                      padding: EdgeInsets.zero,
                    ),
                  ),
                const SizedBox(height: 10),

                const Text(
                  'Riwayat Tanggapan',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                if (riwayat.isEmpty)
                  const Text(
                    'Belum ada tanggapan.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  )
                else
                  ...riwayat.map(
                    (b) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: b.catatanInternal
                            ? const Color(0xFFFFFBEB)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: b.catatanInternal
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${b.penulis}${b.rolePenulis != null ? ' (${b.rolePenulis})' : ''}${b.catatanInternal ? ' • Catatan Internal' : ''}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF475569),
                            ),
                          ),
                          if (b.waktu != null)
                            Text(
                              '${Fmt.tanggalPendek(b.waktu!)} ${Fmt.jam(b.waktu!)} WIB',
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          const SizedBox(height: 3),
                          Text(
                            b.pesan,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),

                if (selesai)
                  Text(
                    'Aduan sudah berstatus ${item['statusLabel']} dan tidak dapat ditanggapi lagi.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF475569),
                    ),
                  )
                else ...[
                  const Text(
                    'Status Penanganan',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: currentStatus,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    items: _statusTanggapan.entries
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.key,
                            child: Text(s.value),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => currentStatus = val);
                    },
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Tanggapan Resmi / Catatan Solusi',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: tanggapanCtrl,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      hintText:
                          'Tuliskan tindakan perbaikan atau tindak lanjut yang telah dilakukan...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  CheckboxListTile(
                    value: internal,
                    onChanged: (v) =>
                        setModalState(() => internal = v ?? false),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: AppColors.adminCyan,
                    title: const Text(
                      'Catatan internal (tidak terlihat oleh peserta)',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ),
                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: mengirim
                          ? null
                          : () async {
                              if (tanggapanCtrl.text.trim().isEmpty) {
                                AdminUi.pesan(
                                  this.context,
                                  'Tanggapan wajib diisi.',
                                  error: true,
                                );
                                return;
                              }
                              setModalState(() => mengirim = true);
                              try {
                                final (
                                  _,
                                  msg,
                                ) = await PembimbingService.balasAduan(
                                  item['id'] as int,
                                  pesan: tanggapanCtrl.text,
                                  status: currentStatus,
                                  internal: internal,
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (!mounted) return;
                                AdminUi.pesan(this.context, msg);
                                _muat();
                              } on ApiException catch (e) {
                                if (ctx.mounted) {
                                  setModalState(() => mengirim = false);
                                }
                                if (mounted) {
                                  AdminUi.pesan(
                                    this.context,
                                    e.message,
                                    error: true,
                                  );
                                }
                              }
                            },
                      icon: mengirim
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check, size: 16),
                      label: Text(
                        mengirim ? 'Mengirim...' : 'Simpan Tindak Lanjut',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.adminCyan,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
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
        currentRoute: 'aduan',
      ),
      body: Column(
        children: [
          AdminDashboardWidgets.buildHeader(
            context: context,
            onLogoutTap: _confirmLogout,
            scaffoldKey: _scaffoldKey,
            title: 'Penanganan Aduan Masalah',
            subtitle:
                'Tindak lanjuti kendala teknis, lingkungan kerja, K3, dan administrasi dari peserta',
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
                    AduanMasalahWidgets.buildStatCards(
                      aduanBaru: _stat('pending'),
                      sedangDitangani: _stat('in_progress'),
                      aduanSelesai: _stat('resolved'),
                    ),
                    const SizedBox(height: 16),

                    AduanMasalahWidgets.buildFilterCard(
                      selectedStatus: _selectedStatus,
                      listStatus: _listStatus,
                      selectedPrioritas: _selectedPrioritas,
                      listPrioritas: _listPrioritas,
                      searchCtrl: _searchCtrl,
                      onStatusChanged: (v) =>
                          setState(() => _selectedStatus = v ?? 'Semua Status'),
                      onPrioritasChanged: (v) => setState(
                        () => _selectedPrioritas = v ?? 'Semua Prioritas',
                      ),
                      onApply: () {
                        FocusScope.of(context).unfocus();
                        _muat();
                      },
                    ),
                    const SizedBox(height: 20),

                    if (_memuat && _dataAduan.isEmpty) AdminUi.memuat(),
                    if (_error != null && _dataAduan.isEmpty)
                      AdminUi.gagal(_error!, _muat),

                    if (!_memuat || _dataAduan.isNotEmpty)
                      AduanMasalahWidgets.buildDaftarAduanCard(
                        context: context,
                        items: _dataAduan,
                        onTindakLanjutTap: _bukaModalTindakLanjut,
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
