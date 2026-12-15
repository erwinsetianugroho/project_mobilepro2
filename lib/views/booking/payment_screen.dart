import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/booking_model.dart';
import 'package:ubsi_sport/services/booking_service.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _bookingService = BookingService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  XFile? _pickedImage;
  Uint8List? _pickedBytes;
  bool _isUploading = false;

  bool get _isCash => widget.booking.paymentMethod == 'kasir_tunai';

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedImage = picked;
        _pickedBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_camera_rounded,
                color: AppTheme.primaryBlue,
              ),
              title: const Text('Ambil Foto Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppTheme.primaryBlue,
              ),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitProof() async {
    if (_pickedImage == null) return;

    setState(() => _isUploading = true);
    try {
      await _bookingService.updatePaymentProof(
        bookingId: widget.booking.id,
        imageFile: _pickedImage!,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bukti pembayaran berhasil dikirim. Menunggu verifikasi admin.',
          ),
          backgroundColor: AppTheme.statusSuccess,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString();
      String message = 'Gagal mengunggah bukti: $raw';
      if (raw.contains('Bucket not found')) {
        message = 'Storage "payment-proofs" belum tersedia. Buat bucket tersebut di Supabase Storage dan atur sebagai public.';
      } else if (raw.contains('maksimal 5 MB') ||
          raw.contains('Payload too large')) {
        message = 'Ukuran bukti bayar terlalu besar. Maksimal 5 MB.';
      } else if (raw.contains('row-level security')) {
        message = 'Akses upload ditolak. Periksa policy Storage & tabel bookings di Supabase.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.statusDanger,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final formattedDate = DateFormat(
      'EEEE, dd MMM yyyy',
      'id_ID',
    ).format(booking.bookingDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: Text(
          'Pembayaran',
          style: TextStyle(
            color: AppTheme.titleText(context),
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: AppTheme.cardSurface(context),
        foregroundColor: AppTheme.titleText(context),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(booking, formattedDate),
            const SizedBox(height: 20),
            if (_isCash)
              _buildCashInfo()
            else ...[
              _buildBankInfo(),
              const SizedBox(height: 20),
              _buildUploadSection(booking),
              const SizedBox(height: 28),
              _buildSubmitButton(),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BookingModel booking, String formattedDate) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detail Pesanan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: booking.statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  booking.statusDisplay,
                  style: TextStyle(
                    color: booking.statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: Color(0xFFF1F5F9)),
          _buildSummaryRow(
            'Lapangan',
            booking.field?.name ?? 'Lapangan Olahraga',
          ),
          const SizedBox(height: 8),
          _buildSummaryRow('Tanggal', formattedDate),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Jam Main',
            '${booking.startTime.substring(0, 5)} - ${booking.endTime.substring(0, 5)} WIB',
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Metode',
            _isCash ? 'Bayar Tunai di Kasir' : 'Transfer Bank',
          ),
          const Divider(height: 24, color: Color(0xFFF1F5F9)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Bayar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                _currencyFormat.format(booking.totalPrice),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0D6EFD),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: AppTheme.subtleText(context), fontSize: 13),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppTheme.textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBankInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F2238),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            children: [
              Icon(
                Icons.account_balance_rounded,
                color: Color(0xFF00D2FF),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Transfer Pembayaran',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Bank BCA (UBSI Sport Tegal)',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          SizedBox(height: 2),
          Text(
            '8935 0122 3456 789',
            style: TextStyle(
              color: Color(0xFF00D2FF),
              fontWeight: FontWeight.w900,
              fontSize: 18,
              letterSpacing: 1,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'a.n. Yayasan BSI Tegal Sport Center',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildCashInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: const [
          Icon(
            Icons.point_of_sale_rounded,
            color: AppTheme.primaryBlue,
            size: 42,
          ),
          SizedBox(height: 12),
          Text(
            'Bayar di Kasir Kampus',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Silakan lakukan pembayaran di kasir UBSI Tegal sebelum jadwal main. Tidak perlu mengunggah bukti bayar.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection(BookingModel booking) {
    final hasExistingProof =
        booking.paymentProofUrl != null && booking.paymentProofUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Unggah Bukti Bayar',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _isUploading ? null : _showImageSourceDialog,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.cardSurface(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF00D2FF).withOpacity(0.5),
                width: 1.5,
              ),
            ),
            child: _pickedImage != null
                ? _buildPickedPreview()
                : hasExistingProof
                ? _buildExistingProof(booking.paymentProofUrl!)
                : _buildEmptyDropzone(),
          ),
        ),
      ],
    );
  }

  Widget _buildPickedPreview() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _pickedBytes == null
              ? Container(
                  height: 160,
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: const Color(0xFFEFF6FF),
                  child: const Icon(
                    Icons.image_outlined,
                    size: 40,
                    color: Color(0xFF0D6EFD),
                  ),
                )
              : Image.memory(
                  _pickedBytes!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Klik untuk ganti bukti transfer',
          style: TextStyle(
            color: Color(0xFF0D6EFD),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildExistingProof(String url) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            url,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 160,
              alignment: Alignment.center,
              color: const Color(0xFFEFF6FF),
              child: Text(
                'Bukti bayar sudah diunggah',
                style: TextStyle(
                  color: AppTheme.subtleText(context),
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Klik untuk ganti bukti transfer',
          style: TextStyle(
            color: Color(0xFF0D6EFD),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyDropzone() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: Color(0xFFEFF6FF),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.camera_alt_rounded,
            color: Color(0xFF0D6EFD),
            size: 30,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Pilih Bukti Pembayaran',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0D6EFD),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pilih screenshot / foto struk transfer (maks. 5 MB)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    final canSubmit = _pickedImage != null && !_isUploading;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: canSubmit ? _submitProof : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryBlue,
          disabledBackgroundColor: const Color(0xFFCBD5E1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: _isUploading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Text(
                'Kirim Bukti Pembayaran',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
