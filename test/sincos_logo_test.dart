import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sincos/widgets/sincos_logo.dart';

void main() {
  testWidgets('SincosLogo renders in all styles (icon, horizontal, vertical)', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SincosLogo.icon(size: 40),
              SincosLogo.horizontal(size: 36, showSubtitle: true),
              SincosLogo.vertical(size: 80, showSubtitle: true),
              SincosLogo(size: 48, isDark: true),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(SincosLogo), findsNWidgets(4));
    expect(find.byType(SincosLogoIcon), findsNWidgets(4));
    expect(find.text('MOBILE'), findsNWidgets(3));
  });
}
