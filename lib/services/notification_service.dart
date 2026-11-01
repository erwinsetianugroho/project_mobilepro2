import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:ubsi_sport/models/app_notification.dart';
import 'package:ubsi_sport/models/booking_model.dart';
import 'package:ubsi_sport/models/event_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/booking_service.dart';
import 'package:ubsi_sport/services/event_service.dart';

class NotificationService extends ChangeNotifier with WidgetsBindingObserver {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const _channelId = 'ubsi_sport_notifications';
  static const _channelName = 'Notifikasi UBSI Sport';
  static const _channelDescription =
      'Pengingat jadwal, perubahan status pembayaran, dan informasi event baru.';

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final BookingService _bookingService = BookingService();
  final EventService _eventService = EventService();
  final SupabaseClient _supabase = Supabase.instance.client;

  SharedPreferences? _prefs;
  bool _initialized = false;
  bool _localNotificationsEnabled = false;
  bool _isStarting = false;
  bool _isSyncing = false;
  bool _syncQueued = false;
  String? _userId;
  String? _pendingReadId;
  List<AppNotification> _notifications = [];
  Map<String, String>? _knownBookingStatuses;
  Set<String>? _knownEventIds;
  StreamSubscription<List<Map<String, dynamic>>>? _bookingSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _eventSubscription;
  Timer? _syncDebounce;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  bool get isReady => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);

    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      _localNotificationsEnabled = false;
      return;
    }

    try {
      tz_data.initializeTimeZones();
      try {
        final timezone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(timezone.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      }

      final initialized = await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: _handleNotificationResponse,
      );
      _localNotificationsEnabled = initialized ?? true;

      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
    } catch (_) {
      _localNotificationsEnabled = false;
    }
  }

  Future<void> startForUser(ProfileModel profile) async {
    if (_userId == profile.id && !_isStarting) {
      await sync();
      return;
    }
    if (_isStarting && _userId == profile.id) return;

    _isStarting = true;
    _userId = profile.id;
    try {
      await initialize();
      await _cancelSubscriptions();
      await _loadUserState(profile.id);
      notifyListeners();

      await _requestPermissions();
      await sync();
      _subscribeRealtime(profile.id);
    } finally {
      _isStarting = false;
    }
  }

  Future<void> stop() async {
    _syncDebounce?.cancel();
    _syncDebounce = null;
    await _cancelSubscriptions();

    _userId = null;
    _notifications = [];
    _knownBookingStatuses = null;
    _knownEventIds = null;
    _pendingReadId = null;
    notifyListeners();

    if (_localNotificationsEnabled) {
      try {
        await _plugin.cancelAllPendingNotifications();
      } catch (_) {}
    }
  }

  Future<void> sync() async {
    if (_userId == null) return;
    if (_isSyncing) {
      _syncQueued = true;
      return;
    }

    _isSyncing = true;
    try {
      var bookingsLoaded = false;
      var eventsLoaded = false;
      var bookings = <BookingModel>[];
      var events = <EventModel>[];

      try {
        bookings = await _bookingService.getMyBookings();
        bookingsLoaded = true;
      } catch (_) {}

      try {
        events = await _eventService.getPublishedEvents();
        eventsLoaded = true;
      } catch (_) {}

      if (!bookingsLoaded && !eventsLoaded) return;

      final isFirstBookingSync = _knownBookingStatuses == null;
      final isFirstEventSync = _knownEventIds == null;

      if (bookingsLoaded) {
        for (final booking in bookings) {
          if (!isFirstBookingSync) {
            _notifyBookingStatusChange(booking);
          }
          _maybeAddH1Reminder(booking);
          unawaited(_scheduleBookingReminder(booking));
        }
        _knownBookingStatuses = {
          for (final booking in bookings) booking.id: booking.status,
        };
      }

      if (eventsLoaded) {
        if (!isFirstEventSync) {
          for (final event in events) {
            if (!event.isPast && !_knownEventIds!.contains(event.id)) {
              _addNotification(
                AppNotification(
                  id: 'event-${event.id}',
                  title: 'Event baru: ${event.title}',
                  body: '${event.formattedDate} • ${event.location}',
                  type: AppNotificationType.event,
                  createdAt: DateTime.now(),
                  eventId: event.id,
                ),
              );
            }
          }
        }
        _knownEventIds = events.map((event) => event.id).toSet();
      }

      _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (_notifications.length > 100) {
        _notifications = _notifications.take(100).toList();
      }

      await _saveState();
      notifyListeners();
    } finally {
      _isSyncing = false;
      if (_syncQueued) {
        _syncQueued = false;
        unawaited(sync());
      }
    }
  }

  Future<void> markAsRead(String id) async {
    if (_userId == null) {
      _pendingReadId = id;
      return;
    }

    final index = _notifications.indexWhere(
      (notification) => notification.id == id,
    );
    if (index == -1 || _notifications[index].isRead) return;

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
    await _saveNotifications();
  }

  Future<void> markAllAsRead() async {
    if (_notifications.every((notification) => notification.isRead)) return;
    _notifications = _notifications
        .map((notification) => notification.copyWith(isRead: true))
        .toList();
    notifyListeners();
    await _saveNotifications();
  }

  Future<void> clearAll() async {
    _notifications = [];
    notifyListeners();
    await _saveNotifications();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _userId != null) {
      unawaited(sync());
    }
  }

  Future<void> _requestPermissions() async {
    if (!_localNotificationsEnabled) return;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
    } catch (_) {}
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    unawaited(markAsRead(payload));
  }

  void _notifyBookingStatusChange(BookingModel booking) {
    final previousStatus = _knownBookingStatuses?[booking.id];
    if (previousStatus == null || previousStatus == booking.status) return;

    final fieldName = booking.field?.name ?? 'Lapangan';
    final date = _formatDate(booking.bookingDate);
    final time =
        '${_shortTime(booking.startTime)} - ${_shortTime(booking.endTime)} WIB';

    late final String title;
    late final String body;
    late final AppNotificationType type;

    switch (booking.status) {
      case 'lunas':
        title = 'Pembayaran disetujui';
        body =
            'Booking $fieldName pada $date pukul $time sudah lunas. Sampai jumpa di lapangan!';
        type = AppNotificationType.payment;
      case 'dibatalkan':
        title = 'Pemesanan dibatalkan';
        body = 'Booking $fieldName pada $date pukul $time telah dibatalkan.';
        type = AppNotificationType.booking;
      case 'menunggu_konfirmasi':
        title = 'Bukti pembayaran diterima';
        body =
            'Bukti bayar untuk $fieldName pada $date sedang menunggu verifikasi admin.';
        type = AppNotificationType.payment;
      case 'menunggu_pembayaran':
        title = 'Menunggu pembayaran';
        body =
            'Booking $fieldName pada $date pukul $time belum dibayar. Segera unggah bukti bayar.';
        type = AppNotificationType.payment;
      default:
        return;
    }

    _addNotification(
      AppNotification(
        id: 'booking-${booking.id}-${booking.status}-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
        bookingId: booking.id,
      ),
    );
  }

  void _maybeAddH1Reminder(BookingModel booking) {
    if (booking.status == 'dibatalkan') return;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final bookingDay = DateTime(
      booking.bookingDate.year,
      booking.bookingDate.month,
      booking.bookingDate.day,
    );
    if (bookingDay != tomorrow) return;

    final id = 'reminder-${booking.id}-${_dateKey(bookingDay)}';
    if (_notifications.any((notification) => notification.id == id)) return;

    final fieldName = booking.field?.name ?? 'lapangan';
    final time =
        '${_shortTime(booking.startTime)} - ${_shortTime(booking.endTime)}';

    _addNotification(
      AppNotification(
        id: id,
        title: 'Pengingat H-1',
        body:
            'Besok ada jadwal $fieldName pukul $time WIB. Jangan lupa datang tepat waktu!',
        type: AppNotificationType.reminder,
        createdAt: DateTime.now(),
        bookingId: booking.id,
      ),
      showLocal: false,
    );
  }

  Future<void> _scheduleBookingReminder(BookingModel booking) async {
    if (!_localNotificationsEnabled) return;

    final reminderId = _notificationId('booking-reminder-${booking.id}');
    final bookingDay = DateTime(
      booking.bookingDate.year,
      booking.bookingDate.month,
      booking.bookingDate.day,
    );
    final reminderDay = bookingDay.subtract(const Duration(days: 1));
    final reminderDate = tz.TZDateTime(
      tz.local,
      reminderDay.year,
      reminderDay.month,
      reminderDay.day,
      9,
    );

    try {
      if (booking.status == 'dibatalkan' ||
          !reminderDate.isAfter(tz.TZDateTime.now(tz.local))) {
        await _plugin.cancel(id: reminderId);
        return;
      }

      final fieldName = booking.field?.name ?? 'lapangan';
      final time =
          '${_shortTime(booking.startTime)} - ${_shortTime(booking.endTime)}';

      await _plugin.zonedSchedule(
        id: reminderId,
        scheduledDate: reminderDate,
        notificationDetails: _notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: 'Pengingat H-1',
        body:
            'Besok ada jadwal $fieldName pukul $time WIB. Jangan lupa datang tepat waktu!',
        payload: 'reminder-${booking.id}',
      );
    } catch (_) {}
  }

  bool _addNotification(AppNotification notification, {bool showLocal = true}) {
    if (_notifications.any((item) => item.id == notification.id)) return false;
    _notifications.insert(0, notification);
    if (showLocal) unawaited(_showLocalNotification(notification));
    return true;
  }

  Future<void> _showLocalNotification(AppNotification notification) async {
    if (!_localNotificationsEnabled) return;

    try {
      await _plugin.show(
        id: _notificationId(notification.id),
        title: notification.title,
        body: notification.body,
        notificationDetails: _notificationDetails,
        payload: notification.id,
      );
    } catch (_) {}
  }

  void _subscribeRealtime(String userId) {
    _bookingSubscription?.cancel();
    _eventSubscription?.cancel();

    try {
      _bookingSubscription = _supabase
          .from('bookings')
          .stream(primaryKey: ['id'])
          .eq('user_id', userId)
          .listen((_) => _scheduleSync());
    } catch (_) {}

    try {
      _eventSubscription = _supabase
          .from('events')
          .stream(primaryKey: ['id'])
          .eq('is_published', true)
          .listen((_) => _scheduleSync());
    } catch (_) {}
  }

  void _scheduleSync() {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(milliseconds: 600), () {
      unawaited(sync());
    });
  }

  Future<void> _cancelSubscriptions() async {
    await _bookingSubscription?.cancel();
    await _eventSubscription?.cancel();
    _bookingSubscription = null;
    _eventSubscription = null;
  }

  Future<void> _loadUserState(String userId) async {
    final prefs = _prefs;
    if (prefs == null) return;

    _notifications = [];
    final rawNotifications = prefs.getString(_notificationsKey(userId));
    if (rawNotifications != null) {
      try {
        final decoded = jsonDecode(rawNotifications);
        if (decoded is List) {
          _notifications = decoded
              .whereType<Map>()
              .map(
                (item) =>
                    AppNotification.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList();
        }
      } catch (_) {}
    }
    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    _knownBookingStatuses = null;
    final rawBookings = prefs.getString(_knownBookingsKey(userId));
    if (rawBookings != null) {
      try {
        _knownBookingStatuses = Map<String, String>.from(
          jsonDecode(rawBookings) as Map,
        );
      } catch (_) {}
    }

    _knownEventIds = null;
    final rawEvents = prefs.getString(_knownEventsKey(userId));
    if (rawEvents != null) {
      try {
        _knownEventIds = Set<String>.from(jsonDecode(rawEvents) as List);
      } catch (_) {}
    }

    final pendingReadId = _pendingReadId;
    if (pendingReadId != null) {
      final index = _notifications.indexWhere(
        (notification) => notification.id == pendingReadId,
      );
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        await _saveNotifications();
      }
      _pendingReadId = null;
    }
  }

  Future<void> _saveState() async {
    final prefs = _prefs;
    final userId = _userId;
    if (prefs == null || userId == null) return;

    await _saveNotifications();
    if (_knownBookingStatuses != null) {
      await prefs.setString(
        _knownBookingsKey(userId),
        jsonEncode(_knownBookingStatuses),
      );
    }
    if (_knownEventIds != null) {
      await prefs.setString(
        _knownEventsKey(userId),
        jsonEncode(_knownEventIds!.toList()),
      );
    }
  }

  Future<void> _saveNotifications() async {
    final prefs = _prefs;
    final userId = _userId;
    if (prefs == null || userId == null) return;

    await prefs.setString(
      _notificationsKey(userId),
      jsonEncode(
        _notifications.map((notification) => notification.toJson()).toList(),
      ),
    );
  }

  String _notificationsKey(String userId) => 'ubsi_notifications_v1_$userId';

  String _knownBookingsKey(String userId) =>
      'ubsi_notifications_bookings_v1_$userId';

  String _knownEventsKey(String userId) =>
      'ubsi_notifications_events_v1_$userId';

  int _notificationId(String key) {
    var hash = 0;
    for (final codeUnit in key.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }
    return hash;
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatDate(DateTime date) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _shortTime(String value) {
    final trimmed = value.trim();
    if (trimmed.length >= 5) return trimmed.substring(0, 5);
    return trimmed;
  }
}
