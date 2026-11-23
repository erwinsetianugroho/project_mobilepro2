import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ubsi_sport/models/booking_model.dart';

class BookingConflictException implements Exception {
  final String message;

  const BookingConflictException([
    this.message =
        'Slot ini baru saja dipesan pengguna lain. Silakan pilih jam lain.',
  ]);

  @override
  String toString() => message;
}

class BookingService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Create a new booking
  Future<BookingModel> createBooking({
    required String fieldId,
    required DateTime bookingDate,
    required String startTime,
    required String endTime,
    required String kategoriPemesan,
    required int totalPrice,
    required String paymentMethod,
    String? paymentProofUrl,
    String? notes,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Silakan login terlebih dahulu');

    await ensureSlotAvailable(
      fieldId: fieldId,
      bookingDate: bookingDate,
      startTime: startTime,
      endTime: endTime,
    );
    await _ensureProfileRow();

    final status = paymentMethod == 'kasir_tunai'
        ? 'menunggu_pembayaran'
        : (paymentProofUrl != null
              ? 'menunggu_konfirmasi'
              : 'menunggu_pembayaran');

    final data = {
      'user_id': user.id,
      'field_id': fieldId,
      'booking_date': DateFormat('yyyy-MM-dd').format(bookingDate),
      'start_time': startTime,
      'end_time': endTime,
      'kategori_pemesan': kategoriPemesan,
      'total_price': totalPrice,
      'payment_method': paymentMethod,
      'payment_proof_url': paymentProofUrl,
      'status': status,
      'notes': notes,
    };

    try {
      final response = await _supabase
          .from('bookings')
          .insert(data)
          .select('*, fields(*)')
          .single();

      return BookingModel.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == '23P01') {
        throw const BookingConflictException();
      }
      rethrow;
    }
  }

  // Cek bentrok sebelum insert. Ini mengurangi peluang double-booking,
  // sedangkan constraint bookings_no_overlap di database menjadi pengaman terakhir.
  Future<void> ensureSlotAvailable({
    required String fieldId,
    required DateTime bookingDate,
    required String startTime,
    required String endTime,
  }) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(bookingDate);

    try {
      final conflict = await _supabase.rpc(
        'has_booking_conflict',
        params: {
          'p_field_id': fieldId,
          'p_booking_date': dateStr,
          'p_start_time': startTime,
          'p_end_time': endTime,
        },
      );
      if (conflict == true) {
        throw const BookingConflictException();
      }
      return;
    } on PostgrestException {
      // RPC belum tersedia, gunakan query langsung sebagai fallback.
    }

    final conflicts = await _supabase
        .from('bookings')
        .select('id')
        .eq('field_id', fieldId)
        .eq('booking_date', dateStr)
        .neq('status', 'dibatalkan')
        .lt('start_time', endTime)
        .gt('end_time', startTime)
        .limit(1);

    if ((conflicts as List).isNotEmpty) {
      throw const BookingConflictException();
    }
  }

  // Make sure the logged-in user has a row in public.profiles,
  // otherwise bookings.user_id foreign key will fail.
  Future<void> _ensureProfileRow() async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Silakan login terlebih dahulu');

    final existing = await _supabase
        .from('profiles')
        .select('id')
        .eq('id', user.id)
        .maybeSingle();
    if (existing != null) return;

    final meta = user.userMetadata ?? {};
    try {
      await _supabase.from('profiles').upsert({
        'id': user.id,
        'full_name':
            meta['full_name'] ??
            (user.email != null ? user.email!.split('@').first : 'Pengguna'),
        'phone': meta['phone'],
        'nim': meta['nim'],
        'kategori': meta['kategori'] ?? 'umum',
        'role': meta['role'] ?? 'user',
      });
    } catch (e) {
      throw Exception(
        'Profil pengguna belum ada di tabel "profiles" dan gagal dibuat otomatis. '
        'Jalankan SQL perbaikan profil di Supabase SQL Editor, atau periksa policy RLS tabel profiles. '
        'Detail: $e',
      );
    }
  }

  static const _maxProofSizeBytes = 5 * 1024 * 1024;

  // Upload payment proof photo to Supabase Storage bucket 'payment-proofs'
  Future<String> uploadPaymentProof(XFile imageFile) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final Uint8List bytes = await imageFile.readAsBytes();
    if (bytes.length > _maxProofSizeBytes) {
      throw Exception('Ukuran bukti bayar maksimal 5 MB');
    }

    final rawExt = imageFile.name.split('.').last.toLowerCase();
    final fileExt =
        const ['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(rawExt)
        ? rawExt
        : 'jpg';
    final fileName =
        '${user.id}_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final path = 'receipts/$fileName';

    await _supabase.storage
        .from('payment-proofs')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _contentTypeFor(fileExt),
            upsert: true,
          ),
        );

    return _supabase.storage.from('payment-proofs').getPublicUrl(path);
  }

  Future<void> deletePaymentProofByUrl(String url) async {
    const marker = '/payment-proofs/';
    final index = url.indexOf(marker);
    if (index == -1) return;

    final path = url.substring(index + marker.length);
    await _supabase.storage.from('payment-proofs').remove([path]);
  }

  // Upload / replace payment proof for an existing booking and mark it for verification
  Future<String> updatePaymentProof({
    required String bookingId,
    required XFile imageFile,
  }) async {
    final proofUrl = await uploadPaymentProof(imageFile);

    await _supabase
        .from('bookings')
        .update({
          'payment_proof_url': proofUrl,
          'status': 'menunggu_konfirmasi',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', bookingId);

    return proofUrl;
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

  // Fetch bookings for the logged-in user
  Future<List<BookingModel>> getMyBookings() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('bookings')
        .select('*, fields(*)')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => BookingModel.fromJson(json))
        .toList();
  }

  // Fetch one booking that belongs to the logged-in user
  Future<BookingModel?> getBookingById(String bookingId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final response = await _supabase
        .from('bookings')
        .select('*, fields(*)')
        .eq('id', bookingId)
        .eq('user_id', user.id)
        .maybeSingle();

    if (response == null) return null;
    return BookingModel.fromJson(response);
  }

  // Fetch all bookings for admin
  Future<List<BookingModel>> getAllBookingsForAdmin() async {
    final response = await _supabase
        .from('bookings')
        .select('*, fields(*), profiles(*)')
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => BookingModel.fromJson(json))
        .toList();
  }

  // Update status (by admin)
  Future<void> updateBookingStatus(String bookingId, String status) async {
    try {
      await _supabase
          .from('bookings')
          .update({
            'status': status,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', bookingId);
    } on PostgrestException catch (e) {
      if (e.code == '23P01') {
        throw const BookingConflictException(
          'Tidak bisa mengaktifkan booking ini karena slot sudah dipakai booking lain.',
        );
      }
      rethrow;
    }
  }
}
