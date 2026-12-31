import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/pembimbing_service.dart';
import '../../../utils/formatters.dart';
import '../pembimbing_common.dart';
import '../penilaian/pembimbing_penilaian_page.dart';

/// Supervised student details, matching the supervisor's student page on the
/// web: attendance statistics, the last 10 attendance and logbook entries, and
/// the evaluation history.
class DetailMahasiswaBimbinganPage extends StatefulWidget {
  final int id;

  /// 0 = attendance, 1 = logbook, 2 = evaluations
  final int tabAwal;

  const DetailMahasiswaBimbinganPage({
    super.key,
    required this.id,
    this.tabAwal = 0,
  });

  @override
  State<DetailMahasiswaBimbinganPage> createState() =>
      _DetailMahasiswaBimbinganPageState();
}

class _DetailMahasiswaBimbinganPageState
    extends State<DetailMahasiswaBimbinganPage> {
  DetailMahasiswaBimbingan? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final d = await PembimbingService.detailMahasiswa(widget.id);
      if (mounted) {
        setState(() {
          _data = d;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Widget _stat(String label, String nilai, Color warna) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: warna.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            nilai,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B)),
          ),
        ],
      ),
    ),
  );

  Widget _kartu({required Widget child}) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: child,
  );

  Widget _badge(String status, String label) {
    final warna = switch (status) {
      'approved' || 'present' || 'published' => const Color(0xFF16A34A),
      'submitted' || 'under_review' => const Color(0xFF0284C7),
      'revision_required' || 'late' || 'draft' => const Color(0xFFD97706),
      'rejected' || 'absent' => const Color(0xFFDC2626),
      _ => const Color(0xFF64748B),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: warna,
        ),
      ),
    );
  }

  Widget _kosong(String teks) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Center(
      child: Text(
        teks,
        style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
      ),
    ),
  );

  Widget _tabPresensi(List<Absensi> list) => list.isEmpty
      ? _kosong('Belum ada riwayat presensi.')
      : ListView(
          padding: const EdgeInsets.all(14),
          children: list
              .map(
                (a) => _kartu(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.tanggal != null
                                  ? Fmt.tanggalPanjang(a.tanggal!)
                                  : '-',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Masuk ${a.checkInAt != null ? Fmt.jam(a.checkInAt!) : '--:--'} · Pulang ${a.checkOutAt != null ? Fmt.jam(a.checkOutAt!) : '--:--'}'
                              '${a.terlambat ? ' · telat ${a.menitTerlambat} mnt' : ''}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _badge(a.status, a.statusLabel),
                    ],
                  ),
                ),
              )
              .toList(),
        );

  Widget _tabLogbook(List<Logbook> list) => list.isEmpty
      ? _kosong('Belum ada logbook.')
      : ListView(
          padding: const EdgeInsets.all(14),
          children: list
              .map(
                (l) => _kartu(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.tanggal != null
                                  ? Fmt.tanggalPanjang(l.tanggal!)
                                  : '-',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                          _badge(l.status, l.statusLabel),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l.judul,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l.aktivitas,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );

  Widget _tabNilai(List<Evaluasi> list) => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    PembimbingPenilaianPage(mahasiswaIdAwal: widget.id),
              ),
            );
            if (mounted) _muat();
          },
          icon: const Icon(Icons.star_outline_rounded, size: 18),
          label: const Text('Beri / Kelola Penilaian'),
          style: ElevatedButton.styleFrom(
            backgroundColor: PembimbingUi.utama,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (list.isEmpty) _kosong('Belum ada penilaian.'),
      ...list.map(
        (e) => _kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.tanggal != null ? Fmt.tanggalPanjang(e.tanggal!) : '-',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _badge(
                    e.status,
                    e.status == 'published' ? 'Dipublikasikan' : 'Draft',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Nilai akhir: ${Fmt.skor(e.totalNilai)} (Predikat ${Evaluasi.predikat(e.totalNilai)})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: PembimbingUi.utama,
                ),
              ),
              for (final d in e.detail)
                Text(
                  '• ${d.kriteria}: ${d.nilai.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF475569),
                  ),
                ),
              if ((e.catatan ?? '').isNotEmpty)
                Text(
                  'Catatan: ${e.catatan}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final m = d?.mahasiswa;

    return DefaultTabController(
      length: 3,
      initialIndex: widget.tabAwal,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 0,
          title: Text(
            m?.nama ?? 'Detail Mahasiswa',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            labelColor: PembimbingUi.utama,
            indicatorColor: PembimbingUi.utama,
            unselectedLabelColor: Color(0xFF64748B),
            tabs: [
              Tab(text: 'Presensi'),
              Tab(text: 'Logbook'),
              Tab(text: 'Penilaian'),
            ],
          ),
        ),
        body: d == null
            ? (_error != null
                  ? PembimbingUi.gagal(_error!, _muat)
                  : PembimbingUi.memuat())
            : Column(
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NIM ${m!.nim} · ${m.universitas ?? '-'} · ${m.penempatan?.divisi ?? '-'}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _stat(
                              'Presensi',
                              '${d.stats['total_presensi'] ?? 0}',
                              PembimbingUi.utama,
                            ),
                            const SizedBox(width: 6),
                            _stat(
                              'Hadir',
                              '${d.stats['total_hadir'] ?? 0}',
                              const Color(0xFF16A34A),
                            ),
                            const SizedBox(width: 6),
                            _stat(
                              'Terlambat',
                              '${d.stats['total_terlambat'] ?? 0}',
                              const Color(0xFFD97706),
                            ),
                            const SizedBox(width: 6),
                            _stat(
                              'Rata Nilai',
                              d.stats['rata_rata_nilai']?.toString() ?? '-',
                              const Color(0xFF7C3AED),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _tabPresensi(d.presensi),
                        _tabLogbook(d.logbook),
                        _tabNilai(d.evaluasi),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
