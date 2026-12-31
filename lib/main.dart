import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/api_client.dart';
import 'services/app_navigator.dart';
import 'services/auth_service.dart';
import 'services/role_router.dart';
import 'views/login/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  // Return to the login page from anywhere when the session expires or the token is revoked.
  ApiClient.instance.onUnauthorized = () {
    AuthService.clearSession();
    appNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  };

  final sesiTersimpan = await AuthService.restoreSession();
  runApp(MyApp(sesiTersimpan: sesiTersimpan));
}

class MyApp extends StatelessWidget {
  final bool sesiTersimpan;

  const MyApp({super.key, this.sesiTersimpan = false});

  @override
  Widget build(BuildContext context) {
    final akun = AuthService.currentUser;

    return MaterialApp(
      title: 'Sincos Mobile',
      navigatorKey: appNavigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Inter',
      ),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Restore a remembered session straight to the role's home page; otherwise show login.
      home: sesiTersimpan && akun != null
          ? RoleRouter.halamanAwal(akun)
          : const LoginPage(),
    );
  }
}
