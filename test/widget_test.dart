import 'package:flutter_test/flutter_test.dart';

import 'package:sincos/main.dart';
import 'package:sincos/views/login/login_page.dart';

void main() {
  testWidgets('app starts on the login page when no session is stored', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Masuk ke Sistem'), findsOneWidget);
    expect(find.text('Ajukan Magang Baru'), findsOneWidget);
  });
}
