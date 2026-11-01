import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/models/field_model.dart';

class FieldService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get active fields list
  Future<List<FieldModel>> getFields() async {
    final response = await _supabase
        .from('fields')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: true);

    return (response as List).map((json) => FieldModel.fromJson(json)).toList();
  }

  // Get all fields (including inactive) for admin management
  Future<List<FieldModel>> getAllFieldsForAdmin() async {
    final response = await _supabase
        .from('fields')
        .select()
        .order('created_at', ascending: true);

    return (response as List).map((json) => FieldModel.fromJson(json)).toList();
  }

  Future<FieldModel> createField({
    required String name,
    required String type,
    required bool isIndoor,
    required double rating,
    required String location,
    String? description,
    String? imageUrl,
    required int hargaUmum,
    required int hargaMahasiswa,
    int hargaMalamUmum = 0,
    int hargaMalamMahasiswa = 0,
    required bool isActive,
  }) async {
    final response = await _supabase
        .from('fields')
        .insert({
          'name': name,
          'type': type,
          'is_indoor': isIndoor,
          'rating': rating,
          'location': location,
          'description': description,
          'image_url': imageUrl,
          'harga_umum': hargaUmum,
          'harga_mahasiswa': hargaMahasiswa,
          'harga_malam_umum': hargaMalamUmum,
          'harga_malam_mahasiswa': hargaMalamMahasiswa,
          'is_active': isActive,
        })
        .select()
        .single();

    return FieldModel.fromJson(response);
  }

  Future<FieldModel> updateField({
    required String id,
    required String name,
    required String type,
    required bool isIndoor,
    required double rating,
    required String location,
    String? description,
    String? imageUrl,
    required int hargaUmum,
    required int hargaMahasiswa,
    int hargaMalamUmum = 0,
    int hargaMalamMahasiswa = 0,
    required bool isActive,
  }) async {
    final response = await _supabase
        .from('fields')
        .update({
          'name': name,
          'type': type,
          'is_indoor': isIndoor,
          'rating': rating,
          'location': location,
          'description': description,
          'image_url': imageUrl,
          'harga_umum': hargaUmum,
          'harga_mahasiswa': hargaMahasiswa,
          'harga_malam_umum': hargaMalamUmum,
          'harga_malam_mahasiswa': hargaMalamMahasiswa,
          'is_active': isActive,
        })
        .eq('id', id)
        .select()
        .single();

    return FieldModel.fromJson(response);
  }

  Future<void> deleteField(String id) async {
    await _supabase.from('fields').delete().eq('id', id);
  }

  // Get booked start_times for a field on a specific date (excluding dibatalkan)
  Future<List<String>> getBookedSlots({
    required String fieldId,
    required DateTime date,
  }) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);

    try {
      final response = await _supabase.rpc(
        'get_booked_slots',
        params: {'p_field_id': fieldId, 'p_booking_date': dateStr},
      );
      return _parseBookedSlots(response as List);
    } on PostgrestException {
      // RPC belum tersedia, gunakan query langsung sebagai fallback.
    }

    final response = await _supabase
        .from('bookings')
        .select('start_time, end_time')
        .eq('field_id', fieldId)
        .eq('booking_date', dateStr)
        .neq('status', 'dibatalkan');

    return _parseBookedSlots(response as List);
  }

  // Ambil semua slot terpakai dalam rentang tanggal untuk menandai tanggal penuh.
  Future<Map<String, List<String>>> getBookedSlotsForRange({
    required String fieldId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final startStr = DateFormat('yyyy-MM-dd').format(startDate);
    final endStr = DateFormat('yyyy-MM-dd').format(endDate);

    try {
      final response = await _supabase.rpc(
        'get_booked_slots_range',
        params: {
          'p_field_id': fieldId,
          'p_start_date': startStr,
          'p_end_date': endStr,
        },
      );
      return _groupBookedSlotsByDate(response as List);
    } on PostgrestException {
      // RPC belum tersedia, gunakan query langsung sebagai fallback.
    }

    final response = await _supabase
        .from('bookings')
        .select('booking_date, start_time, end_time')
        .eq('field_id', fieldId)
        .neq('status', 'dibatalkan')
        .gte('booking_date', startStr)
        .lte('booking_date', endStr);

    return _groupBookedSlotsByDate(response as List);
  }

  List<String> _parseBookedSlots(List rows) {
    final bookedSlots = <String>[];
    for (final item in rows) {
      final start = (item['start_time'] as String).substring(0, 5);
      final end = (item['end_time'] as String).substring(0, 5);
      bookedSlots.add('$start - $end');
    }
    return bookedSlots;
  }

  Map<String, List<String>> _groupBookedSlotsByDate(List rows) {
    final result = <String, List<String>>{};
    for (final item in rows) {
      final rawDate = item['booking_date'];
      if (rawDate == null) continue;

      final dateKey = rawDate.toString().substring(0, 10);
      final start = (item['start_time'] as String).substring(0, 5);
      final end = (item['end_time'] as String).substring(0, 5);
      result.putIfAbsent(dateKey, () => []).add('$start - $end');
    }
    return result;
  }
}
