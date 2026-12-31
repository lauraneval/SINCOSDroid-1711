import 'package:flutter_test/flutter_test.dart';

import 'package:sincos/models/akun.dart';
import 'package:sincos/models/peserta.dart';
import 'package:sincos/services/pendaftaran_service.dart';

void main() {
  group('Akun', () {
    test('parses the login payload and derives initials', () {
      final akun = Akun.fromJson({
        'id': 7,
        'nama_lengkap': 'Rina Kartika Sari',
        'username': '2311102001',
        'email': 'rina@example.com',
        'role': 'Peserta',
        'role_key': 'peserta',
        'last_login_at': '2026-11-01T01:00:00Z',
      }, null);

      expect(akun.id, 7);
      expect(akun.isPeserta, isTrue);
      expect(akun.inisial, 'RK');
      expect(akun.lastLoginAt, DateTime.utc(2026, 11, 1, 1));
      expect(akun.mahasiswa, isNull);
    });

    test('falls back to safe defaults for missing fields', () {
      final akun = Akun.fromJson({'id': 1}, null);

      expect(akun.nama, isEmpty);
      expect(akun.inisial, '?');
      expect(akun.isPeserta, isFalse);
    });
  });

  group('KonfigurasiKantor', () {
    test('computes the late threshold from start time and tolerance', () {
      final kantor = KonfigurasiKantor.fromJson({
        'work_start_time': '07:50',
        'late_tolerance_minutes': 15,
      });

      expect(kantor.batasTerlambat, '08:05');
    });

    test('uses the default office geofence when the server omits it', () {
      final kantor = KonfigurasiKantor.fromJson({});

      expect(kantor.radiusMeter, 150);
      expect(kantor.jamMulai, '08:00');
      expect(kantor.batasTerlambat, '08:15');
    });
  });

  group('Evaluasi grading', () {
    test('matches the web grading boundaries', () {
      expect(Evaluasi.predikat(85), 'A');
      expect(Evaluasi.predikat(84.99), 'B');
      expect(Evaluasi.predikat(75), 'B');
      expect(Evaluasi.predikat(60), 'C');
      expect(Evaluasi.predikat(59.9), 'D');
    });

    test('maps scores to descriptive predicates', () {
      expect(Evaluasi.keterangan(90), 'Sangat Baik');
      expect(Evaluasi.keterangan(80), 'Baik');
      expect(Evaluasi.keterangan(65), 'Cukup');
      expect(Evaluasi.keterangan(10), 'Kurang');
    });
  });

  group('PendaftaranService.cariId', () {
    final opsi = [
      OpsiPendaftaran(1, 'Universitas Diponegoro'),
      OpsiPendaftaran(2, 'Telkom University'),
    ];

    test('matches names case-insensitively and ignores surrounding spaces', () {
      expect(PendaftaranService.cariId(opsi, '  telkom university '), 2);
    });

    test('returns null for a new institution name', () {
      expect(
        PendaftaranService.cariId(opsi, 'Politeknik Negeri Cilacap'),
        isNull,
      );
    });
  });
}
