import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/auth_service.dart';
import 'package:ubsi_sport/services/notification_service.dart';
import 'package:ubsi_sport/views/admin/admin_dashboard_screen.dart';
import 'package:ubsi_sport/views/auth/login_screen.dart';
import 'package:ubsi_sport/views/home/main_navigation.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final _authService = AuthService();
  bool _isLoading = true;
  ProfileModel? _profile;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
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
      await NotificationService.instance.stop();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _profile = null;
        });
      }
      return;
    }

    final profile = await _authService.getCurrentProfile();
    if (mounted) {
      setState(() {
        _profile = profile;
        _isLoading = false;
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
        backgroundColor: Color(0xFF071426),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF00D2FF)),
        ),
      );
    }

    if (_profile == null) {
      return const LoginScreen();
    }

    if (_profile!.isAdmin) {
      return AdminDashboardScreen(profile: _profile!);
    }

    return MainNavigation(profile: _profile!);
  }
}
