import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

/// A picked attachment that passed the format and size checks.
class LampiranTerpilih {
  final PlatformFile file;
  final int ukuran;

  LampiranTerpilih(this.file, this.ukuran);

  String get nama => file.name;

  String get ukuranTeks => Lampiran.formatUkuran(ukuran);

  // Read the bytes instead of the path: Android storage may return a content:// URI without a local file.
  Future<MultipartFile> toMultipart() async =>
      MultipartFile.fromBytes(await file.readAsBytes(), filename: file.name);
}

class Lampiran {
  /// Opens the file picker. Returns null when cancelled or when the file fails
  /// the checks (the reason is passed to [onError]).
  static Future<LampiranTerpilih?> pilih({
    required List<String> ekstensi,
    required int maksByte,
    required void Function(String pesan) onError,
  }) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ekstensi,
    );
    if (file == null) return null;

    if (!ekstensi.contains(file.extension?.toLowerCase())) {
      onError(
        'Format lampiran harus ${ekstensi.map((e) => e.toUpperCase()).join(', ')}.',
      );
      return null;
    }

    final ukuran = file.lengthSync() ?? await file.length() ?? 0;
    if (ukuran > maksByte) {
      onError('Ukuran lampiran maksimal ${formatUkuran(maksByte)}.');
      return null;
    }

    return LampiranTerpilih(file, ukuran);
  }

  /// Human-readable size, e.g. `193 B`, `250 KB`, `1,5 MB`.
  static String formatUkuran(int byte) {
    if (byte < 1024) return '$byte B';
    if (byte < 1024 * 1024) return '${(byte / 1024).toStringAsFixed(0)} KB';
    final mb = byte / (1024 * 1024);
    return '${(mb == mb.roundToDouble() ? mb.toStringAsFixed(0) : mb.toStringAsFixed(1)).replaceAll('.', ',')} MB';
  }
}
