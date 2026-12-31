import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../constants/app_colors.dart';
import '../../../utils/formatters.dart';

/// Data printed on the attendance photo watermark (mirrors drawWatermark in
/// the web's absensi.blade.php).
class InfoWatermark {
  final String nama;
  final String nim;
  final String divisi;
  final double? latitude;
  final double? longitude;
  final int? jarakMeter;
  final bool dalamRadius;

  const InfoWatermark({
    required this.nama,
    required this.nim,
    required this.divisi,
    this.latitude,
    this.longitude,
    this.jarakMeter,
    required this.dalamRadius,
  });
}

/// Takes a front-camera selfie and stamps the
/// "PLTU ADIPALA - DIGITAL ATTENDANCE LOG" watermark on it (PNG).
/// Returns null when the user cancels.
class SelfiePresensi {
  static Future<Uint8List?> ambil(InfoWatermark info) async {
    final foto = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1080,
      imageQuality: 85,
    );
    if (foto == null) return null;
    return watermark(await foto.readAsBytes(), info);
  }

  static Future<Uint8List> watermark(
    Uint8List bytes,
    InfoWatermark info,
  ) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final gambar = (await codec.getNextFrame()).image;
    final w = gambar.width.toDouble();
    final h = gambar.height.toDouble();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImage(gambar, Offset.zero, Paint());

    // Bottom banner, about 23% of the image height as on the web.
    final tinggiBanner = (h * 0.23).clamp(100.0, h * 0.4);
    final y0 = h - tinggiBanner;
    canvas.drawRect(
      Rect.fromLTWH(0, y0, w, tinggiBanner),
      Paint()..color = const Color(0xE60F172A),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, y0, w, 4),
      Paint()
        ..color = info.dalamRadius
            ? const Color(0xFF10B981)
            : const Color(0xFFEF4444),
    );

    final sekarang = Fmt.nowWib();
    final fontSize = (w * 0.022).clamp(11.0, 40.0);
    final jarakBaris = fontSize + 6;
    const pad = 16.0;
    var y = y0 + 10;

    void tulis(
      String teks, {
      required Color warna,
      bool tebal = false,
      bool mono = false,
      double? ukuran,
    }) {
      final tp = TextPainter(
        text: TextSpan(
          text: teks,
          style: TextStyle(
            color: warna,
            fontSize: ukuran ?? fontSize,
            fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
            fontFamily: mono ? 'monospace' : null,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: w - pad * 2);
      tp.paint(canvas, Offset(pad, y));
      y += jarakBaris;
    }

    final lokasi = info.latitude != null
        ? '${info.latitude!.toStringAsFixed(5)}, ${info.longitude!.toStringAsFixed(5)}'
        : 'tidak tersedia';
    tulis(
      'PLTU ADIPALA - DIGITAL ATTENDANCE LOG',
      warna: const Color(0xFFA7F3D0),
      tebal: true,
      ukuran: fontSize + 1,
    );
    tulis(
      'WAKTU  : ${DateFormat('HH.mm.ss').format(sekarang)} WIB | ${DateFormat('EEEE, d MMM y', 'id_ID').format(sekarang)}',
      warna: Colors.white,
      mono: true,
    );
    tulis('LOKASI : GPS Kordinat $lokasi', warna: Colors.white, mono: true);
    tulis(
      'STATUS : ${info.dalamRadius ? 'AREA VALID' : 'AREA TERBLOKIR'} (Geofence: ${info.jarakMeter ?? '-'}m)',
      warna: info.dalamRadius
          ? const Color(0xFF34D399)
          : const Color(0xFFFCA5A5),
      mono: true,
    );
    tulis(
      'AKUN   : ${info.nama} (${info.nim}) - ${info.divisi}',
      warna: const Color(0xFFCBD5E1),
      ukuran: fontSize - 1,
    );

    final hasil = await recorder.endRecording().toImage(
      gambar.width,
      gambar.height,
    );
    final data = await hasil.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
}

/// Attendance selfie card, with the same flow as the web: a selfie and an
/// optional note for check-in, and an optional selfie for check-out.
class KartuSelfiePresensi extends StatelessWidget {
  final bool modePulang;
  final Uint8List? foto;
  final TextEditingController? catatanCtrl;
  final bool memproses;
  final bool bisaKirim;
  final String? alasanTidakBisa;
  final VoidCallback onAmbilFoto;
  final VoidCallback onHapusFoto;
  final VoidCallback onKonfirmasi;

  const KartuSelfiePresensi({
    super.key,
    required this.modePulang,
    required this.foto,
    this.catatanCtrl,
    required this.memproses,
    required this.bisaKirim,
    this.alasanTidakBisa,
    required this.onAmbilFoto,
    required this.onHapusFoto,
    required this.onKonfirmasi,
  });

  @override
  Widget build(BuildContext context) {
    final adaFoto = foto != null;
    final wajib = !modePulang;
    final badge = adaFoto
        ? ('Foto Siap Dikirim', const Color(0xFF059669))
        : (wajib
              ? ('Kamera Belum Aktif', const Color(0xFF2563EB))
              : ('Belum Ada Foto Terlampir', AppColors.userTextMuted));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Presensi Selfie & Verifikasi Kehadiran',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Formulir harian untuk check-in dan check-out',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.userTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.photo_camera_rounded,
                  color: Color(0xFF10B981),
                  size: 18,
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: AppColors.userCardBorder),

          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.camera_front_rounded,
                    size: 16,
                    color: AppColors.userLimeAccent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    wajib
                        ? 'Wajib Mengambil Foto Selfie & Lokasi'
                        : 'Verifikasi Selfie Kepulangan (Opsional)',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.userTextWhite,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badge.$2.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: badge.$2.withValues(alpha: 0.3)),
                ),
                child: Text(
                  badge.$1,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badge.$2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (adaFoto) ...[
            // BoxFit.contain keeps the watermark banner at the bottom of the photo visible.
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 340),
                color: const Color(0xFF0F172A),
                child: Image.memory(foto!, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: memproses ? null : onAmbilFoto,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text(
                      'Ambil Ulang',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.userLimeAccent,
                      side: const BorderSide(color: AppColors.userLimeAccent),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: memproses ? null : onHapusFoto,
                    icon: const Icon(Icons.delete_outline_rounded, size: 16),
                    label: const Text(
                      'Hapus Foto',
                      style: TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ] else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: memproses ? null : onAmbilFoto,
                icon: const Icon(Icons.photo_camera_rounded, size: 18),
                label: Text(
                  wajib
                      ? 'Buka Kamera Presensi'
                      : 'Buka Kamera Untuk Bukti Pulang',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userLimeAccent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

          // Task note (check-in only, as on the web).
          if (catatanCtrl != null) ...[
            const SizedBox(height: 14),
            const Text(
              'Keterangan / Catatan Tugas (Opsional)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: catatanCtrl,
              maxLength: 255,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.userTextWhite,
              ),
              decoration: InputDecoration(
                hintText: 'Cth: Penugasan langsung di area unit boiler...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: AppColors.userTextMuted,
                ),
                counterText: '',
                filled: true,
                fillColor: AppColors.userCardSubtle,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.userCardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.userCardBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.userLimeAccent,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],

          if (alasanTidakBisa != null) ...[
            const SizedBox(height: 10),
            Text(
              alasanTidakBisa!,
              style: const TextStyle(fontSize: 11, color: Color(0xFFD97706)),
            ),
          ],
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: bisaKirim && !memproses ? onKonfirmasi : null,
              icon: memproses
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      modePulang ? Icons.logout_rounded : Icons.login_rounded,
                      size: 18,
                    ),
              label: Text(
                memproses
                    ? 'Memproses...'
                    : (modePulang
                          ? 'Konfirmasi Check-Out Pulang'
                          : 'Konfirmasi Check-In Masuk'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: modePulang
                    ? const Color(0xFFEF4444)
                    : AppColors.userLimeAccent,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    (modePulang
                            ? const Color(0xFFEF4444)
                            : AppColors.userLimeAccent)
                        .withValues(alpha: 0.45),
                disabledForegroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
