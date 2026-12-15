import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/core/theme/theme_controller.dart';
import 'package:ubsi_sport/services/notification_service.dart';
import 'package:ubsi_sport/services/session_timeout_service.dart';
import 'package:ubsi_sport/views/auth/auth_wrapper.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void _goToLoginAfterExpiry() {
  final navigator = appNavigatorKey.currentState;
  if (navigator == null) {
    Future.delayed(const Duration(milliseconds: 200), _goToLoginAfterExpiry);
    return;
  }

  navigator.pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) => AuthWrapper(
        initialNotice: SessionTimeoutService.instance.takePendingNotice(),
      ),
    ),
    (route) => false,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Initialize Indonesian date formatting for intl
  await initializeDateFormatting('id_ID', null);

  // Initialize Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  // Initialize local notification storage and platform channels.
  await NotificationService.instance.initialize();

  // Load saved theme mode (system/light/dark).
  await ThemeController.instance.load();

  // Logout otomatis setelah 10 menit tanpa aktivitas.
  SessionTimeoutService.instance.initialize();
  SessionTimeoutService.instance.onExpired = _goToLoginAfterExpiry;

  runApp(const UbsiSportApp());
}

class UbsiSportApp extends StatelessWidget {
  const UbsiSportApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Pastikan timer idle tetap aktif meskipun aplikasi di-hot reload.
    SessionTimeoutService.instance.initialize();
    SessionTimeoutService.instance.onExpired = _goToLoginAfterExpiry;

    final themeController = ThemeController.instance;
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'UBSI Tegal Sport',
          navigatorKey: appNavigatorKey,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.mode,
          locale: const Locale('id', 'ID'),
          supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            return Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) =>
                  SessionTimeoutService.instance.recordActivity(),
              onPointerMove: (_) =>
                  SessionTimeoutService.instance.recordActivity(),
              onPointerHover: (_) =>
                  SessionTimeoutService.instance.recordActivity(),
              onPointerSignal: (_) =>
                  SessionTimeoutService.instance.recordActivity(),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const AuthWrapper(),
        );
      },
    );
  }
}
