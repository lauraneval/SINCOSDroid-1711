import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../constants/app_colors.dart';
import '../../../models/peserta.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../services/lokasi_service.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../../../utils/lampiran.dart';
import '../dashboard/user_dashboard_widgets.dart';
import '../user_common.dart';
import 'user_presensi_widgets.dart';
import 'user_selfie_presensi.dart';

/// Attendance and corrections. Check-in and check-out use GPS with the same
/// geofence as the web, plus a selfie when the office policy requires one.

class UserPresensiPage extends StatefulWidget {
  const UserPresensiPage({super.key});

  @override
  State<UserPresensiPage> createState() => _UserPresensiPageState();
}

class _UserPresensiPageState extends State<UserPresensiPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scroll = ScrollController();

  AbsensiHariIni? _status;
  RingkasanPeserta? _ringkasan;
  String? _error;
  InfoGps _gps = const InfoGps(mencari: true);
  Position? _posisi;
  bool _memproses = false;

  // Attendance selfie (as on the web): required for check-in, optional for
  // check-out. The task note is optional.
  Uint8List? _selfieMasuk;
  Uint8List? _selfiePulang;
  final _catatanCtrl = TextEditingController();

  final List<Absensi> _riwayat = [];
  int _page = 1;
  bool _adaLagi = true;
  bool _memuatRiwayat = false;
  List<KoreksiAbsensi> _koreksi = [];
  int _totalKoreksi = 0;

  // The month filter is sent to the server as on the web; status is filtered locally.
  String _selectedStatus = 'Semua Status';
  DateTime? _filterBulan;
  final List<String> _statusList = ['Semua Status', 'Hadir', 'Terlambat'];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _muatRiwayat();
      }
    });
    _muatSemua();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatSemua() async {
    _perbaruiGps();
    try {
      final hasil = await Future.wait([
        PresensiService.hariIni(),
        PesertaService.dashboard(),
        PresensiService.daftarKoreksi(),
      ]);
      if (!mounted) return;
      final koreksi = hasil[2] as Halaman<KoreksiAbsensi>;
      setState(() {
        _status = hasil[0] as AbsensiHariIni;
        _ringkasan = (hasil[1] as DashboardPeserta).ringkasan;
        _koreksi = koreksi.items;
        _totalKoreksi = koreksi.total;
        _error = null;
      });
      if (_status != null) _hitungJarak();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
    await _muatUlangRiwayat();
  }

  Future<void> _muatUlangRiwayat() async {
    while (_memuatRiwayat) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    setState(() {
      _riwayat.clear();
      _page = 1;
      _adaLagi = true;
    });
    await _muatRiwayat();
  }

  Future<void> _muatRiwayat() async {
    if (_memuatRiwayat || !_adaLagi) return;
    setState(() => _memuatRiwayat = true);
    try {
      final halaman = await PresensiService.riwayat(
        page: _page,
        bulan: _filterBulan?.month,
        tahun: _filterBulan?.year,
      );
      if (!mounted) return;
      setState(() {
        _riwayat.addAll(halaman.items);
        _adaLagi = halaman.adaLagi;
        _page++;
      });
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _memuatRiwayat = false);
    }
  }

  Future<void> _perbaruiGps() async {
    if (!_gps.mencari) setState(() => _gps = const InfoGps(mencari: true));
    try {
      _posisi = await LokasiService.posisiSaatIni();
      _hitungJarak();
    } on LokasiException catch (e) {
      if (mounted) {
        setState(
          () => _gps = InfoGps(
            error: e.message,
            bukaPengaturan: e.bukaPengaturan,
          ),
        );
      }
    }
  }

  void _hitungJarak() {
    final posisi = _posisi;
    final kantor = _status?.kantor;
    if (posisi == null || kantor == null || !mounted) return;
    setState(
      () => _gps = InfoGps(
        jarak: LokasiService.jarakKe(posisi, kantor.latitude, kantor.longitude),
        akurasi: posisi.accuracy,
      ),
    );
  }

  /// Watermark data: account, coordinates and geofence status when the photo is taken (as on the web).
  InfoWatermark get _infoWatermark {
    final akun = AuthService.currentUser;
    final kantor = _status?.kantor;
    return InfoWatermark(
      nama: akun?.nama ?? '-',
      nim: akun?.mahasiswa?.nim ?? akun?.username ?? '-',
      divisi: akun?.mahasiswa?.penempatan?.divisi ?? akun?.divisi ?? '-',
      latitude: _posisi?.latitude,
      longitude: _posisi?.longitude,
      jarakMeter: _gps.jarak?.round(),
      dalamRadius: kantor != null && _gps.dalamJangkauan(kantor.radiusMeter),
    );
  }

  /// Opens the front camera and returns a watermarked photo. [pulang] marks the check-out selfie.
  Future<Uint8List?> _ambilFoto({required bool pulang}) async {
    try {
      final foto = await SelfiePresensi.ambil(_infoWatermark);
      if (foto != null && mounted) {
        setState(() => pulang ? _selfiePulang = foto : _selfieMasuk = foto);
      }
      return foto;
    } catch (e) {
      if (mounted) {
        UserUi.pesan(context, 'Kamera tidak dapat dibuka: $e', error: true);
      }
      return null;
    }
  }

  Future<void> _handleCheckIn() async {
    // A selfie is required for check-in (as on the web form).
    if (_selfieMasuk == null) {
      final foto = await _ambilFoto(pulang: false);
      if (foto == null) {
        if (mounted) {
          UserUi.pesan(
            context,
            'Foto selfie wajib diambil untuk check-in.',
            error: true,
          );
        }
        return;
      }
    }
    setState(() => _memproses = true);
    try {
      final posisi = await LokasiService.posisiSaatIni();
      _posisi = posisi;
      _hitungJarak();
      final kantor = _status!.kantor;
      if (!_gps.dalamJangkauan(kantor.radiusMeter)) {
        if (mounted) {
          UserUi.pesan(
            context,
            'Anda berada di luar area kantor (${LokasiService.formatJarak(_gps.jarak ?? 0)} dari titik kantor, radius ${kantor.radiusMeter} m).',
            error: true,
          );
        }
        return;
      }

      final pesan = await PresensiService.checkIn(
        posisi,
        selfie: _selfieMasuk,
        catatan: _catatanCtrl.text,
      );
      if (mounted) {
        UserUi.pesan(context, pesan);
        setState(() {
          _selfieMasuk = null;
          _catatanCtrl.clear();
        });
      }
      await _muatSemua();
    } on LokasiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  Future<void> _handleCheckOut() async {
    final kantor = _status!.kantor;
    final sekarang = Fmt.nowWib();
    final jamSelesai = kantor.jamSelesai.split(':');
    final batas = DateTime(
      sekarang.year,
      sekarang.month,
      sekarang.day,
      int.tryParse(jamSelesai[0]) ?? 16,
      int.tryParse(jamSelesai.length > 1 ? jamSelesai[1] : '0') ?? 0,
    );
    if (sekarang.isBefore(batas)) {
      final ya = await UserUi.konfirmasi(
        context,
        judul: 'Pulang lebih awal?',
        isi:
            'Jam kerja selesai pukul ${kantor.jamSelesai} WIB. Tetap lakukan check-out sekarang?',
        ya: 'Check-out',
      );
      if (!ya) return;
    }

    setState(() => _memproses = true);
    try {
      Position? posisi;
      try {
        posisi = await LokasiService.posisiSaatIni();
      } on LokasiException {
        posisi =
            null; // Check-out is allowed without a location (as on the web).
      }

      // The check-out selfie is optional (as on the web).
      final pesan = await PresensiService.checkOut(
        posisi,
        selfie: _selfiePulang,
      );
      if (mounted) {
        UserUi.pesan(context, pesan);
        setState(() => _selfiePulang = null);
      }
      await _muatSemua();
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  Future<void> _bukaModalKoreksi() async {
    try {
      final referensi = await PesertaService.referensi();
      if (!mounted) return;
      UserPresensiWidgets.showAjukanKoreksiModal(
        context: context,
        jenisKoreksi: referensi.jenisKoreksi,
        onSubmit: _kirimKoreksi,
      );
    } on ApiException catch (e) {
      if (mounted) UserUi.pesan(context, e.message, error: true);
    }
  }

  Future<String?> _kirimKoreksi({
    required DateTime tanggal,
    required String jenis,
    String? jamMasuk,
    String? jamPulang,
    required String alasan,
    LampiranTerpilih? lampiran,
  }) async {
    try {
      final pesan = await PresensiService.ajukanKoreksi(
        tanggal: tanggal,
        jenis: jenis,
        jamMasuk: jamMasuk,
        jamPulang: jamPulang,
        alasan: alasan,
        lampiran: lampiran,
      );
      if (mounted) {
        UserUi.pesan(context, pesan);
        _muatSemua();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<void> _pilihBulanFilter() async {
    final hariIni = Fmt.nowWib();
    final picked = await showDatePicker(
      context: context,
      initialDate: _filterBulan ?? hariIni,
      firstDate: DateTime(hariIni.year - 1),
      lastDate: hariIni,
      helpText: 'Pilih tanggal di bulan yang ingin dilihat',
    );
    if (picked != null) {
      setState(() => _filterBulan = DateTime(picked.year, picked.month));
      _muatUlangRiwayat();
    }
  }

  List<Absensi> get _filteredRiwayat => switch (_selectedStatus) {
    'Hadir' => _riwayat.where((a) => a.status == 'present').toList(),
    'Terlambat' => _riwayat.where((a) => a.status == 'late').toList(),
    _ => _riwayat,
  };

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final listData = _filteredRiwayat;
    final ringkasan = _ringkasan;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.userDarkBg,
      endDrawer: UserDashboardWidgets.buildDrawer(
        context: context,
        activeRoute: 'presensi',
        onLogout: () => UserUi.keluar(context),
      ),
      body: Column(
        children: [
          UserPresensiWidgets.buildHeader(
            context: context,
            scaffoldKey: _scaffoldKey,
            onBack: () => Navigator.pop(context),
            nama: AuthService.currentUser?.nama ?? '',
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBg,
              onRefresh: _muatSemua,
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (status == null)
                    _error != null
                        ? UserUi.gagal(_error!, _muatSemua)
                        : UserUi.memuat()
                  else ...[
                    UserPresensiWidgets.buildMetricCardsGrid(
                      totalHadir: ringkasan?.totalHadir ?? 0,
                      terlambat: ringkasan?.totalTerlambat ?? 0,
                      izinSakit: ringkasan?.totalIzin ?? 0,
                      koreksi: _totalKoreksi,
                    ),
                    const SizedBox(height: 14),

                    // Alumni or approved leave: attendance is locked, as on the web.
                    if (UserPresensiWidgets.buildStatusKhusus(status)
                        case final banner?) ...[
                      banner,
                      const SizedBox(height: 14),
                    ],

                    UserPresensiWidgets.buildGpsStatusCard(
                      status: status,
                      gps: _gps,
                      memproses: _memproses,
                      onCheckIn: _handleCheckIn,
                      onCheckOut: _handleCheckOut,
                      onPerbaruiGps: _gps.bukaPengaturan
                          ? LokasiService.bukaPengaturan
                          : _perbaruiGps,
                    ),
                    const SizedBox(height: 14),

                    if (status.bisaCheckIn || status.bisaCheckOut) ...[
                      KartuSelfiePresensi(
                        modePulang: !status.bisaCheckIn,
                        foto: status.bisaCheckIn ? _selfieMasuk : _selfiePulang,
                        catatanCtrl: status.bisaCheckIn ? _catatanCtrl : null,
                        memproses: _memproses,
                        bisaKirim: status.bisaCheckIn
                            ? _selfieMasuk != null &&
                                  _gps.dalamJangkauan(status.kantor.radiusMeter)
                            : true,
                        alasanTidakBisa:
                            status.bisaCheckIn &&
                                !_gps.dalamJangkauan(status.kantor.radiusMeter)
                            ? 'Check-in hanya bisa dilakukan di dalam radius ${status.kantor.radiusMeter} m dari titik PLTU Adipala.'
                            : null,
                        onAmbilFoto: () =>
                            _ambilFoto(pulang: !status.bisaCheckIn),
                        onHapusFoto: () => setState(
                          () => status.bisaCheckIn
                              ? _selfieMasuk = null
                              : _selfiePulang = null,
                        ),
                        onKonfirmasi: status.bisaCheckIn
                            ? _handleCheckIn
                            : _handleCheckOut,
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Correction request history (the correction table on the web).
                    if (_koreksi.isNotEmpty) ...[
                      const Text(
                        'Pengajuan Koreksi Terakhir',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final k in _koreksi.take(3))
                        UserPresensiWidgets.buildKoreksiCard(
                          data: k,
                          context: context,
                        ),
                      const SizedBox(height: 6),
                    ],

                    UserPresensiWidgets.buildRiwayatHeaderSection(
                      context: context,
                      onAjukanKoreksi: status.alumni ? null : _bukaModalKoreksi,
                      filterBulan: _filterBulan != null
                          ? Fmt.bulanTahun(_filterBulan!)
                          : null,
                      onPickBulan: _pilihBulanFilter,
                      onHapusBulan: _filterBulan == null
                          ? null
                          : () {
                              setState(() => _filterBulan = null);
                              _muatUlangRiwayat();
                            },
                      selectedStatus: _selectedStatus,
                      statusList: _statusList,
                      onStatusChanged: (val) {
                        if (val != null) setState(() => _selectedStatus = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    if (listData.isEmpty && !_memuatRiwayat)
                      UserPresensiWidgets.buildEmptyState()
                    else
                      ...listData.map(
                        (item) => UserPresensiWidgets.buildPresensiItemCard(
                          data: item,
                          onDetail: () =>
                              UserPresensiWidgets.showDetailPresensiModal(
                                context: context,
                                data: item,
                              ),
                        ),
                      ),
                    if (_memuatRiwayat) UserUi.memuat(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
