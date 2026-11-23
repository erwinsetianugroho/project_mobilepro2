import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/services/notification_service.dart';

/// Mengakhiri sesi login pengguna/admin secara otomatis setelah tidak ada
/// aktivitas selama [idleTimeout].
class SessionTimeoutService with WidgetsBindingObserver {
  SessionTimeoutService._();

  static final SessionTimeoutService instance = SessionTimeoutService._();

  // Default 10 menit. Saat menguji, jalankan dengan:
  // flutter run -d chrome --dart-define=SESSION_IDLE_MINUTES=1
  static const int _idleMinutes = int.fromEnvironment(
    'SESSION_IDLE_MINUTES',
    defaultValue: 5,
  );
  static const Duration idleTimeout = Duration(minutes: _idleMinutes);
  static const Duration _checkInterval = Duration(seconds: 15);
  static const Duration _activityThrottle = Duration(milliseconds: 750);
  static String get expiredNotice =>
      'Sesi login berakhir karena tidak ada aktivitas selama '
      '${idleTimeout.inMinutes} menit. Silakan masuk kembali.';

  Timer? _timer;
  DateTime _lastActivity = DateTime.now();
  bool _initialized = false;
  bool _expiring = false;
  String? _pendingNotice;

  /// Dipanggil setelah sesi diakhiri agar aplikasi kembali ke halaman login.
  VoidCallback? onExpired;

  void initialize() {
    if (_initialized) return;
    _initialized = true;
    _lastActivity = DateTime.now();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    _timer = Timer.periodic(_checkInterval, (_) => checkIdle());
    debugPrint(
      'SessionTimeoutService: aktif, timeout ${idleTimeout.inMinutes} menit.',
    );
  }

  bool _handleKeyEvent(KeyEvent event) {
    recordActivity();
    return false;
  }

  /// Dipanggil dari setiap interaksi pointer/keyboard di aplikasi.
  void recordActivity() {
    final now = DateTime.now();
    if (now.difference(_lastActivity) < _activityThrottle) return;
    _lastActivity = now;
  }

  /// Dipanggil saat sesi login berhasil dibuat/dipulihkan.
  void onSessionStarted() {
    initialize();
    _expiring = false;
    _pendingNotice = null;
    _lastActivity = DateTime.now();
  }

  /// Dipanggil saat sesi benar-benar berakhir (logout manual atau kedaluwarsa).
  void onSessionEnded() {
    _expiring = false;
    _lastActivity = DateTime.now();
  }

  /// Mengambil pesan sesi berakhir sekali saja (untuk ditampilkan di login).
  String? takePendingNotice() {
    final notice = _pendingNotice;
    _pendingNotice = null;
    return notice;
  }

  Future<void> checkIdle() async {
    if (!_initialized || _expiring) return;

    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) return;

    final idle = DateTime.now().difference(_lastActivity);
    final remaining = idleTimeout - idle;
    if (kDebugMode || remaining <= const Duration(minutes: 1)) {
      debugPrint(
        'SessionTimeoutService: idle ${idle.inSeconds}s/'
        '${idleTimeout.inSeconds}s (sisa ${remaining.inSeconds}s).',
      );
    }
    if (idle < idleTimeout) return;

    await _expireSession();
  }

  Future<void> _expireSession() async {
    if (_expiring) return;
    _expiring = true;

    try {
      _pendingNotice = expiredNotice;

      // Hapus sesi lokal lebih dulu agar logout tidak menunggu request jaringan.
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
      debugPrint('SessionTimeoutService: sesi berakhir karena tidak aktif.');

      unawaited(NotificationService.instance.stop());
    } catch (error) {
      debugPrint('SessionTimeoutService: gagal mengakhiri sesi: $error');
    } finally {
      _expiring = false;
      _lastActivity = DateTime.now();
      Timer.run(() => onExpired?.call());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkIdle();
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    if (_initialized) {
      WidgetsBinding.instance.removeObserver(this);
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
      _initialized = false;
    }
  }
}
