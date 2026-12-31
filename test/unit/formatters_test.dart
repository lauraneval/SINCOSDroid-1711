import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:sincos/utils/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Fmt', () {
    test('converts any instant to WIB (UTC+7)', () {
      final wib = Fmt.wib(DateTime.utc(2026, 11, 1, 23, 30));

      expect(wib.day, 2);
      expect(wib.hour, 6);
      expect(wib.minute, 30);
    });

    test('formats clock times in WIB regardless of device time zone', () {
      expect(Fmt.jam(DateTime.utc(2026, 11, 1, 1, 5)), '08:05');
    });

    test('formats scores with at most two decimals and no trailing zeros', () {
      expect(Fmt.skor(86), '86');
      expect(Fmt.skor(88.5), '88.5');
      expect(Fmt.skor(85.954), '85.95');
      expect(Fmt.skor(90.10), '90.1');
    });

    test('formats an internship period in Indonesian', () {
      final teks = Fmt.periode(DateTime(2026, 10, 1), DateTime(2027, 1, 31));

      expect(teks, '1 Okt – 31 Jan 2027');
    });
  });
}
