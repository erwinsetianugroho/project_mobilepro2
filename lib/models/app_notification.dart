enum AppNotificationType { booking, payment, event, reminder, system }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final AppNotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? bookingId;
  final String? eventId;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.bookingId,
    this.eventId,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      bookingId: bookingId,
      eventId: eventId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.name,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
      'booking_id': bookingId,
      'event_id': eventId,
    };
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Notifikasi',
      body: json['body'] as String? ?? '',
      type: _typeFromString(json['type'] as String?),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['is_read'] as bool? ?? false,
      bookingId: json['booking_id'] as String?,
      eventId: json['event_id'] as String?,
    );
  }

  static AppNotificationType _typeFromString(String? value) {
    switch (value) {
      case 'booking':
        return AppNotificationType.booking;
      case 'payment':
        return AppNotificationType.payment;
      case 'event':
        return AppNotificationType.event;
      case 'reminder':
        return AppNotificationType.reminder;
      default:
        return AppNotificationType.system;
    }
  }
}
