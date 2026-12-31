import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/admin_service.dart';
import '../../services/api_client.dart';
import 'admin_common.dart';

/// Certificate issuing form for a final evaluation, matching the web admin's
/// "Sertifikat" modal: number, place and date of issue, signatory (remembered
/// for next time), PDF preview, then issue and email.
class SertifikatPenilaianSheet extends StatefulWidget {
  final int mahasiswaId;
  final String nama;

  const SertifikatPenilaianSheet({
    super.key,
    required this.mahasiswaId,
    required this.nama,
  });

  /// Opens the form as a bottom sheet. Returns true when a certificate was issued.
  static Future<bool?> buka(
    BuildContext context, {
    required int mahasiswaId,
    required String nama,
  }) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) =>
        SertifikatPenilaianSheet(mahasiswaId: mahasiswaId, nama: nama),
  );

  @override
  State<SertifikatPenilaianSheet> createState() =>
      _SertifikatPenilaianSheetState();
}

class _SertifikatPenilaianSheetState extends State<SertifikatPenilaianSheet> {
  final _form = GlobalKey<FormState>();
  final _nomor = TextEditingController();
  final _kota = TextEditingController();
  final _jabatan = TextEditingController();
  final _nama = TextEditingController();
  final _nip = TextEditingController();
  DateTime _tanggal = DateTime.now();

  Map<String, dynamic>? _data;
  String? _error;
  bool _proses = false;
  Map<String, String> _errors = {};

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    for (final c in [_nomor, _kota, _jabatan, _nama, _nip]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() => _error = null);
    try {
      final d = await AdminService.sertifikatForm(widget.mahasiswaId);
      final isian = (d['isian'] as Map<String, dynamic>?) ?? {};
      _nomor.text = isian['nomor_sertifikat'] as String? ?? '';
      _kota.text = isian['kota_terbit'] as String? ?? 'Cilacap';
      _jabatan.text = isian['penandatangan_jabatan'] as String? ?? '';
      _nama.text = isian['penandatangan_nama'] as String? ?? '';
      _nip.text = isian['penandatangan_identitas'] as String? ?? '';
      _tanggal =
          DateTime.tryParse(isian['tanggal_terbit'] as String? ?? '') ??
          DateTime.now();
      if (mounted) setState(() => _data = d);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, String> get _isian => {
    'nomor_sertifikat': _nomor.text.trim(),
    'tanggal_terbit': _iso(_tanggal),
    'kota_terbit': _kota.text.trim(),
    'penandatangan_jabatan': _jabatan.text.trim(),
    'penandatangan_nama': _nama.text.trim(),
    'penandatangan_identitas': _nip.text.trim(),
  };

  void _tampilkanError(ApiException e) {
    setState(
      () => _errors = {
        for (final en in e.errors.entries)
          en.key: (en.value is List && (en.value as List).isNotEmpty)
              ? '${(en.value as List).first}'
              : '${en.value}',
      },
    );
    AdminUi.pesan(context, e.message, error: true);
  }

  Future<void> _pratinjau() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _proses = true);
    try {
      final url = await AdminService.sertifikatPratinjau(
        widget.mahasiswaId,
        _isian,
      );
      if (mounted) await AdminUi.bukaUrl(context, url);
    } on ApiException catch (e) {
      if (mounted) _tampilkanError(e);
    } finally {
      if (mounted) setState(() => _proses = false);
    }
  }

  Future<void> _terbitkan() async {
    if (!_form.currentState!.validate()) return;
    final ya = await AdminUi.konfirmasi(
      context,
      judul: 'Terbitkan Sertifikat?',
      isi:
          'Sertifikat ${_nomor.text.trim()} untuk ${widget.nama} akan disimpan ke menu Sertifikat dan dikirim ke email peserta.',
      tombol: 'Terbitkan',
      warna: AppColors.adminCyan,
    );
    if (!ya || !mounted) return;
    setState(() {
      _proses = true;
      _errors = {};
    });
    try {
      final (hasil, pesan) = await AdminService.sertifikatTerbitkan(
        widget.mahasiswaId,
        _isian,
      );
      if (!mounted) return;
      AdminUi.pesan(context, pesan);
      final buka = await AdminUi.konfirmasi(
        context,
        judul: 'Sertifikat Diterbitkan',
        isi: '$pesan\n\nBuka PDF sertifikat sekarang?',
        tombol: 'Buka PDF',
        warna: AppColors.adminCyan,
      );
      if (buka && mounted) {
        await AdminUi.bukaUrl(context, hasil['url'] as String?);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) _tampilkanError(e);
    } finally {
      if (mounted) setState(() => _proses = false);
    }
  }

  InputDecoration _dekor(String label, String kolom, {String? hint}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: _errors[kolom],
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      );

  String? _wajib(String? v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final alasan = d?['alasan_belum_bisa'] as String?;
    final lama = d?['sertifikat'] as Map<String, dynamic>?;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.adminCyan,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Sertifikat: ${widget.nama}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sertifikat (hal. 1) dan daftar nilai per aspek (hal. 2) dibuat otomatis dari Penilaian Akhir. '
                    'PDF tersimpan di menu Sertifikat dan dikirim ke email peserta.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (d == null && _error == null) AdminUi.memuat(),
                  if (_error != null) AdminUi.gagal(_error!, _muat),
                  if (d != null) ...[
                    if (alasan != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Text(
                          'Belum dapat diterbitkan: $alasan Pratinjau tetap dapat dilihat.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF991B1B),
                          ),
                        ),
                      ),
                    if (lama != null && lama['url'] != null)
                      InkWell(
                        onTap: () =>
                            AdminUi.bukaUrl(context, lama['url'] as String?),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'Sertifikat terakhir${lama['nomor'] != null ? ' (${lama['nomor']})' : ''} • ${lama['tanggal_terbit'] ?? ''} — ketuk untuk membuka',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.adminCyan,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    TextFormField(
                      controller: _nomor,
                      decoration: _dekor(
                        'Nomor Sertifikat *',
                        'nomor_sertifikat',
                      ),
                      validator: _wajib,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _kota,
                            decoration: _dekor(
                              'Kota Penerbitan *',
                              'kota_terbit',
                            ),
                            validator: _wajib,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final p = await showDatePicker(
                                context: context,
                                initialDate: _tanggal,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (p != null) setState(() => _tanggal = p);
                            },
                            child: InputDecorator(
                              decoration: _dekor(
                                'Tanggal Terbit *',
                                'tanggal_terbit',
                              ),
                              child: Text(
                                AdminUi.tanggal(_tanggal),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'PENANDATANGAN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.adminCyan,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _jabatan,
                      decoration: _dekor(
                        'Jabatan *',
                        'penandatangan_jabatan',
                        hint: 'Contoh: General Manager',
                      ),
                      validator: _wajib,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nama,
                      decoration: _dekor(
                        'Nama Lengkap *',
                        'penandatangan_nama',
                        hint: 'Nama beserta gelar',
                      ),
                      validator: _wajib,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nip,
                      decoration: _dekor(
                        'NIP / Identitas (opsional)',
                        'penandatangan_identitas',
                        hint: 'Contoh: NIP. 1234567890',
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Data penandatangan terakhir otomatis terisi pada penerbitan berikutnya.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _proses ? null : _pratinjau,
                            icon: const Icon(
                              Icons.visibility_outlined,
                              size: 18,
                            ),
                            label: const Text('Pratinjau'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.adminCyan,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _proses || alasan != null
                                ? null
                                : _terbitkan,
                            icon: _proses
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 18),
                            label: Text(
                              lama?['nomor'] != null
                                  ? 'Terbitkan Ulang'
                                  : 'Terbitkan',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.adminCyan,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
