import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../../../utils/formatters.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import '../pembimbing_common.dart';
import 'pembimbing_presensi_widgets.dart';

/// Attendance monitoring for the supervisor's students (/pembimbing/absensi).
/// Correction requests can be approved or rejected, as on the web.
class PembimbingPresensiPage extends StatefulWidget {
  const PembimbingPresensiPage({super.key});

  @override
  State<PembimbingPresensiPage> createState() => _PembimbingPresensiPageState();
}

class _PembimbingPresensiPageState extends State<PembimbingPresensiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late DateTime _selectedDate;
  String _selectedMahasiswa = 'Semua Bimbingan';
  String _selectedStatus = 'Semua Status';

  List<MhsRingkas> _bimbingan = [];
  List<String> get _listMahasiswa => [
    'Semua Bimbingan',
    ..._bimbingan.map((m) => '${m.nama} (${m.nim})'),
  ];

  // Filter label to attendance status in the database.
  static const Map<String, List<String>?> _statusFilter = {
    'Semua Status': null,
    'Hadir Tepat': ['present'],
    'Terlambat': ['late'],
    'Izin / Sakit': ['leave', 'sick'],
    'Tidak Hadir': ['absent'],
  };
  List<String> get _listStatus => _statusFilter.keys.toList();

  List<Absensi>? _dataPresensi;
  Map<String, dynamic> _statistik = {};
  List<KoreksiAbsensi> _koreksiMenunggu = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    final h = Fmt.nowWib();
    _selectedDate = DateTime(h.year, h.month, h.day);
    _muat();
  }

  Future<void> _muat() async {
    try {
      final hasil = await Future.wait([
        PembimbingService.referensi(),
        PembimbingService.presensi(tanggal: _selectedDate),
        PembimbingService.koreksi(status: 'submitted'),
      ]);
      if (!mounted) return;
      final presensi = hasil[1] as Halaman<Absensi>;
      setState(() {
        _bimbingan = (hasil[0] as ReferensiPembimbing).mahasiswa;
        _dataPresensi = presensi.items;
        _statistik = presensi.meta;
        _koreksiMenunggu = (hasil[2] as Halaman<KoreksiAbsensi>).items;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _confirmLogout() => PembimbingUi.keluar(context);

  void _handleFilterTap() {
    PembimbingUi.pesan(
      context,
      'Filter diterapkan: $_selectedStatus | $_selectedMahasiswa (${_filteredData.length} data)',
    );
  }

  List<Map<String, dynamic>> get _filteredData {
    final status = _statusFilter[_selectedStatus];
    final idx = _listMahasiswa.indexOf(_selectedMahasiswa);
    final mhsId = idx > 0 ? _bimbingan[idx - 1].id : null;

    return (_dataPresensi ?? [])
        .where(
          (a) =>
              (mhsId == null || a.pemilik?.id == mhsId) &&
              (status == null || status.contains(a.status)),
        )
        .map(PembimbingUi.presensi)
        .toList();
  }

  Future<void> _reviewKoreksi(KoreksiAbsensi k, bool setujui) async {
    final catatan = await PembimbingUi.mintaCatatan(
      context,
      judul: setujui ? 'Setujui koreksi presensi?' : 'Tolak koreksi presensi?',
      tombol: setujui ? 'Setujui' : 'Tolak',
      warna: setujui ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
    );
    if (catatan == null) return;
    try {
      final pesan = await PembimbingService.reviewKoreksi(
        k.id,
        setujui: setujui,
        catatan: catatan,
      );
      if (!mounted) return;
      PembimbingUi.pesan(context, pesan);
      _muat();
    } on ApiException catch (e) {
      if (mounted) PembimbingUi.pesan(context, e.message, error: true);
    }
  }

  Widget _kartuKoreksi(KoreksiAbsensi k) {
    final jam = [
      if (k.jamMasuk != null) 'Masuk ${k.jamMasuk}',
      if (k.jamPulang != null) 'Pulang ${k.jamPulang}',
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${k.pemilik?.nama ?? '-'} (${k.pemilik?.nim ?? '-'})',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${k.tanggal != null ? Fmt.tanggalPanjang(k.tanggal!) : '-'} · ${k.jenisLabel}${jam.isNotEmpty ? ' · $jam' : ''}',
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 6),
          Text(
            k.alasan,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF334155),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (k.lampiranUrl != null)
                TextButton.icon(
                  onPressed: () =>
                      PembimbingUi.bukaUrl(context, k.lampiranUrl!),
                  icon: const Icon(Icons.attach_file_rounded, size: 15),
                  label: const Text('Bukti', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: PembimbingUi.utama,
                  ),
                ),
              const Spacer(),
              OutlinedButton(
                onPressed: () => _reviewKoreksi(k, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                ),
                child: const Text('Tolak', style: TextStyle(fontSize: 12)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _reviewKoreksi(k, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                ),
                child: const Text('Setujui', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _stat(String kunci) => (_statistik[kunci] as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    final listTampil = _filteredData;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'presensi_koreksi',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          PembimbingPresensiWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: PembimbingUi.namaAkun,
            role: AuthService.currentUser?.role ?? 'Pembimbing Lapangan',
          ),

          Expanded(
            child: RefreshIndicator(
              color: PembimbingUi.utama,
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                children: [
                  // Four statistics cards for the selected date (as on the web).
                  PembimbingPresensiWidgets.buildStatCards(
                    totalBimbingan: _stat('total_mahasiswa'),
                    hadirTepat: _stat('hadir'),
                    terlambat: _stat('terlambat'),
                    izinSakit: _stat('izin'),
                  ),
                  const SizedBox(height: 16),

                  // Correction requests awaiting review.
                  if (_koreksiMenunggu.isNotEmpty) ...[
                    Text(
                      'Pengajuan Koreksi Menunggu Review (${_koreksiMenunggu.length})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._koreksiMenunggu.map(_kartuKoreksi),
                    const SizedBox(height: 6),
                  ],

                  PembimbingPresensiWidgets.buildFilterSection(
                    context: context,
                    selectedDate: _selectedDate,
                    selectedMahasiswa: _selectedMahasiswa,
                    listMahasiswa: _listMahasiswa,
                    selectedStatus: _selectedStatus,
                    listStatus: _listStatus,
                    onDateChanged: (val) {
                      setState(() => _selectedDate = val);
                      _muat();
                    },
                    onMahasiswaChanged: (val) => setState(
                      () => _selectedMahasiswa = val ?? 'Semua Bimbingan',
                    ),
                    onStatusChanged: (val) =>
                        setState(() => _selectedStatus = val ?? 'Semua Status'),
                    onFilterTap: _handleFilterTap,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Data Presensi Bimbingan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F7FA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${listTampil.length} Data',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00A2B9),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_dataPresensi == null)
                    (_error != null
                        ? PembimbingUi.gagal(_error!, _muat)
                        : PembimbingUi.memuat())
                  else if (listTampil.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Center(
                        child: Text(
                          'Tidak ada data presensi yang sesuai dengan filter.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    )
                  else
                    ...listTampil.map((item) {
                      return PembimbingPresensiWidgets.buildPresensiCard(
                        context: context,
                        item: item,
                        onTapDetail: () =>
                            PembimbingPresensiWidgets.showDetailPresensiModal(
                              context,
                              item,
                            ),
                      );
                    }),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
