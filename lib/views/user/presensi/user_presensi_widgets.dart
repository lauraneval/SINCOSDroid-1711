import 'package:flutter/material.dart';
import '../../common/app_header_bar.dart';
import '../../../constants/app_colors.dart';
import '../../../models/akun.dart';
import '../../../models/peserta.dart';
import '../../../services/lokasi_service.dart';
import '../../../services/peserta_service.dart';
import '../../../utils/formatters.dart';
import '../../../utils/lampiran.dart';
import '../user_common.dart';

/// Widgets for the attendance and correction pages.

class UserPresensiWidgets {
  static Widget buildHeader({
    required BuildContext context,
    required GlobalKey<ScaffoldState> scaffoldKey,
    required VoidCallback onBack,
    String nama = 'Rian Pratama',
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.userCardBg,
        border: Border(bottom: BorderSide(color: AppColors.userCardBorder)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(onBack: onBack),
            const SizedBox(height: 12),
            const Text(
              'Presensi (Kehadiran)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.userTextWhite,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Pantau riwayat absensi, jam kerja, dan ajukan koreksi kehadiran jika terdapat ketidaksesuaian.',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.userTextMuted,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget buildMetricCardsGrid({
    int totalHadir = 0,
    int terlambat = 0,
    int izinSakit = 0,
    int koreksi = 0,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'TOTAL HADIR',
                value: '$totalHadir Hari',
                desc: 'Total presensi tercatat',
                valueColor: AppColors.userLimeAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'TERLAMBAT',
                value: '$terlambat Kali',
                desc: 'Presensi lewat toleransi',
                valueColor: const Color(0xFFD97706),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'IZIN / SAKIT',
                value: '$izinSakit Kali',
                desc: 'Pengajuan disetujui',
                valueColor: const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                title: 'KOREKSI PRESENSI',
                value: '$koreksi Pengajuan',
                desc: 'Riwayat pengajuan koreksi',
                valueColor: const Color(0xFF9333EA),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _buildMetricCard({
    required String title,
    required String value,
    required String desc,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextMuted,
              letterSpacing: 0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 9.5,
              color: AppColors.userTextMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Status banner, as on the web: attendance is closed for alumni and not
  /// needed during approved leave.
  static Widget? buildStatusKhusus(AbsensiHariIni status) {
    final (ikon, warna, judul, isi) = switch (status) {
      AbsensiHariIni(alumni: true) => (
        Icons.school_rounded,
        const Color(0xFF7C3AED),
        'Masa Magang Telah Selesai',
        'Status Anda: ${status.statusMagang ?? 'Alumni'}. Presensi sudah ditutup, namun riwayat & rekap tetap dapat dilihat dan diunduh.',
      ),
      AbsensiHariIni(sedangCuti: true) => (
        Icons.event_busy_rounded,
        const Color(0xFFD97706),
        'Hari Ini Anda Sedang ${status.cutiAktif?.jenisLabel ?? 'Cuti / Izin'}',
        status.cutiAktif?.mulai != null && status.cutiAktif?.selesai != null
            ? 'Pengajuan disetujui untuk ${Fmt.periode(status.cutiAktif!.mulai!, status.cutiAktif!.selesai!)}. Presensi hari ini tercatat otomatis, Anda tidak perlu check-in.'
            : 'Pengajuan cuti/izin Anda telah disetujui. Presensi hari ini tercatat otomatis, Anda tidak perlu check-in.',
      ),
      _ => (null, null, null, null),
    };
    if (ikon == null) return null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna!.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: warna.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(ikon, color: warna, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: warna,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isi!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.userTextMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildGpsStatusCard({
    required AbsensiHariIni status,
    required InfoGps gps,
    required bool memproses,
    required VoidCallback onCheckIn,
    required VoidCallback onCheckOut,
    required VoidCallback onPerbaruiGps,
  }) {
    final kantor = status.kantor;
    final absen = status.absensi;

    final (teksGps, warnaGps) = switch (gps) {
      InfoGps(mencari: true) => (
        'Mencari lokasi GPS...',
        AppColors.userTextMuted,
      ),
      InfoGps(error: final String e) => (e, const Color(0xFFDC2626)),
      InfoGps(jarak: final double j)
          when gps.dalamJangkauan(kantor.radiusMeter) =>
        (
          '📍 Jarak ${LokasiService.formatJarak(j)} (Dalam jangkauan valid ${kantor.radiusMeter} m)',
          AppColors.userLimeAccent,
        ),
      InfoGps(jarak: final double j) => (
        '📍 Jarak ${LokasiService.formatJarak(j)} — di luar radius ${kantor.radiusMeter} m',
        const Color(0xFFD97706),
      ),
      _ => ('Lokasi belum didapat', AppColors.userTextMuted),
    };

    final teksMasuk = absen?.checkInAt != null
        ? 'Masuk ${Fmt.jam(absen!.checkInAt!)}'
        : 'Check-In Masuk';
    final teksPulang = absen?.checkOutAt != null
        ? 'Pulang ${Fmt.jam(absen!.checkOutAt!)}'
        : 'Check-Out Pulang';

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
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: warnaGps.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.my_location_rounded,
                  color: warnaGps,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kantor.nama,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    Text(
                      teksGps,
                      style: TextStyle(fontSize: 10.5, color: warnaGps),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Perbarui lokasi',
                onPressed: gps.mencari ? null : onPerbaruiGps,
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: AppColors.userTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Jam kerja ${kantor.jamMulai} - ${kantor.jamSelesai} WIB · toleransi s/d ${kantor.batasTerlambat} WIB'
            ' · check-in wajib selfie',
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.userTextMuted,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: status.bisaCheckIn && !memproses
                      ? onCheckIn
                      : null,
                  icon: const Icon(Icons.login_rounded, size: 15),
                  label: Text(teksMasuk, style: const TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.userLimeAccent,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.userCardSubtle,
                    disabledForegroundColor: AppColors.userTextMuted,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: status.bisaCheckOut && !memproses
                      ? onCheckOut
                      : null,
                  icon: const Icon(Icons.logout_rounded, size: 15),
                  label: Text(teksPulang, style: const TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.userTextWhite,
                    side: BorderSide(
                      color: status.bisaCheckOut
                          ? AppColors.userLimeAccent
                          : AppColors.userCardBorder,
                    ),
                    disabledForegroundColor: AppColors.userTextMuted,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (memproses) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(
              color: AppColors.userLimeAccent,
              backgroundColor: AppColors.userCardBorder,
            ),
          ],
        ],
      ),
    );
  }

  static Widget buildRiwayatHeaderSection({
    required BuildContext context,
    required VoidCallback? onAjukanKoreksi,
    required String? filterBulan,
    required VoidCallback onPickBulan,
    VoidCallback? onHapusBulan,
    required String selectedStatus,
    required List<String> statusList,
    required ValueChanged<String?> onStatusChanged,
  }) {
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
                      'Riwayat Presensi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Data presensi tercatat otomatis oleh sistem.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.userTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: onAjukanKoreksi,
                icon: const Icon(Icons.edit_calendar_rounded, size: 14),
                label: const Text(
                  'Ajukan Koreksi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.userCardSubtle,
                  foregroundColor: AppColors.userLimeAccent,
                  elevation: 0,
                  side: const BorderSide(color: AppColors.userCardBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: UserUi.tombolExport(
              context,
              pdf: ExportService.absensiPdf,
              excel: ExportService.absensiExcel,
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: onPickBulan,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          size: 15,
                          color: AppColors.userLimeAccent,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            filterBulan ?? 'Semua bulan',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: filterBulan != null
                                  ? AppColors.userTextWhite
                                  : AppColors.userTextMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onHapusBulan != null)
                          InkWell(
                            onTap: onHapusBulan,
                            child: const Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: AppColors.userTextMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.userCardSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.userCardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedStatus,
                      isExpanded: true,
                      dropdownColor: AppColors.userCardBg,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: AppColors.userTextMuted,
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.userTextWhite,
                      ),
                      items: statusList
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: onStatusChanged,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildPresensiItemCard({
    required Absensi data,
    required VoidCallback onDetail,
  }) {
    final warna = UserUi.warnaStatus(data.status);
    final jamMasuk = data.checkInAt != null
        ? '${Fmt.jam(data.checkInAt!)} WIB'
        : '--:--';
    final jamPulang = data.checkOutAt != null
        ? '${Fmt.jam(data.checkOutAt!)} WIB'
        : '--:--';
    final totalJam = data.checkOutAt != null
        ? '${data.totalMenitKerja ~/ 60}j ${data.totalMenitKerja % 60}m'
        : (data.checkInAt != null ? 'Berjalan' : '-');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              Expanded(
                child: Text(
                  data.tanggal != null
                      ? Fmt.tanggalPanjang(data.tanggal!)
                      : '-',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  data.statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: warna,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'JAM MASUK',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: AppColors.userTextMuted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        jamMasuk,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.terlambat
                            ? 'Telat ${data.menitTerlambat} mnt'
                            : 'Tepat Waktu',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: data.terlambat
                              ? const Color(0xFFD97706)
                              : const Color(0xFF10B981),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'JAM PULANG',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: AppColors.userTextMuted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        jamPulang,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.checkOutAt != null ? 'Tercatat' : 'Belum Pulang',
                        style: TextStyle(
                          fontSize: 9.5,
                          color: data.checkOutAt != null
                              ? const Color(0xFF10B981)
                              : AppColors.userTextMuted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'TOTAL JAM',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: AppColors.userTextMuted,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      totalJam,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userLimeAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Text(
                  data.jarakMasuk != null
                      ? '📍 ${LokasiService.formatJarak(data.jarakMasuk!)} dari titik kantor'
                      : '📍 Lokasi tidak tercatat',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.userTextMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onDetail,
                icon: const Icon(Icons.visibility_outlined, size: 13),
                label: const Text('Detail', style: TextStyle(fontSize: 11)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.userTextWhite,
                  side: const BorderSide(color: AppColors.userCardBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.userCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.userCardSubtle,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.userCardBorder),
            ),
            child: const Icon(
              Icons.event_busy_rounded,
              size: 36,
              color: AppColors.userLimeAccent,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Tidak Ada Data Presensi',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tidak ada riwayat presensi yang sesuai dengan filter yang dipilih.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppColors.userTextMuted),
          ),
        ],
      ),
    );
  }

  static Widget buildKoreksiCard({
    required KoreksiAbsensi data,
    required BuildContext context,
  }) {
    final jam = [
      if (data.jamMasuk != null) 'Masuk ${data.jamMasuk}',
      if (data.jamPulang != null) 'Pulang ${data.jamPulang}',
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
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
              Expanded(
                child: Text(
                  data.tanggal != null
                      ? Fmt.tanggalPanjang(data.tanggal!)
                      : '-',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.userTextWhite,
                  ),
                ),
              ),
              UserUi.badgeStatus(data.status, data.statusLabel),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            data.jenisLabel,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.userLimeAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (jam.isNotEmpty)
            Text(
              jam,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.userTextMuted,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            data.alasan,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF475569),
              height: 1.35,
            ),
          ),
          if ((data.catatanReview ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Catatan pembimbing: ${data.catatanReview}',
              style: const TextStyle(fontSize: 10.5, color: Color(0xFFD97706)),
            ),
          ],
          if (data.lampiranUrl != null)
            TextButton.icon(
              onPressed: () => UserUi.bukaUrl(context, data.lampiranUrl!),
              icon: const Icon(Icons.attach_file_rounded, size: 14),
              label: const Text('Lihat bukti', style: TextStyle(fontSize: 11)),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.userLimeAccent,
                padding: EdgeInsets.zero,
              ),
            ),
        ],
      ),
    );
  }

  /// [onSubmit] sends the request to the server and returns null on success, or an error message.
  static void showAjukanKoreksiModal({
    required BuildContext context,
    required List<Opsi> jenisKoreksi,
    required Future<String?> Function({
      required DateTime tanggal,
      required String jenis,
      String? jamMasuk,
      String? jamPulang,
      required String alasan,
      LampiranTerpilih? lampiran,
    })
    onSubmit,
  }) {
    final hariIni = Fmt.nowWib();
    DateTime tglKoreksi = DateTime(hariIni.year, hariIni.month, hariIni.day);
    String jenis = jenisKoreksi.isNotEmpty
        ? jenisKoreksi.first.value
        : 'check_in';
    TimeOfDay? jamMasuk = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay? jamPulang = const TimeOfDay(hour: 16, minute: 0);
    LampiranTerpilih? lampiran;
    final alasanCtrl = TextEditingController();
    bool mengirim = false;
    String? error;

    String fmtJam(TimeOfDay? t) => t == null
        ? '--:--'
        : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    InputDecoration dekorasi({String? hint}) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.userTextMuted,
        fontSize: 11.5,
      ),
      filled: true,
      fillColor: AppColors.userCardSubtle,
      contentPadding: const EdgeInsets.all(10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.userCardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.userCardBorder),
      ),
    );

    Widget kotakPilih({
      required String teks,
      required IconData icon,
      required VoidCallback onTap,
    }) => InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.userCardSubtle,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.userCardBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                teks,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.userTextWhite,
                ),
              ),
            ),
            Icon(icon, size: 16, color: AppColors.userLimeAccent),
          ],
        ),
      ),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final perluMasuk = jenis != 'check_out';
          final perluPulang = jenis != 'check_in';

          Future<void> kirim() async {
            if (alasanCtrl.text.trim().length < 10) {
              setModalState(() => error = 'Alasan minimal 10 karakter.');
              return;
            }
            setModalState(() {
              mengirim = true;
              error = null;
            });
            final hasil = await onSubmit(
              tanggal: tglKoreksi,
              jenis: jenis,
              jamMasuk: perluMasuk && jamMasuk != null
                  ? fmtJam(jamMasuk)
                  : null,
              jamPulang: perluPulang && jamPulang != null
                  ? fmtJam(jamPulang)
                  : null,
              alasan: alasanCtrl.text.trim(),
              lampiran: lampiran,
            );
            if (!ctx.mounted) return;
            if (hasil == null) {
              Navigator.pop(ctx);
            } else {
              setModalState(() {
                mengirim = false;
                error = hasil;
              });
            }
          }

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            decoration: const BoxDecoration(
              color: AppColors.userCardBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.userCardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.edit_calendar_rounded,
                        color: AppColors.userLimeAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Ajukan Koreksi Presensi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextWhite,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.userTextMuted,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.userCardBorder),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(
                              0xFF2563EB,
                            ).withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFF2563EB),
                              size: 16,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pengajuan koreksi hanya untuk presensi yang terlewat atau terjadi kendala sistem pada saat absen. Koreksi akan diverifikasi oleh pembimbing.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF1E40AF),
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      const Text(
                        'Tanggal yang Dikoreksi *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 4),
                      kotakPilih(
                        teks: Fmt.tanggalPanjang(tglKoreksi),
                        icon: Icons.calendar_today_rounded,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: tglKoreksi,
                            firstDate: DateTime(hariIni.year - 1),
                            lastDate: DateTime(
                              hariIni.year,
                              hariIni.month,
                              hariIni.day,
                            ),
                          );
                          if (picked != null) {
                            setModalState(() => tglKoreksi = picked);
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      const Text(
                        'Jenis Koreksi *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.userCardSubtle,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.userCardBorder),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: jenis,
                            isExpanded: true,
                            dropdownColor: AppColors.userCardBg,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.userTextMuted,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.userTextWhite,
                            ),
                            items: jenisKoreksi
                                .map(
                                  (j) => DropdownMenuItem(
                                    value: j.value,
                                    child: Text(j.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setModalState(() => jenis = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          if (perluMasuk)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Jam Masuk Seharusnya',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.userTextWhite,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  kotakPilih(
                                    teks: fmtJam(jamMasuk),
                                    icon: Icons.schedule_rounded,
                                    onTap: () async {
                                      final t = await showTimePicker(
                                        context: ctx,
                                        initialTime:
                                            jamMasuk ??
                                            const TimeOfDay(hour: 8, minute: 0),
                                      );
                                      if (t != null) {
                                        setModalState(() => jamMasuk = t);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          if (perluMasuk && perluPulang)
                            const SizedBox(width: 10),
                          if (perluPulang)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Jam Pulang Seharusnya',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.userTextWhite,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  kotakPilih(
                                    teks: fmtJam(jamPulang),
                                    icon: Icons.schedule_rounded,
                                    onTap: () async {
                                      final t = await showTimePicker(
                                        context: ctx,
                                        initialTime:
                                            jamPulang ??
                                            const TimeOfDay(
                                              hour: 16,
                                              minute: 0,
                                            ),
                                      );
                                      if (t != null) {
                                        setModalState(() => jamPulang = t);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      const Text(
                        'Alasan Pengajuan Koreksi *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextField(
                        controller: alasanCtrl,
                        maxLines: 3,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.userTextWhite,
                        ),
                        decoration: dekorasi(
                          hint:
                              'Jelaskan secara detail alasan mengapa koreksi ini diajukan...',
                        ),
                      ),
                      const SizedBox(height: 12),

                      const Text(
                        'Bukti Pendukung (Foto/Screenshot)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.userTextWhite,
                        ),
                      ),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () async {
                          final dipilih = await Lampiran.pilih(
                            ekstensi: PresensiService.ekstensiLampiran,
                            maksByte: PresensiService.maksLampiranByte,
                            onError: (pesan) =>
                                setModalState(() => error = pesan),
                          );
                          if (dipilih != null) {
                            setModalState(() => lampiran = dipilih);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.userCardSubtle,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.userCardBorder),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Pilih File',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.userTextWhite,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  lampiran != null
                                      ? '${lampiran!.nama} (${lampiran!.ukuranTeks})'
                                      : 'Belum ada file',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: lampiran != null
                                        ? AppColors.userTextWhite
                                        : AppColors.userTextMuted,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (lampiran != null)
                                InkWell(
                                  onTap: () =>
                                      setModalState(() => lampiran = null),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: AppColors.userTextMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Format: JPG, PNG, PDF. Maks 5MB.',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.userTextMuted,
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          error!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.userCardBorder),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: mengirim ? null : () => Navigator.pop(ctx),
                          child: const Text(
                            'Batal',
                            style: TextStyle(color: AppColors.userTextMuted),
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: mengirim ? null : kirim,
                          icon: mengirim
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 14),
                          label: const Text(
                            'Kirim Pengajuan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.userLimeAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static void showDetailPresensiModal({
    required BuildContext context,
    required Absensi data,
  }) {
    final warna = UserUi.warnaStatus(data.status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        decoration: const BoxDecoration(
          color: AppColors.userCardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.userCardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    color: AppColors.userLimeAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Detail Presensi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.userTextWhite,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.userTextMuted,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.userCardBorder),

            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data.tanggal != null
                              ? Fmt.tanggalPanjang(data.tanggal!)
                              : '-',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userTextWhite,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: warna.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          data.statusLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: warna,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildDetailCheckBlock(
                          context: ctx,
                          title: 'CHECK-IN MASUK',
                          jam: data.checkInAt != null
                              ? '${Fmt.jam(data.checkInAt!)} WIB'
                              : '--:--',
                          status: data.terlambat
                              ? 'Terlambat ${data.menitTerlambat} menit'
                              : 'Tepat Waktu',
                          jarak: data.jarakMasuk != null
                              ? '${LokasiService.formatJarak(data.jarakMasuk!)} dari titik pusat'
                              : 'Jarak tidak tercatat',
                          selfieUrl: data.selfieMasukUrl,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDetailCheckBlock(
                          context: ctx,
                          title: 'CHECK-OUT PULANG',
                          jam: data.checkOutAt != null
                              ? '${Fmt.jam(data.checkOutAt!)} WIB'
                              : '--:--',
                          status: data.checkOutAt != null
                              ? 'Tercatat'
                              : 'Belum Pulang',
                          jarak: '',
                          selfieUrl: data.selfiePulangUrl,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total Waktu Kerja:',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.userTextMuted,
                            ),
                          ),
                        ),
                        Text(
                          data.checkOutAt != null ? data.totalKerja : '-',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.userLimeAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.userCardSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.userCardBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: AppColors.userLimeAccent,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            (data.catatan ?? '').isNotEmpty
                                ? data.catatan!
                                : 'Presensi terverifikasi otomatis via GPS geofence PLTU Adipala.',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.userTextMuted,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.userCardSubtle,
                    foregroundColor: AppColors.userTextWhite,
                    side: const BorderSide(color: AppColors.userCardBorder),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildDetailCheckBlock({
    required BuildContext context,
    required String title,
    required String jam,
    required String status,
    required String jarak,
    String? selfieUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.userCardSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.userCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextMuted,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            jam,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.userTextWhite,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            status,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF10B981),
              fontWeight: FontWeight.bold,
            ),
          ),
          if (jarak.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '📍 $jarak',
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.userTextMuted,
              ),
            ),
          ],
          if (selfieUrl != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: GestureDetector(
                onTap: () => UserUi.bukaUrl(context, selfieUrl),
                child: Image.network(
                  selfieUrl,
                  height: 90,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Text(
                    'Selfie tidak dapat dimuat',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.userTextMuted,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// GPS status on the attendance page (distance and accuracy relative to the office).
class InfoGps {
  final bool mencari;
  final double? jarak;
  final double? akurasi;
  final String? error;
  final bool bukaPengaturan;

  const InfoGps({
    this.mencari = false,
    this.jarak,
    this.akurasi,
    this.error,
    this.bukaPengaturan = false,
  });

  /// Same rule as the server: within the radius and GPS accuracy of at most 100 m.
  bool dalamJangkauan(int radius) =>
      jarak != null && jarak! <= radius + (akurasi ?? 20).clamp(0, 100);
}
