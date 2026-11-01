import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/models/event_model.dart';

class EventService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String _dateToSql(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  Future<List<EventModel>> getPublishedEvents() async {
    final response = await _supabase
        .from('events')
        .select()
        .eq('is_published', true)
        .order('event_date', ascending: true);

    return (response as List).map((json) => EventModel.fromJson(json)).toList();
  }

  Future<EventModel?> getEventById(String id) async {
    final response = await _supabase
        .from('events')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return EventModel.fromJson(response);
  }

  Future<List<EventModel>> getAllEventsForAdmin() async {
    final response = await _supabase
        .from('events')
        .select()
        .order('event_date', ascending: false);

    return (response as List).map((json) => EventModel.fromJson(json)).toList();
  }

  Future<EventModel> createEvent({
    required String title,
    required String category,
    List<String> sportTypes = const [],
    required DateTime eventDate,
    String? startTime,
    String? endTime,
    required String location,
    String? description,
    String? posterUrl,
    String? registrationUrl,
    required bool isPublished,
  }) async {
    final response = await _supabase
        .from('events')
        .insert({
          'title': title,
          'category': category,
          'sport_types': sportTypes,
          'event_date': _dateToSql(eventDate),
          'start_time': startTime,
          'end_time': endTime,
          'location': location,
          'description': description,
          'poster_url': posterUrl,
          'registration_url': registrationUrl,
          'is_published': isPublished,
          'created_by': _supabase.auth.currentUser?.id,
        })
        .select()
        .single();

    return EventModel.fromJson(response);
  }

  Future<EventModel> updateEvent({
    required String id,
    required String title,
    required String category,
    List<String> sportTypes = const [],
    required DateTime eventDate,
    String? startTime,
    String? endTime,
    required String location,
    String? description,
    String? posterUrl,
    String? registrationUrl,
    required bool isPublished,
  }) async {
    final response = await _supabase
        .from('events')
        .update({
          'title': title,
          'category': category,
          'sport_types': sportTypes,
          'event_date': _dateToSql(eventDate),
          'start_time': startTime,
          'end_time': endTime,
          'location': location,
          'description': description,
          'poster_url': posterUrl,
          'registration_url': registrationUrl,
          'is_published': isPublished,
        })
        .eq('id', id)
        .select()
        .single();

    return EventModel.fromJson(response);
  }

  Future<void> deleteEvent(String id) async {
    await _supabase.from('events').delete().eq('id', id);
  }
}
