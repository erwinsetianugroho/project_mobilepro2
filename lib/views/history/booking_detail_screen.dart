import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/booking_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/booking_service.dart';
import 'package:ubsi_sport/views/booking/payment_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class BookingDetailScreen extends StatefulWidget {
  final BookingModel booking;
  final ProfileModel profile;

  const BookingDetailScreen({
    super.key,
    required this.booking,
    required this.profile,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  static const _adminWhatsApp = '62895332999851';

  final _bookingService = BookingService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  late BookingModel _booking;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    _loadBooking(showLoading: false);
  }

  Future<void> _loadBooking({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    try {
      final updated = await _bookingService.getBookingById(_booking.id);
      if (!mounted) return;
      if (updated != null) {
        setState(() => _booking = updated);
      }
    } catch (_) {
      // Keep showing the cached booking when the refresh fails.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openPaymentScreen() async {
    final uploaded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(booking: _booking)),
    );
    if (!mounted || uploaded != true) return;
    await _loadBooking();
  }

  Future<void> _contactAdmin() async {
    final message = Uri.encodeComponent(
      'Halo Admin UBSI Sport Tegal, saya ingin bertanya mengenai pemesanan '
      '#${_booking.shortId} (${_booking.field?.name ?? 'Lapangan'}) '
      'pada ${_formattedDate(_booking.bookingDate)} pukul '
      '${_timeRange(_booking)}.',
    );
    final uri = Uri.parse('https://wa.me/$_adminWhatsApp?text=$message');

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) throw Exception('WhatsApp tidak dapat dibuka');
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Tidak dapat membuka WhatsApp. Silakan hubungi admin secara manual.',
        isError: true,
      );
    }
  }

  Future<void> _shareBooking() async {
    final buffer = StringBuffer()
      ..writeln('RINCIAN PEMESANAN UBSI SPORT')
      ..writeln('================================')
      ..writeln('Kode Booking : #${_booking.shortId}')
      ..writeln('Lapangan     : ${_booking.field?.name ?? 'Lapangan Olahraga'}')
      ..writeln('Jenis        : ${_booking.field?.typeDisplayName ?? '-'}')
      ..writeln('Tanggal      : ${_formattedDate(_booking.bookingDate)}')
      ..writeln('Jam          : ${_timeRange(_booking)} WIB')
      ..writeln('Durasi       : ${_booking.durationLabel}')
      ..writeln('Metode       : ${_booking.paymentMethodDisplay}')
      ..writeln('Status       : ${_booking.statusDisplay}')
      ..writeln(
        'Total        : ${_currencyFormat.format(_booking.totalPrice)}',
      );

    final notes = _booking.notes?.trim() ?? '';
    if (notes.isNotEmpty) {
      buffer.writeln('Catatan      : $notes');
    }

    buffer
      ..writeln('================================')
      ..writeln('UBSI Sport Tegal');

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: buffer.toString(),
          subject: 'Rincian Booking UBSI Sport #${_booking.shortId}',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _showSnackBar(
        'Gagal membuka menu berbagi. Silakan coba lagi.',
        isError: true,
      );
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? AppTheme.statusDanger
              : AppTheme.statusSuccess,
        ),
      );
  }

  void _showProofPreview(String url) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        final topPadding = MediaQuery.of(dialogContext).padding.top;
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: Center(
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.cyanAccent,
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text(
                          'Gagal memuat bukti pembayaran',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: topPadding + 8,
                right: 12,
                child: Material(
                  color: Colors.white.withOpacity(0.16),
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    tooltip: 'Tutup',
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: MediaQuery.of(dialogContext).padding.bottom + 20,
                child: const Text(
                  'Cubit atau scroll pada gambar untuk memperbesar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: Text(
          'Detail Pemesanan',
          style: TextStyle(
            color: AppTheme.titleText(context),
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: AppTheme.cardSurface(context),
        foregroundColor: AppTheme.titleText(context),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _shareBooking,
            icon: const Icon(Icons.ios_share_rounded),
            tooltip: 'Bagikan rincian',
          ),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () => _loadBooking(showLoading: false),
            color: AppTheme.primaryBlue,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroCard(),
                  const SizedBox(height: 22),
                  _buildSectionTitle(
                    Icons.calendar_month_rounded,
                    'Jadwal Bermain',
                  ),
                  const SizedBox(height: 10),
                  _buildScheduleCard(),
                  const SizedBox(height: 22),
                  _buildSectionTitle(
                    Icons.account_balance_wallet_rounded,
                    'Pembayaran',
                  ),
                  const SizedBox(height: 10),
                  _buildPaymentCard(),
                  const SizedBox(height: 22),
                  _buildSectionTitle(
                    Icons.person_outline_rounded,
                    'Informasi Pemesan',
                  ),
                  const SizedBox(height: 10),
                  _buildCustomerCard(),
                  if ((_booking.notes?.trim() ?? '').isNotEmpty) ...[
                    const SizedBox(height: 22),
                    _buildSectionTitle(Icons.sticky_note_2_outlined, 'Catatan'),
                    const SizedBox(height: 10),
                    _buildNotesCard(),
                  ],
                  const SizedBox(height: 22),
                  _buildSectionTitle(
                    Icons.receipt_long_rounded,
                    'Informasi Pesanan',
                  ),
                  const SizedBox(height: 10),
                  _buildOrderCard(),
                  const SizedBox(height: 24),
                  _buildActions(),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                minHeight: 2,
                color: AppTheme.primaryBlue,
                backgroundColor: Colors.transparent,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    final field = _booking.field;
    final location = field?.location ?? 'UBSI Tegal';
    final type = field?.typeDisplayName ?? 'Lapangan Olahraga';
    final environment = field == null
        ? 'Fasilitas Olahraga'
        : field.isIndoor
        ? 'Indoor'
        : 'Outdoor';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A2F63), AppTheme.primaryBlue, Color(0xFF00A7D8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.24),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(top: -55, right: -35, child: _buildDecorCircle(160)),
            Positioned(bottom: -75, left: -45, child: _buildDecorCircle(180)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.20),
                          ),
                        ),
                        child: Icon(
                          _sportIcon(field?.type),
                          color: Colors.white,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              field?.name ?? 'Lapangan Olahraga',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$type • $environment',
                              style: const TextStyle(
                                color: Color(0xFFD6E4FF),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildHeroStatusChip(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.20),
                          ),
                        ),
                        child: Text(
                          '#${_booking.shortId}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecorCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.07),
      ),
    );
  }

  Widget _buildHeroStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _booking.statusColor,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            _booking.statusDisplay,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
    return _buildCard(
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.calendar_today_rounded,
            color: AppTheme.primaryBlue,
            label: 'Tanggal Bermain',
            value: _formattedDate(_booking.bookingDate),
          ),
          Divider(height: 22, color: AppTheme.mutedBorder(context)),
          _buildInfoRow(
            icon: Icons.schedule_rounded,
            color: const Color(0xFF0891B2),
            label: 'Jam Bermain',
            value: '${_timeRange(_booking)} WIB',
          ),
          Divider(height: 22, color: AppTheme.mutedBorder(context)),
          _buildInfoRow(
            icon: Icons.hourglass_bottom_rounded,
            color: const Color(0xFFF59E0B),
            label: 'Durasi',
            value: _booking.durationLabel,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    final proofUrl = _booking.paymentProofUrl?.trim() ?? '';
    final hasProof = proofUrl.isNotEmpty;

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildIconBox(Icons.payments_rounded, AppTheme.statusSuccess),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Pembayaran',
                      style: TextStyle(
                        color: AppTheme.subtleText(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _currencyFormat.format(_booking.totalPrice),
                      style: const TextStyle(
                        color: Color(0xFF0D6EFD),
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: AppTheme.cardSurfaceAlt(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.mutedBorder(context)),
            ),
            child: Row(
              children: [
                Icon(
                  _booking.isCash
                      ? Icons.point_of_sale_rounded
                      : Icons.account_balance_rounded,
                  size: 17,
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _booking.paymentMethodDisplay,
                    style: TextStyle(
                      color: AppTheme.titleText(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  _booking.statusDisplay,
                  style: TextStyle(
                    color: _booking.statusColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (hasProof) ...[
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => _showProofPreview(proofUrl),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 190,
                  width: double.infinity,
                  color: const Color(0xFF0A192F),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        proofUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.cyanAccent,
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => const Center(
                          child: Text(
                            'Gagal memuat bukti pembayaran',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A192F).withOpacity(0.72),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.open_in_full_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Perbesar',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildProofInfo(hasProof: true),
          ] else if (_booking.isCash) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF3A2F12)
                    : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF6B5316)
                      : const Color(0xFFFDE68A),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pembayaran dilakukan langsung di kasir kampus. '
                      'Tidak perlu mengunggah bukti transfer.',
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFF92400E),
                        fontSize: 11.5,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
              decoration: BoxDecoration(
                color: AppTheme.cardSurfaceAlt(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border(context)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 30,
                    color: AppTheme.primaryBlue,
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Belum ada bukti transfer',
                    style: TextStyle(
                      color: AppTheme.titleText(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Unggah bukti pembayaran agar dapat diverifikasi admin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.subtleText(context),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            _buildProofInfo(hasProof: false),
          ],
          if (_booking.canUploadProof) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _openPaymentScreen,
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: Text(
                  hasProof ? 'Ganti Bukti Bayar' : 'Unggah Bukti Bayar',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProofInfo({required bool hasProof}) {
    if (!hasProof) return const SizedBox.shrink();

    if (_booking.isCompleted) {
      return Row(
        children: [
          Icon(Icons.verified_rounded, size: 15, color: AppTheme.statusSuccess),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              'Pembayaran telah diverifikasi admin.',
              style: TextStyle(
                color: AppTheme.subtleText(context),
                fontSize: 11,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 15,
          color: AppTheme.statusSuccess,
        ),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            'Bukti pembayaran sudah dikirim dan menunggu verifikasi admin.',
            style: TextStyle(color: AppTheme.subtleText(context), fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerCard() {
    final profile = widget.profile;
    final phone = profile.phone?.trim() ?? '';
    final nim = profile.nim?.trim() ?? '';
    final initial = profile.fullName.trim().isEmpty
        ? '?'
        : profile.fullName.trim().substring(0, 1).toUpperCase();

    return _buildCard(
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: AppTheme.primaryBlue.withOpacity(0.12),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.titleText(context),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.displayCategory,
                      style: TextStyle(
                        color: AppTheme.subtleText(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? const Color(0xFF1A3558)
                      : const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _bookingCategoryDisplay,
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 24, color: AppTheme.mutedBorder(context)),
          _buildDetailRow('NIM', nim.isEmpty ? '-' : nim),
          _buildDetailRow('No. WhatsApp', phone.isEmpty ? '-' : phone),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF3A2F12)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF6B5316)
              : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.edit_note_rounded,
            size: 20,
            color: Color(0xFFD97706),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _booking.notes!.trim(),
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFF92400E),
                fontSize: 12,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard() {
    final createdAt = _booking.createdAt;

    return _buildCard(
      child: Column(
        children: [
          _buildDetailRow('Kode Booking', '#${_booking.shortId}'),
          _buildDetailRow(
            'Dibuat Pada',
            createdAt == null
                ? '-'
                : DateFormat(
                    'dd MMM yyyy, HH:mm',
                    'id_ID',
                  ).format(createdAt.toLocal()),
          ),
          _buildDetailRow('Kategori Pemesan', _bookingCategoryDisplay),
          _buildDetailRow('Metode Bayar', _booking.paymentMethodDisplay),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        if (_booking.canUploadProof) ...[
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _openPaymentScreen,
              icon: const Icon(Icons.upload_file_rounded, size: 19),
              label: Text(
                (_booking.paymentProofUrl?.trim() ?? '').isNotEmpty
                    ? 'Ganti Bukti Bayar'
                    : 'Unggah Bukti Bayar',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _contactAdmin,
                icon: const Icon(Icons.chat_rounded, size: 18),
                label: const Text('Hubungi Admin'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF128C7E),
                  backgroundColor: AppTheme.cardSurface(context),
                  side: BorderSide(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF1F6B5A)
                        : const Color(0xFFB7E4D8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _shareBooking,
                icon: const Icon(Icons.share_rounded, size: 18),
                label: const Text('Bagikan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A2F63),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 16, color: AppTheme.primaryBlue),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            color: AppTheme.titleText(context),
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF0F172A))
                .withOpacity(isDark ? 0.22 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        _buildIconBox(icon, color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppTheme.subtleText(context),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: AppTheme.titleText(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIconBox(IconData icon, Color color) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withOpacity(0.11),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 19, color: color),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.subtleText(context),
                fontSize: 11.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppTheme.titleText(context),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _bookingCategoryDisplay {
    switch (_booking.kategoriPemesan) {
      case 'mahasiswa_ubsi':
        return 'Mahasiswa UBSI';
      case 'umum':
        return 'Umum';
      default:
        return _booking.kategoriPemesan;
    }
  }

  String _formattedDate(DateTime date) {
    return DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(date);
  }

  String _timeRange(BookingModel booking) {
    final start = booking.startTime.length >= 5
        ? booking.startTime.substring(0, 5)
        : booking.startTime;
    final end = booking.endTime.length >= 5
        ? booking.endTime.substring(0, 5)
        : booking.endTime;
    return '$start - $end';
  }

  IconData _sportIcon(String? type) {
    switch (type) {
      case 'futsal':
        return Icons.sports_soccer_rounded;
      case 'badminton':
        return Icons.sports_tennis_rounded;
      case 'basket':
        return Icons.sports_basketball_rounded;
      case 'voli':
        return Icons.sports_volleyball_rounded;
      case 'padel':
        return Icons.sports_tennis_rounded;
      default:
        return Icons.sports_rounded;
    }
  }
}
