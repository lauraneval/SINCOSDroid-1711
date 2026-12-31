import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/admin.dart';
import '../../services/admin_service.dart';
import 'admin_common.dart';
import 'admin_dashboard_widgets.dart';
import 'edit_mahasiswa_page.dart';

class DetailVerifikasiMahasiswaPage extends StatefulWidget {
  final Map<String, dynamic> mahasiswa;

  const DetailVerifikasiMahasiswaPage({super.key, required this.mahasiswa});

  @override
  State<DetailVerifikasiMahasiswaPage> createState() =>
      _DetailVerifikasiMahasiswaPageState();
}

class _DetailVerifikasiMahasiswaPageState
    extends State<DetailVerifikasiMahasiswaPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Map<String, dynamic> _mhs;

  void _confirmLogout() => AdminUi.keluar(context);

  // Reference options (id, name); only active supervisors can be assigned.
  ReferensiAdmin? _ref;
  List<ItemRef> get _listPembimbingWithEmail =>
      _ref?.pembimbing.where((p) => p.aktif).toList() ?? [];
  List<ItemRef> get _listDivisi => _ref?.divisi ?? [];

  @override
  void initState() {
    super.initState();
    _mhs = Map<String, dynamic>.from(widget.mahasiswa);
    _segarkan();
  }

  /// Reloads the application and the dropdown references.
  Future<void> _segarkan() async {
    try {
      final ref = await AdminService.referensi();
      final p = await AdminService.detail(_mhs['id'] as int);
      if (!mounted) return;
      setState(() {
        _ref = ref;
        _mhs = AdminUi.mapPengajuan(p);
      });
    } catch (_) {
      // Keep showing the data from the list if the reload fails.
    }
  }

  Future<void> _tolakPendaftaran() async {
    final alasan = await AdminUi.mintaTeks(
      context,
      judul: 'Tolak Pendaftaran',
      tombol: 'Tolak',
      warna: AppColors.dangerRed,
      wajib: true,
    );
    if (alasan == null || !mounted) return;
    await AdminUi.jalankan(context, () async {
      final (p, msg) = await AdminService.tolak(_mhs['id'] as int, alasan);
      if (mounted) setState(() => _mhs = AdminUi.mapPengajuan(p));
      return msg;
    });
  }

  String _formatDateDisplay(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '01 Oktober 2026';
    final parsed = DateTime.tryParse(dateStr);
    if (parsed == null) return dateStr;
    const months = [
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
      'Desember',
    ];
    return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}';
  }

  void _bukaModalPloting() {
    if (_ref == null) {
      AdminUi.pesan(
        context,
        'Data pembimbing sedang dimuat, coba lagi sebentar.',
        error: true,
      );
      _segarkan();
      return;
    }
    if (_listPembimbingWithEmail.isEmpty || _listDivisi.isEmpty) {
      AdminUi.pesan(
        context,
        'Belum ada Pembimbing Lapangan aktif / divisi. Tambahkan lewat Super Admin.',
        error: true,
      );
      return;
    }
    String selectedPembimbing =
        '${_listPembimbingWithEmail.firstWhere((e) => e.id == _mhs['pembimbingId'] || e.nama == _mhs['pembimbing'], orElse: () => _listPembimbingWithEmail.first).id}';
    // Applicants no longer choose a division, so the admin must pick one when it is empty.
    String? selectedDivisi = _listDivisi.any((e) => e.id == _mhs['divisiId'])
        ? '${_mhs['divisiId']}'
        : null;
    String? errorDivisi;
    final tglMulaiCtrl = TextEditingController(text: _mhs['tglMulai'] ?? '');
    final tglSelesaiCtrl = TextEditingController(
      text: _mhs['tglSelesai'] ?? '',
    );
    final catatanCtrl = TextEditingController(text: _mhs['catatanAdmin'] ?? '');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              backgroundColor: Colors.white,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.activeGreen,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Terima Pendaftaran & Ploting',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 20,
                              color: AppColors.textGrey,
                            ),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.adminCyanLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.adminCyan.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.adminCyan,
                              child: Text(
                                (_mhs['nama'] != null &&
                                        _mhs['nama'].isNotEmpty)
                                    ? _mhs['nama'][0].toUpperCase()
                                    : 'S',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _mhs['nama'] ?? '-',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'NIM: ${_mhs['nim'] ?? '-'} • ${_mhs['universitas'] ?? '-'}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Pilih Pembimbing Lapangan *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: selectedPembimbing,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cardBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.adminCyan,
                              width: 1.5,
                            ),
                          ),
                        ),
                        items: _listPembimbingWithEmail.map((item) {
                          return DropdownMenuItem(
                            value: '${item.id}',
                            child: Text(
                              item.nama,
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedPembimbing = val);
                          }
                        },
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Pembimbing akan menerima notifikasi otomatis dan berwenang memonitor presensi serta logbook peserta.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const SizedBox(height: 14),

                      const Text(
                        'Divisi Penempatan Magang *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: selectedDivisi,
                        isExpanded: true,
                        hint: const Text(
                          '-- Pilih Divisi Penempatan --',
                          style: TextStyle(fontSize: 13),
                        ),
                        decoration: InputDecoration(
                          errorText: errorDivisi,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cardBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.adminCyan,
                              width: 1.5,
                            ),
                          ),
                        ),
                        items: _listDivisi.map((item) {
                          return DropdownMenuItem(
                            value: '${item.id}',
                            child: Text(
                              item.nama,
                              style: const TextStyle(fontSize: 13),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedDivisi = val;
                              errorDivisi = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tanggal Mulai Magang *',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: tglMulaiCtrl,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.cardBorder,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.adminCyan,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tanggal Selesai Magang *',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: tglSelesaiCtrl,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.cardBorder,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.adminCyan,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      const Text(
                        'Catatan / Arahan (Opsional)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: catatanCtrl,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText:
                              'Contoh: Harap hadir hari pertama pukul 07.30 WIB...',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textLightGrey,
                          ),
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cardBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.adminCyan,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.surfaceGrey,
                              foregroundColor: AppColors.textDark,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Batal'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: () async {
                              if (selectedDivisi == null) {
                                setDialogState(
                                  () => errorDivisi =
                                      'Pilih divisi penempatan magang terlebih dahulu.',
                                );
                                return;
                              }
                              final mulai = DateTime.tryParse(
                                tglMulaiCtrl.text.trim(),
                              );
                              final selesai = DateTime.tryParse(
                                tglSelesaiCtrl.text.trim(),
                              );
                              if (mulai == null || selesai == null) {
                                AdminUi.pesan(
                                  context,
                                  'Format tanggal harus YYYY-MM-DD (contoh 2026-10-01).',
                                  error: true,
                                );
                                return;
                              }
                              if (selesai.isBefore(mulai)) {
                                AdminUi.pesan(
                                  context,
                                  'Tanggal selesai tidak boleh sebelum tanggal mulai.',
                                  error: true,
                                );
                                return;
                              }
                              Navigator.pop(ctx);
                              await AdminUi.jalankan(this.context, () async {
                                final (p, msg) = await AdminService.terima(
                                  _mhs['id'] as int,
                                  pembimbingId: int.parse(selectedPembimbing),
                                  divisiId: int.parse(selectedDivisi!),
                                  mulai: mulai,
                                  selesai: selesai,
                                  catatan: catatanCtrl.text,
                                );
                                if (mounted) {
                                  setState(
                                    () => _mhs = AdminUi.mapPengajuan(p),
                                  );
                                }
                                return msg;
                              });
                            },
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Konfirmasi Terima'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.adminCyan,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _bukaEditData() async {
    final updated = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => EditMahasiswaPage(mahasiswa: _mhs)),
    );
    if (updated != null && mounted) {
      setState(() {
        _mhs = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _mhs);
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.scaffoldBackground,
        endDrawer: AdminDashboardWidgets.buildDrawer(
          context,
          currentRoute: 'data_mahasiswa',
        ),
        body: Column(
          children: [
            AdminDashboardWidgets.buildHeader(
              context: context,
              onLogoutTap: _confirmLogout,
              scaffoldKey: _scaffoldKey,
              title: 'Detail & Verifikasi',
              subtitle:
                  'Informasi lengkap calon/peserta, verifikasi berkas, dan ploting.',
              showBackButton: true,
              onBackTap: () => Navigator.pop(context, _mhs),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x04000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: AppColors.adminCyanLight,
                                child: Text(
                                  (_mhs['nama'] != null &&
                                          _mhs['nama'].isNotEmpty)
                                      ? _mhs['nama'][0].toUpperCase()
                                      : 'M',
                                  style: const TextStyle(
                                    color: AppColors.adminCyan,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _mhs['nama'] ?? 'Peserta Magang',
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'NIM: ${_mhs['nim'] ?? '-'} • ${_mhs['universitas'] ?? '-'}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AdminUi.badgeStatus(
                                _mhs['status'] ?? '',
                              ).$1,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AdminUi.badgeStatus(
                                  _mhs['status'] ?? '',
                                ).$2.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  color: AdminUi.badgeStatus(
                                    _mhs['status'] ?? '',
                                  ).$2,
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _mhs['status'] ?? '-',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AdminUi.badgeStatus(
                                      _mhs['status'] ?? '',
                                    ).$2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if ((_mhs['alasanPenolakan'] ?? '')
                              .toString()
                              .isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Alasan penolakan: ${_mhs['alasanPenolakan']}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.dangerRed,
                              ),
                            ),
                          ],
                          if ((_mhs['catatanAdmin'] ?? '')
                              .toString()
                              .isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Catatan admin: ${_mhs['catatanAdmin']}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x04000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            icon: Icons.person_outline,
                            title: 'Informasi Pribadi',
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.cardBorder),
                          const SizedBox(height: 12),

                          _buildInfoTile(
                            'Nama Lengkap',
                            _mhs['nama'] ?? '-',
                            isBold: true,
                          ),
                          const SizedBox(height: 10),
                          _buildInfoTile('NIM / NIS', _mhs['nim'] ?? '-'),
                          const SizedBox(height: 10),
                          _buildInfoTile(
                            'Jenis Kelamin',
                            _mhs['jenisKelamin'] ?? '-',
                          ),
                          const SizedBox(height: 10),
                          _buildInfoTile(
                            'Universitas / Kampus Asal',
                            _mhs['universitas'] ?? '-',
                          ),
                          const SizedBox(height: 10),
                          _buildInfoTile(
                            'Jurusan / Program Studi',
                            _mhs['jurusan'] ?? '-',
                          ),
                          const SizedBox(height: 10),
                          _buildInfoTile(
                            'Email',
                            _mhs['email'] ?? '-',
                            isLink: true,
                          ),
                          const SizedBox(height: 10),
                          _buildInfoTile(
                            'Nomor Telepon / WhatsApp',
                            _mhs['noHp'] ?? '-',
                          ),
                          const SizedBox(height: 10),
                          _buildInfoTile(
                            'Kontak Darurat',
                            '${_mhs['kontakDarurat'] ?? '-'} (${_mhs['noHpDarurat'] ?? '-'})',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x04000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            icon: Icons.business_center_outlined,
                            title: 'Informasi Magang & Pembimbing',
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.cardBorder),
                          const SizedBox(height: 14),

                          const Text(
                            'Divisi Penempatan',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _mhs['divisi'] ?? '-',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.adminCyan,
                            ),
                          ),
                          const SizedBox(height: 14),

                          const Text(
                            'Pembimbing Lapangan',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.adminCyanLight.withValues(
                                alpha: 0.5,
                              ),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.adminCyan.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.person,
                                  color: AppColors.adminCyan,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _mhs['pembimbing'] ?? '-',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: _bukaModalPloting,
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.adminCyan,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.sync,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Ganti',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceGrey,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: AppColors.adminCyan,
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Mulai Magang',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _formatDateDisplay(_mhs['tglMulai']),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceGrey,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.event_available_outlined,
                                  size: 16,
                                  color: AppColors.adminCyan,
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Selesai Magang',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _formatDateDisplay(_mhs['tglSelesai']),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x04000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            icon: Icons.folder_open_outlined,
                            title: 'Dokumen Persyaratan',
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.cardBorder),
                          const SizedBox(height: 14),

                          _buildDocItemMobile(
                            icon: Icons.edit_document,
                            title: 'Surat Pengantar Kampus',
                            status:
                                _mhs['suratPengantar'] ?? 'Belum dilampirkan',
                            url: _mhs['suratPengantarUrl'],
                          ),
                          const SizedBox(height: 10),
                          _buildDocItemMobile(
                            icon: Icons.description_outlined,
                            title: 'Proposal Magang',
                            status: _mhs['proposal'] ?? 'Belum dilampirkan',
                            url: _mhs['proposalUrl'],
                          ),
                          const SizedBox(height: 10),
                          _buildDocItemMobile(
                            icon: Icons.badge_outlined,
                            title: 'Curriculum Vitae (CV)',
                            status: _mhs['cv'] ?? 'Belum dilampirkan',
                            url: _mhs['cvUrl'],
                          ),
                          if (_mhs['suratBalasanUrl'] != null) ...[
                            const SizedBox(height: 10),
                            _buildDocItemMobile(
                              icon: Icons.mark_email_read_outlined,
                              title: 'Surat Balasan PLTU',
                              status:
                                  'Sudah dikirim ke email mahasiswa • ketuk untuk membuka',
                              url: _mhs['suratBalasanUrl'],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),

        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
            boxShadow: [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context, _mhs),
                  icon: const Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: AppColors.textDark,
                  ),
                  tooltip: 'Kembali',
                  style: IconButton.styleFrom(
                    side: const BorderSide(color: AppColors.cardBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(10),
                  ),
                ),
                const SizedBox(width: 8),

                // Reject is only available until the application has been rejected.
                if (_mhs['status'] != 'Ditolak') ...[
                  IconButton(
                    onPressed: _tolakPendaftaran,
                    icon: const Icon(
                      Icons.block,
                      size: 20,
                      color: AppColors.dangerRed,
                    ),
                    tooltip: 'Tolak Pendaftaran',
                    style: IconButton.styleFrom(
                      side: const BorderSide(color: AppColors.dangerRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _bukaModalPloting,
                    icon: const Icon(Icons.person_add_alt_1, size: 15),
                    label: const Text(
                      'Plot Pembimbing',
                      style: TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.adminCyan,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _bukaEditData,
                    icon: const Icon(Icons.edit_outlined, size: 15),
                    label: const Text(
                      'Edit Data',
                      style: TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.adminCyan,
                      side: const BorderSide(color: AppColors.adminCyan),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 11,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({required IconData icon, required String title}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.adminCyanLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.adminCyan, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(
    String label,
    String value, {
    bool isBold = false,
    bool isLink = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textGrey,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: isLink ? AppColors.adminCyan : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocItemMobile({
    required IconData icon,
    required String title,
    required String status,
    String? url,
  }) {
    return InkWell(
      onTap: url == null ? null : () => AdminUi.bukaUrl(context, url),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceGrey.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: url == null
                ? AppColors.cardBorder
                : AppColors.adminCyan.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.adminCyanLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.adminCyan, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontStyle: FontStyle.italic,
                      color: url == null
                          ? AppColors.textGrey
                          : AppColors.adminCyan,
                    ),
                  ),
                ],
              ),
            ),
            if (url != null)
              const Icon(
                Icons.open_in_new,
                size: 18,
                color: AppColors.adminCyan,
              ),
          ],
        ),
      ),
    );
  }
}
