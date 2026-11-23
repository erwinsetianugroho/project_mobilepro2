import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/auth_service.dart';
import 'package:ubsi_sport/services/notification_service.dart';
import 'package:ubsi_sport/services/session_timeout_service.dart';
import 'package:ubsi_sport/views/admin/admin_main_navigation.dart';
import 'package:ubsi_sport/views/auth/login_screen.dart';
import 'package:ubsi_sport/views/home/main_navigation.dart';
import 'package:ubsi_sport/widgets/sport_loading_view.dart';

class AuthWrapper extends StatefulWidget {
  final String? initialNotice;

  const AuthWrapper({super.key, this.initialNotice});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final _authService = AuthService();
  bool _isLoading = true;
  ProfileModel? _profile;
  String? _loginNotice;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _loginNotice = widget.initialNotice;
    _checkAuth();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      _,
    ) {
      _checkAuth();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkAuth() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      SessionTimeoutService.instance.onSessionEnded();
      await NotificationService.instance.stop();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _profile = null;
        });
      }
      return;
    }

    SessionTimeoutService.instance.onSessionStarted();

    final profile = await _authService.getCurrentProfile();
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
        _loginNotice = null;
      });
    }

    if (profile == null || profile.isAdmin) {
      await NotificationService.instance.stop();
      return;
    }

    await NotificationService.instance.startForUser(profile);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.deepBackground,
        body: SportLoadingView(
          messages: ['Memeriksa sesi…', 'Menyiapkan data…', 'Hampir siap…'],
        ),
      );
    }

    if (_profile == null) {
      return LoginScreen(notice: _loginNotice);
    }

    if (_profile!.isAdmin) {
      return AdminMainNavigation(profile: _profile!);
    }

    return MainNavigation(profile: _profile!);
  }
}
