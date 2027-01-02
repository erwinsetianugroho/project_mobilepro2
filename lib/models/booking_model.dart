import 'package:flutter/material.dart';
import 'package:ubsi_sport/models/field_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';

class BookingModel {
  final String id;
  final String userId;
  final String fieldId;
  final DateTime bookingDate;
  final String startTime;
  final String endTime;
  final String kategoriPemesan;
  final int totalPrice;
  final String paymentMethod;
  final String? paymentProofUrl;
  final String status;
  final String? notes;
  final DateTime? createdAt;
  final FieldModel? field;
  final ProfileModel? profile;

  BookingModel({
    required this.id,
    required this.userId,
    required this.fieldId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.kategoriPemesan,
    required this.totalPrice,
    required this.paymentMethod,
    this.paymentProofUrl,
    required this.status,
    this.notes,
    this.createdAt,
    this.field,
    this.profile,
  });

  bool get isCash => paymentMethod == 'kasir_tunai';

  bool get isActive =>
      status == 'menunggu_pembayaran' || status == 'menunggu_konfirmasi';

  bool get isCompleted => status == 'lunas';

  bool get isCancelled => status == 'dibatalkan';

  bool get canUploadProof => !isCash && status == 'menunggu_pembayaran';

  String get shortId =>
      id.length > 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();

  String get paymentMethodDisplay =>
      isCash ? 'Bayar Tunai di Kasir' : 'Transfer Bank';

  double get durationHours {
    final startMinutes = _minutesFromTime(startTime);
    final endMinutes = _minutesFromTime(endTime);
    if (startMinutes == null ||
        endMinutes == null ||
        endMinutes <= startMinutes) {
      return 1;
    }
    return (endMinutes - startMinutes) / 60;
  }

  String get durationLabel {
    final hours = durationHours;
    if (hours == hours.roundToDouble()) {
      return '${hours.toInt()} jam';
    }
    return '${hours.toStringAsFixed(1).replaceAll('.', ',')} jam';
  }

  static int? _minutesFromTime(String value) {
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return hour * 60 + minute;
  }

  String get statusDisplay {
    switch (status) {
      case 'menunggu_pembayaran':
        return isCash ? 'Menunggu Bayar di Kasir' : 'Menunggu Pembayaran';
      case 'menunggu_konfirmasi':
        return 'Menunggu Konfirmasi';
      case 'lunas':
        return 'Disetujui / Lunas';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'menunggu_pembayaran':
        return const Color(0xFFF59E0B);
      case 'menunggu_konfirmasi':
        return const Color(0xFF3B82F6);
      case 'lunas':
        return const Color(0xFF10B981);
      case 'dibatalkan':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fieldId: json['field_id'] as String,
      bookingDate: DateTime.parse(json['booking_date'] as String),
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      kategoriPemesan: json['kategori_pemesan'] as String? ?? 'umum',
      totalPrice: (json['total_price'] as num).toInt(),
      paymentMethod: json['payment_method'] as String? ?? 'transfer_bank',
      paymentProofUrl: json['payment_proof_url'] as String?,
      status: json['status'] as String? ?? 'menunggu_pembayaran',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      field: json['fields'] != null
          ? FieldModel.fromJson(json['fields'])
          : null,
      profile: json['profiles'] != null
          ? ProfileModel.fromJson(json['profiles'])
          : null,
    );
  }
}
