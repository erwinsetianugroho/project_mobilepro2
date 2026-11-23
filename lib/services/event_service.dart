import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/models/event_model.dart';

class EventService {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const maxPosterSizeBytes = 4 * 1024 * 1024;
  static const _posterBucket = 'payment-proofs';

  Future<String> uploadEventPoster(XFile imageFile) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final bytes = await imageFile.readAsBytes();
    if (bytes.length > maxPosterSizeBytes) {
      throw Exception('Ukuran poster maksimal 4 MB');
    }

    final rawExt = imageFile.name.split('.').last.toLowerCase();
    final fileExt =
        const ['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(rawExt)
        ? rawExt
        : 'jpg';
    final fileName =
        'event_${user.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final path = 'posters/$fileName';

    await _supabase.storage
        .from(_posterBucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _contentTypeFor(fileExt),
            upsert: true,
          ),
        );

    return _supabase.storage.from(_posterBucket).getPublicUrl(path);
  }

  String _contentTypeFor(String fileExt) {
    switch (fileExt) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }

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
