import 'package:intl/intl.dart';

/// Format tanggal & jam Bahasa Indonesia. Jam selalu ditampilkan dalam WIB (zona PLTU Adipala),
/// apa pun zona waktu perangkat.
class Fmt {
  static DateTime wib(DateTime dateTime) => dateTime.toUtc().add(const Duration(hours: 7));

  static DateTime nowWib() => wib(DateTime.now());

  /// "Minggu, 1 November 2026"
  static String tanggalPanjang(DateTime date) => DateFormat('EEEE, d MMMM y', 'id_ID').format(date);

  /// "1 Nov 2026"
  /// Skor 0–100 maksimal 2 desimal tanpa nol berlebih (85.95, 86, 88.5) — sama dengan tampilan web.
  static String skor(num nilai) {
    final teks = nilai.toStringAsFixed(2);
    return teks.contains('.') ? teks.replaceFirst(RegExp(r'\.?0+$'), '') : teks;
  }

  static String tanggalPendek(DateTime date) => DateFormat('d MMM y', 'id_ID').format(date);

  /// "November 2026"
  static String bulanTahun(DateTime date) => DateFormat('MMMM y', 'id_ID').format(date);

  /// "1 Okt – 31 Jan 2027"
  static String periode(DateTime mulai, DateTime selesai) =>
      '${DateFormat('d MMM', 'id_ID').format(mulai)} – ${DateFormat('d MMM y', 'id_ID').format(selesai)}';

  /// "08:05" (WIB)
  static String jam(DateTime dateTime) => DateFormat('HH:mm').format(wib(dateTime));

  /// "5 menit lalu", "3 jam lalu", "2 hari lalu", lalu tanggal pendek
  static String relatif(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return tanggalPendek(wib(dateTime));
  }

  static String sapaan() {
    final hour = nowWib().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }
}
