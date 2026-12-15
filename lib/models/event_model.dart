import 'package:flutter/material.dart';

class EventModel {
  final String id;
  final String title;
  final String category; // 'turnamen' | 'kegiatan'
  final List<String>
  sportTypes; // 'futsal' | 'badminton' | 'basket' | 'voli' | 'padel'
  final DateTime eventDate;
  final String? startTime;
  final String? endTime;
  final String location;
  final String? description;
  final String? posterUrl;
  final String? registrationUrl;
  final bool isPublished;
  final DateTime? createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.category,
    this.sportTypes = const [],
    required this.eventDate,
    this.startTime,
    this.endTime,
    required this.location,
    this.description,
    this.posterUrl,
    this.registrationUrl,
    this.isPublished = true,
    this.createdAt,
  });

  bool get isTurnamen => category == 'turnamen';

  String get categoryDisplay => isTurnamen ? 'Turnamen' : 'Kegiatan';

  String? get primarySportType => sportTypes.isEmpty ? null : sportTypes.first;

  List<String> get sportDisplayList => sportTypes.map(sportLabel).toList();

  String get sportDisplay =>
      sportTypes.isEmpty ? 'Umum' : sportTypes.map(sportLabel).join(' • ');

  static String sportLabel(String type) {
    switch (type) {
      case 'futsal':
        return 'Futsal';
      case 'badminton':
        return 'Badminton';
      case 'basket':
        return 'Basket';
      case 'voli':
        return 'Voli';
      case 'padel':
        return 'Padel';
      default:
        return type;
    }
  }

  DateTime get dateOnly =>
      DateTime(eventDate.year, eventDate.month, eventDate.day);

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get isToday => dateOnly == _today;

  bool get isPast => dateOnly.isBefore(_today);

  bool get isUpcoming => dateOnly.isAfter(_today);

  String? get statusLabel {
    if (isUpcoming) return 'Coming Soon';
    if (isToday) return 'Hari Ini';
    return null;
  }

  Color get statusColor =>
      isUpcoming ? const Color(0xFFF59E0B) : const Color(0xFF0D6EFD);

  String get dayNumber => eventDate.day.toString().padLeft(2, '0');

  String get monthShort => _months[eventDate.month - 1].toUpperCase();

  String get formattedDate =>
      '${_days[eventDate.weekday - 1]}, ${eventDate.day} ${_months[eventDate.month - 1]} ${eventDate.year}';

  String get timeRange {
    final start = (startTime ?? '').trim();
    final end = (endTime ?? '').trim();
    if (start.isEmpty) return '';
    final startLabel = start.length >= 5 ? start.substring(0, 5) : start;
    if (end.isEmpty) return '$startLabel WIB';
    final endLabel = end.length >= 5 ? end.substring(0, 5) : end;
    return '$startLabel - $endLabel WIB';
  }

  static const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _months = [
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

  static List<String> _parseSportTypes(Map<String, dynamic> json) {
    final raw = json['sport_types'];
    if (raw is List) {
      return raw
          .whereType<String>()
          .where((type) => type.trim().isNotEmpty)
          .toList();
    }

    final single = json['sport_type'] as String?;
    if (single != null && single.trim().isNotEmpty) {
      return [single.trim()];
    }

    return const [];
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Kegiatan UBSI',
      category: json['category'] as String? ?? 'turnamen',
      sportTypes: _parseSportTypes(json),
      eventDate: DateTime.parse(json['event_date'] as String),
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      location: json['location'] as String? ?? 'UBSI Tegal',
      description: json['description'] as String?,
      posterUrl: json['poster_url'] as String?,
      registrationUrl: json['registration_url'] as String?,
      isPublished: json['is_published'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
