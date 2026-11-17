import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/pembimbing_service.dart';
import '../pembimbing_common.dart';
import '../dashboard/pembimbing_dashboard_widgets.dart';
import 'pembimbing_penilaian_widgets.dart';

/// ============================================================================
/// FILE: pembimbing_penilaian_page.dart
/// DESKRIPSI:
/// Halaman utama Menu "Penilaian Akhir Magang" untuk Pembimbing Lapangan
/// (Berdasarkan Gambar 1, Gambar 2, dan Gambar 3).
///
/// PANDUAN UNTUK FRONT-END PEMULA:
/// 1. StatefulWidget digunakan karena data di halaman ini bersifat dinamis
///    (dapat difilter, ditambah nilai baru, diubah/edit, dihapus, dan dipublikasikan).
/// 2. Data dummy awal disiapkan untuk menggambarkan kondisi rekap penilaian.
///    Jika data kosong, halaman otomatis menampilkan Empty State sesuai Gambar 1.
/// 3. Halaman ini terhubung dengan drawer sidebar utama pembimbing.
/// ============================================================================

class PembimbingPenilaianPage extends StatefulWidget {
  /// Buka form penilaian langsung untuk mahasiswa ini (dari halaman detail mahasiswa).
  final int? mahasiswaIdAwal;

  const PembimbingPenilaianPage({super.key, this.mahasiswaIdAwal});

  @override
  State<PembimbingPenilaianPage> createState() => _PembimbingPenilaianPageState();
}

class _PembimbingPenilaianPageState extends State<PembimbingPenilaianPage> {
  // Key Scaffold untuk membuka sidebar Drawer dari tombol Hamburger
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Filter State
  String _selectedStatus = 'Semua Status';
  DateTime? _selectedMonth;
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _statusList = [
    'Semua Status',
    'Draft',
    'Dipublikasikan',
  ];

  // Data penilaian dari API /pembimbing/nilai (diubah ke Map yang dipakai widget)
  List<Map<String, dynamic>>? _allDataPenilaian;
  List<Evaluasi> _evaluasi = [];
  ReferensiPembimbing? _referensi;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat().then((_) {
      if (widget.mahasiswaIdAwal != null && mounted) _bukaFormInputBaru();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final hasil = await Future.wait([
        PembimbingService.referensi(),
        PembimbingService.nilai(page: 1),
      ]);
      if (!mounted) return;
      _referensi = hasil[0] as ReferensiPembimbing;
      _evaluasi = (hasil[1] as Halaman<Evaluasi>).items;
      setState(() {
        _allDataPenilaian = _evaluasi.map(_keMap).toList();
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  // Kunci nilai di form mobile ↔ kriteria penilaian di database (dicocokkan dari nama kriteria)
  static const Map<String, String> _kunciKriteria = {
    'disiplin': 'nilaiKedisiplinan',
    'teknis': 'nilaiTeknis',
    'komunikasi': 'nilaiKomunikasi',
    'kerja sama': 'nilaiKerjaSama',
    'inisiatif': 'nilaiInisiatif',
    'tanggung': 'nilaiTanggungJawab',
  };

  String? _kunciUntuk(String namaKriteria) {
    final n = namaKriteria.toLowerCase();
    for (final e in _kunciKriteria.entries) {
      if (n.contains(e.key)) return e.value;
    }
    return null;
  }

  Map<String, dynamic> _keMap(Evaluasi e) {
    final mhs = _referensi?.mahasiswa.where((m) => m.id == e.pemilik?.id).toList();
    final data = <String, dynamic>{
      'id': e.id,
      'mahasiswaId': e.pemilik?.id,
      'nama': e.pemilik?.nama ?? '-',
      'nim': e.pemilik?.nim ?? '-',
      'divisi': e.pemilik?.universitas ?? (mhs != null && mhs.isNotEmpty ? mhs.first.universitas : null) ?? '-',
      'tglEvaluasi': e.tanggal?.toIso8601String().substring(0, 10) ?? '-',
      'penilai': e.evaluator?.nama ?? '-',
      'skorAkhir': e.totalNilai,
      'status': e.status == 'published' ? 'Dipublikasikan' : 'Draft',
      'catatanPeserta': e.catatan ?? '',
      'catatanInternal': e.catatanInternal ?? '',
    };
    for (final d in e.detail) {
      final kunci = _kunciUntuk(d.kriteria);
      if (kunci != null) data[kunci] = d.nilai;
    }
    return data;
  }

  /// Pilihan mahasiswa di form: label "Nama - NIM (Kampus)" seperti format form semula.
  List<Map<String, dynamic>> get _pilihanMahasiswa => (_referensi?.mahasiswa ?? [])
      .map((m) => {'id': m.id, 'label': '${m.nama} - ${m.nim} (${m.universitas ?? 'Bimbingan'})'})
      .toList();

  // ===========================================================================
  // FUNGSI FILTER DATA PENILAIAN
  // ===========================================================================
  /// Menyaring data berdasarkan Status Publikasi, Bulan Evaluasi, dan Nama/NIM Mahasiswa
  List<Map<String, dynamic>> get _filteredPenilaian {
    return (_allDataPenilaian ?? []).where((item) {
      // 1. Filter Status
      if (_selectedStatus != 'Semua Status' && item['status'] != _selectedStatus) {
        return false;
      }

      // 2. Filter Bulan Evaluasi
      if (_selectedMonth != null) {
        final tglStr = item['tglEvaluasi'] as String? ?? '';
        final parts = tglStr.split('-');
        if (parts.length >= 2) {
          final year = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          if (year != _selectedMonth!.year || month != _selectedMonth!.month) {
            return false;
          }
        }
      }

      // 3. Filter Pencarian Teks (Nama atau NIM)
      final query = _searchCtrl.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final nama = (item['nama'] as String? ?? '').toLowerCase();
        final nim = (item['nim'] as String? ?? '').toLowerCase();
        if (!nama.contains(query) && !nim.contains(query)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  bool get _isFiltered =>
      _selectedStatus != 'Semua Status' || _selectedMonth != null || _searchCtrl.text.isNotEmpty;

  void _resetFilter() {
    setState(() {
      _selectedStatus = 'Semua Status';
      _selectedMonth = null;
      _searchCtrl.clear();
    });
  }

  // ===========================================================================
  // DIALOG DAN PICKER
  // ===========================================================================
  Future<void> _pilihBulan() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime.now(),
      helpText: 'Pilih Bulan Penilaian',
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.adminCyan),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
      });
    }
  }

  // ===========================================================================
  // LOGIKA AKSI: INPUT NILAI BARU, EDIT, & PUBLIKASIKAN (disimpan ke server)
  // ===========================================================================
  /// Simpan form ke API. Kembalikan null jika berhasil, atau pesan error untuk ditampilkan di form.
  Future<String?> _simpan(Map<String, dynamic> data, bool publish) async {
    final kriteria = _referensi?.kriteria ?? [];
    final skor = <int, num>{};
    for (final k in kriteria) {
      final kunci = _kunciUntuk(k.nama);
      skor[k.id] = (data[kunci] as num?) ?? 0;
    }
    try {
      final (_, pesan) = await PembimbingService.simpanNilai(
        mahasiswaId: data['mahasiswaId'] as int,
        tanggal: DateTime.parse(data['tglEvaluasi'] as String),
        skor: skor,
        catatanPeserta: data['catatanPeserta'] as String?,
        catatanInternal: data['catatanInternal'] as String?,
        publikasi: publish,
      );
      if (mounted) {
        _tampilkanSnackBar(pesan);
        _muat();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  void _bukaForm({Map<String, dynamic>? item}) {
    if (_pilihanMahasiswa.isEmpty) {
      _tampilkanSnackBar('Belum ada mahasiswa bimbingan yang dapat dinilai.');
      return;
    }
    PembimbingPenilaianWidgets.showInputModal(
      context: context,
      initialData: item,
      daftarMahasiswa: _pilihanMahasiswa,
      mahasiswaIdAwal: widget.mahasiswaIdAwal,
      onSave: _simpan,
    );
  }

  /// Membuka Modal Input Nilai Baru (Gambar 2 & 3)
  void _bukaFormInputBaru() => _bukaForm();

  /// Membuka Modal Edit Nilai (Gambar 2 & 3)
  void _bukaFormEdit(Map<String, dynamic> item) => _bukaForm(item: item);

  /// Publikasikan Nilai yang Masih Berstatus Draft (kirim ulang nilai yang sama dengan action publish)
  void _publikasikanPenilaian(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.send_rounded, color: AppColors.adminCyan, size: 20),
            SizedBox(width: 8),
            Text('Publikasikan Nilai', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin mempublikasikan nilai untuk ${item['nama']} (${item['nim']})? Nilai akan tampil di dashboard mahasiswa.',
          style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final error = await _simpan(item, true);
              if (error != null && mounted) _tampilkanSnackBar(error);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.adminCyan,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Publikasikan'),
          ),
        ],
      ),
    );
  }

  void _tampilkanSnackBar(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  // Konfirmasi Logout Pembimbing
  void _confirmLogout() => PembimbingUi.keluar(context);

  @override
  Widget build(BuildContext context) {
    final listTampil = _filteredPenilaian;

    String? bulanText;
    if (_selectedMonth != null) {
      final bulanNama = [
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember'
      ][_selectedMonth!.month - 1];
      bulanText = '$bulanNama ${_selectedMonth!.year}';
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.scaffoldBackground,
      // Sidebar Drawer Terintegrasi dengan activeRoute: 'penilaian_magang'
      endDrawer: PembimbingDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'penilaian_magang',
        onLogout: _confirmLogout,
      ),
      body: Column(
        children: [
          // 1. Header PLN & Profil Kang Cihuy
          PembimbingPenilaianWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: PembimbingUi.namaAkun,
            role: AuthService.currentUser?.role ?? 'Pembimbing Lapangan',
          ),

          // 2. Konten Halaman Penilaian (Scrollable)
          Expanded(
            child: RefreshIndicator(
              color: AppColors.adminCyan,
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  // Kartu Arsip Rekap & Tombol Input Nilai Baru (Gambar 1)
                  PembimbingPenilaianWidgets.buildCardRekapHeader(
                    onInputBaru: _bukaFormInputBaru,
                  ),
                  const SizedBox(height: 14),

                  // Section Filter Data (Gambar 1)
                  PembimbingPenilaianWidgets.buildFilterSection(
                    context: context,
                    selectedStatus: _selectedStatus,
                    statusList: _statusList,
                    onStatusChanged: (val) {
                      if (val != null) setState(() => _selectedStatus = val);
                    },
                    selectedMonthText: bulanText,
                    onPickMonth: _pilihBulan,
                    searchCtrl: _searchCtrl,
                    onFilter: () => setState(() {}),
                    onReset: _resetFilter,
                    isFiltered: _isFiltered,
                  ),
                  const SizedBox(height: 16),

                  // Header List / Jumlah Data
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daftar Penilaian (${listTampil.length})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      if (listTampil.isNotEmpty)
                        Text(
                          'Geser opsi',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Kondisi: Jika kosong tampilkan Empty State (Gambar 1), jika ada tampilkan Kartu
                  if (_allDataPenilaian == null)
                    (_error != null ? PembimbingUi.gagal(_error!, _muat) : PembimbingUi.memuat())
                  else if (listTampil.isEmpty)
                    PembimbingPenilaianWidgets.buildEmptyState(
                      onInputBaru: _bukaFormInputBaru,
                    )
                  else
                    ...listTampil.map((item) {
                      return PembimbingPenilaianWidgets.buildPenilaianCard(
                        context: context,
                        data: item,
                        onDetail: () {
                          PembimbingPenilaianWidgets.showDetailModal(
                            context: context,
                            data: item,
                          );
                        },
                        onEdit: () => _bukaFormEdit(item),
                        onPublish: () => _publikasikanPenilaian(item),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
