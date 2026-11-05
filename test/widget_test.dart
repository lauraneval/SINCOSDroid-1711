// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sincos/main.dart';
import 'package:sincos/views/login/login_page.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets(
    'Login page Tanya Kami button opens FAQ bottom sheet with searchable and expandable questions',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // Pastikan tombol Tanya Kami ada di halaman Login
      final tanyaKamiBtn = find.text('Tanya Kami');
      expect(tanyaKamiBtn, findsOneWidget);

      // Klik tombol Tanya Kami
      await tester.tap(tanyaKamiBtn);
      await tester.pumpAndSettle();

      // Verifikasi bottom sheet FAQ terbuka
      expect(find.text('Tanya Kami - Pusat Bantuan & FAQ'), findsOneWidget);
      expect(find.text('Apakah PLTU Adipala menerima mahasiswa magang?'), findsOneWidget);
      expect(find.text('Apa saja persyaratan untuk mengajukan magang?'), findsOneWidget);

      // Klik salah satu accordion untuk membuka jawaban
      await tester.tap(find.text('Apakah PLTU Adipala menerima mahasiswa magang?'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('PT PLN Indonesia Power UBP Jawa Tengah 2 Adipala menerima mahasiswa'),
        findsOneWidget,
      );

      // Filter dengan kolom pencarian
      final searchField = find.widgetWithText(TextField, 'Cari pertanyaan atau kata kunci...');
      expect(searchField, findsOneWidget);
      await tester.enterText(searchField, 'persyaratan');
      await tester.pumpAndSettle();

      expect(find.text('Apa saja persyaratan untuk mengajukan magang?'), findsOneWidget);
      expect(find.text('Apakah PLTU Adipala menerima mahasiswa magang?'), findsNothing);

      // Tutup bottom sheet
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Tanya Kami - Pusat Bantuan & FAQ'), findsNothing);
    },
  );
}
