import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/field_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/booking_service.dart';
import 'package:ubsi_sport/views/home/main_navigation.dart';
import 'package:ubsi_sport/widgets/field_artwork.dart';

class CheckoutScreen extends StatefulWidget {
  final FieldModel field;
  final ProfileModel profile;
  final DateTime bookingDate;
  final String startTime;
  final String endTime;
  final int totalPrice;

  const CheckoutScreen({
    super.key,
    required this.field,
    required this.profile,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _bookingService = BookingService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  // 'transfer_bank' or 'kasir_tunai'
  String _paymentMethod = 'transfer_bank';
  XFile? _proofImage;
  Uint8List? _proofBytes;
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 85);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      setState(() {
        _proofImage = picked;
        _proofBytes = bytes;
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

  Future<void> _handleConfirmBooking() async {
    if (_paymentMethod == 'transfer_bank' && _proofImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Harap unggah bukti transfer pembayaran atau pilih opsi bayar di kasir',
          ),
          backgroundColor: AppTheme.statusPending,
        ),
      );
      return;
    }

    String? proofUrl;
    setState(() => _isLoading = true);
    try {
      await _bookingService.ensureSlotAvailable(
        fieldId: widget.field.id,
        bookingDate: widget.bookingDate,
        startTime: widget.startTime,
        endTime: widget.endTime,
      );

      if (_paymentMethod == 'transfer_bank' && _proofImage != null) {
        proofUrl = await _bookingService.uploadPaymentProof(_proofImage!);
      }

      await _bookingService.createBooking(
        fieldId: widget.field.id,
        bookingDate: widget.bookingDate,
        startTime: widget.startTime,
        endTime: widget.endTime,
        kategoriPemesan: widget.profile.kategori,
        totalPrice: widget.totalPrice,
        paymentMethod: _paymentMethod,
        paymentProofUrl: proofUrl,
      );

      if (!mounted) return;
      _showSuccessDialog();
    } on BookingConflictException catch (e) {
      if (proofUrl != null) {
        try {
          await _bookingService.deletePaymentProofByUrl(proofUrl);
        } catch (_) {
          // Bukti bayar yang gagal dihapus tidak menghalangi proses booking ulang.
        }
      }
      if (!mounted) return;
      _showConflictDialog(e.message);
    } catch (e) {
      if (!mounted) return;
      final raw = e.toString();
      String message = 'Booking gagal: $raw';
      if (raw.contains('Bucket not found')) {
        message = 'Storage "payment-proofs" belum tersedia. Buat bucket tersebut di Supabase Storage dan atur sebagai public.';
      } else if (raw.contains('Payload too large')) {
        message = 'Ukuran bukti bayar terlalu besar. Maksimal 5 MB.';
      } else if (raw.contains('maksimal 5 MB')) {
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showConflictDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Jadwal Sudah Dipesan',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Pilih Jam Lain'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    final isTransfer = _paymentMethod == 'transfer_bank';
    final formattedDate = DateFormat('dd MMM yyyy').format(widget.bookingDate);
    final start = widget.startTime.length >= 5
        ? widget.startTime.substring(0, 5)
        : widget.startTime;
    final end = widget.endTime.length >= 5
        ? widget.endTime.substring(0, 5)
        : widget.endTime;
    final statusColor = isTransfer
        ? const Color(0xFFF59E0B)
        : const Color(0xFF0D6EFD);

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xFF0A192F).withOpacity(0.55),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
            decoration: BoxDecoration(
              color: AppTheme.cardSurface(context),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0A192F).withOpacity(0.22),
                  blurRadius: 40,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF34D399), Color(0xFF10B981)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.35),
                        blurRadius: 26,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.16),
                      border: Border.all(color: Colors.white.withOpacity(0.35)),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isTransfer
                      ? 'Bukti Pembayaran\nBerhasil Dikirim'
                      : 'Booking Berhasil!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.titleText(context),
                    height: 1.22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isTransfer
                      ? 'Pembayaranmu sedang menunggu verifikasi admin. Cek status pesanan secara berkala, ya.'
                      : 'Pesanan sudah tersimpan. Silakan bayar di kasir kampus sebelum waktu jadwal main.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.subtleText(context),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.25)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isTransfer
                            ? Icons.schedule_rounded
                            : Icons.point_of_sale_rounded,
                        size: 14,
                        color: statusColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isTransfer
                            ? 'Menunggu Verifikasi Admin'
                            : 'Bayar di Kasir Kampus',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardSurfaceAlt(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.border(context)),
                  ),
                  child: Column(
                    children: [
                      _buildDialogRow('Lapangan', widget.field.name),
                      Divider(height: 18, color: AppTheme.border(context)),
                      _buildDialogRow(
                        'Jadwal',
                        '$formattedDate • $start-$end WIB',
                      ),
                      Divider(height: 18, color: AppTheme.border(context)),
                      _buildDialogRow(
                        'Metode',
                        isTransfer ? 'Transfer Bank' : 'Bayar di Kasir',
                      ),
                      Divider(height: 18, color: AppTheme.border(context)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Bayar',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.subtleText(context),
                            ),
                          ),
                          Text(
                            _currencyFormat.format(widget.totalPrice),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.isDark(context)
                                  ? const Color(0xFF8FC2FF)
                                  : const Color(0xFF0D6EFD),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0A192F), Color(0xFF0D6EFD)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0A192F).withOpacity(0.24),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MainNavigation(
                            profile: widget.profile,
                            initialIndex: 1,
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Lihat Pesanan Saya',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MainNavigation(profile: widget.profile),
                      ),
                      (route) => false,
                    );
                  },
                  child: Text(
                    'Kembali ke Beranda',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.subtleText(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDialogRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppTheme.subtleText(context)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.titleText(context),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd MMM yyyy').format(widget.bookingDate);

    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: Text(
          'Checkout & Pembayaran',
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
            // Order Summary Card (Mockup Screen 4: "Ringkasan Pesanan")
            _buildOrderSummaryCard(formattedDate),

            const SizedBox(height: 20),

            // Bank Account Info (if Transfer)
            if (_paymentMethod == 'transfer_bank') _buildBankTransferInfo(),

            const SizedBox(height: 20),

            // Upload Proof Dropzone (Mockup Screen 4)
            _buildUploadDropzone(),

            const SizedBox(height: 16),

            // Alternative Option Button ("Bayar via Kasir di Kampus")
            _buildCashPaymentToggle(),

            const SizedBox(height: 32),

            // Bottom CTA Button ("Konfirmasi & Bayar Sekarang ->")
            _buildSubmitButton(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  Widget _buildOrderSummaryCard(String formattedDate) {
    final durationHours =
        (_timeToMinutes(widget.endTime) - _timeToMinutes(widget.startTime)) ~/
        60;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(AppTheme.isDark(context) ? 0.25 : 0.04),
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
              Text(
                'Ringkasan Pesanan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.titleText(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.isDark(context)
                      ? const Color(0xFF123A67)
                      : const Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.receipt_rounded,
                  color: AppTheme.isDark(context)
                      ? const Color(0xFF8FC2FF)
                      : const Color(0xFF0D6EFD),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Field Thumbnail & Details
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: widget.field.imageUrl != null
                    ? Image.network(
                        widget.field.imageUrl!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildThumbPlaceholder(),
                      )
                    : _buildThumbPlaceholder(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.field.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppTheme.titleText(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFF59E0B),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.field.rating} • ${widget.field.isIndoor ? "Indoor" : "Outdoor"}',
                          style: TextStyle(
                            color: AppTheme.subtleText(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 28, color: AppTheme.border(context)),

          // Key Value Table Rows
          _buildSummaryRow('Tanggal', formattedDate),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Jam Main',
            '${widget.startTime.substring(0, 5)} - ${widget.endTime.substring(0, 5)}',
          ),
          const SizedBox(height: 8),
          _buildSummaryRow('Durasi', '$durationHours jam'),
          const SizedBox(height: 8),
          _buildSummaryRow('Kategori', widget.profile.displayCategory),
          Divider(height: 24, color: AppTheme.border(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Bayar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.titleText(context),
                ),
              ),
              Text(
                _currencyFormat.format(widget.totalPrice),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.isDark(context)
                      ? const Color(0xFF8FC2FF)
                      : const Color(0xFF0D6EFD),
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
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: AppTheme.titleText(context),
          ),
        ),
      ],
    );
  }

  Widget _buildBankTransferInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.isDark(context)
            ? const Color(0xFF0B1B30)
            : const Color(0xFF0F2238),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.isDark(context)
              ? const Color(0xFF27486E)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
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
          const SizedBox(height: 10),
          const Text(
            'Bank BCA (UBSI Sport Tegal)',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 2),
          const Text(
            '8935 0122 3456 789',
            style: TextStyle(
              color: Color(0xFF00D2FF),
              fontWeight: FontWeight.w900,
              fontSize: 18,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'a.n. Yayasan BSI Tegal Sport Center',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadDropzone() {
    if (_paymentMethod != 'transfer_bank') return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Unggah Bukti Bayar',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.titleText(context),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _showImageSourceDialog,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: AppTheme.cardSurface(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF00D2FF).withOpacity(0.5),
                style: BorderStyle.solid,
                width: 1.5,
              ),
            ),
            child: _proofImage != null
                ? Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _proofBytes == null
                            ? Container(
                                height: 120,
                                width: double.infinity,
                                alignment: Alignment.center,
                                color: AppTheme.isDark(context)
                                    ? const Color(0xFF123A67)
                                    : const Color(0xFFEFF6FF),
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 40,
                                  color: AppTheme.isDark(context)
                                      ? const Color(0xFF8FC2FF)
                                      : const Color(0xFF0D6EFD),
                                ),
                              )
                            : Image.memory(
                                _proofBytes!,
                                height: 120,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Klik untuk ganti bukti transfer',
                        style: TextStyle(
                          color: AppTheme.isDark(context)
                              ? const Color(0xFF8FC2FF)
                              : const Color(0xFF0D6EFD),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.isDark(context)
                              ? const Color(0xFF123A67)
                              : const Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: AppTheme.isDark(context)
                              ? const Color(0xFF8FC2FF)
                              : const Color(0xFF0D6EFD),
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Upload dropzone',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.isDark(context)
                              ? const Color(0xFF8FC2FF)
                              : const Color(0xFF0D6EFD),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pilih screenshot / foto struk transfer',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.subtleText(context),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCashPaymentToggle() {
    final isCash = _paymentMethod == 'kasir_tunai';
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _paymentMethod = isCash ? 'transfer_bank' : 'kasir_tunai';
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: isCash
              ? const Color(0xFF0D6EFD)
              : AppTheme.cardSurface(context),
          foregroundColor: isCash
              ? Colors.white
              : AppTheme.titleText(context),
          side: BorderSide(
            color: isCash
                ? const Color(0xFF0D6EFD)
                : AppTheme.mutedBorder(context),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.point_of_sale_rounded,
              size: 18,
              color: isCash ? Colors.white : AppTheme.iconMuted(context),
            ),
            const SizedBox(width: 8),
            Text(
              isCash
                  ? 'Metode: Bayar di Kasir Dipilih'
                  : 'Bayar via Kasir di Kampus',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isCash ? Colors.white : AppTheme.titleText(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0072FF).withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleConfirmBooking,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Konfirmasi & Bayar Sekarang',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildThumbPlaceholder() {
    return FieldArtwork(field: widget.field, width: 60, height: 60);
  }
}
