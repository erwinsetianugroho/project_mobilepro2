import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/services/auth_service.dart';
import 'package:ubsi_sport/services/notification_service.dart';
import 'package:ubsi_sport/services/session_timeout_service.dart';
import 'package:ubsi_sport/views/admin/admin_main_navigation.dart';
import 'package:ubsi_sport/views/home/main_navigation.dart';
import 'package:ubsi_sport/widgets/sport_loading_view.dart';

class LoginLoadingScreen extends StatefulWidget {
  final String email;
  final String password;

  const LoginLoadingScreen({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  State<LoginLoadingScreen> createState() => _LoginLoadingScreenState();
}

class _LoginLoadingScreenState extends State<LoginLoadingScreen> {
  static const _minimumDisplay = Duration(seconds: 5);

  final _authService = AuthService();
  bool _started = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (_started) return;
    _started = true;

    final stopwatch = Stopwatch()..start();

    try {
      await _authService.signIn(email: widget.email, password: widget.password);

      final profile = await _authService.getCurrentProfile();

      final remaining = _minimumDisplay - stopwatch.elapsed;
      if (remaining > Duration.zero) {
        await Future.delayed(remaining);
      }

      if (!mounted || _finished) return;

      if (profile == null) {
        _fail('Profil pengguna tidak ditemukan. Silakan hubungi admin.');
        return;
      }

      SessionTimeoutService.instance.onSessionStarted();

      if (profile.isAdmin) {
        await NotificationService.instance.stop();
        if (!mounted || _finished) return;
        _goTo(AdminMainNavigation(profile: profile));
      } else {
        unawaited(NotificationService.instance.startForUser(profile));
        _goTo(MainNavigation(profile: profile));
      }
    } on AuthException catch (e) {
      _fail(_mapAuthError(e.message));
    } catch (e) {
      _fail('Login gagal: ${e.toString()}');
    }
  }

  String _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Silakan buka Supabase Dashboard -> Authentication -> Users -> klik titik tiga di samping user -> Confirm User.';
    }
    if (lower.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah. Silakan periksa kembali.';
    }
    return message;
  }

  void _fail(String message) {
    if (!mounted || _finished) return;
    _finished = true;
    Navigator.of(context).pop(message);
  }

  void _goTo(Widget target) {
    if (!mounted || _finished) return;
    _finished = true;

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => target,
        transitionDuration: const Duration(milliseconds: 650),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.deepBackground,
        body: SportLoadingView(),
      ),
    );
  }
}
