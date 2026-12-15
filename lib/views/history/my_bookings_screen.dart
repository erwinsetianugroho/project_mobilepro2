import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/booking_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/booking_service.dart';
import 'package:ubsi_sport/views/booking/payment_screen.dart';
import 'package:ubsi_sport/views/history/booking_detail_screen.dart';

enum _BookingHistoryFilter { all, active, completed, cancelled }

extension _BookingHistoryFilterX on _BookingHistoryFilter {
  String get label {
    switch (this) {
      case _BookingHistoryFilter.all:
        return 'Semua';
      case _BookingHistoryFilter.active:
        return 'Aktif';
      case _BookingHistoryFilter.completed:
        return 'Selesai';
      case _BookingHistoryFilter.cancelled:
        return 'Dibatalkan';
    }
  }

  bool matches(BookingModel booking) {
    switch (this) {
      case _BookingHistoryFilter.all:
        return true;
      case _BookingHistoryFilter.active:
        return booking.isActive;
      case _BookingHistoryFilter.completed:
        return booking.isCompleted;
      case _BookingHistoryFilter.cancelled:
        return booking.isCancelled;
    }
  }

  IconData get icon {
    switch (this) {
      case _BookingHistoryFilter.all:
        return Icons.receipt_long_outlined;
      case _BookingHistoryFilter.active:
        return Icons.hourglass_top_rounded;
      case _BookingHistoryFilter.completed:
        return Icons.task_alt_rounded;
      case _BookingHistoryFilter.cancelled:
        return Icons.cancel_outlined;
    }
  }

  String get emptyTitle {
    switch (this) {
      case _BookingHistoryFilter.all:
        return 'Belum Ada Pemesanan';
      case _BookingHistoryFilter.active:
        return 'Tidak Ada Pemesanan Aktif';
      case _BookingHistoryFilter.completed:
        return 'Belum Ada Pemesanan Selesai';
      case _BookingHistoryFilter.cancelled:
        return 'Tidak Ada Pemesanan Dibatalkan';
    }
  }

  String get emptyMessage {
    switch (this) {
      case _BookingHistoryFilter.all:
        return 'Pesan lapangan favoritmu sekarang di Beranda!';
      case _BookingHistoryFilter.active:
        return 'Pemesanan yang menunggu pembayaran atau konfirmasi akan muncul di sini.';
      case _BookingHistoryFilter.completed:
        return 'Pemesanan yang sudah lunas dan diverifikasi akan muncul di sini.';
      case _BookingHistoryFilter.cancelled:
        return 'Pemesanan yang dibatalkan akan muncul di sini.';
    }
  }
}

class MyBookingsScreen extends StatefulWidget {
  final ProfileModel profile;

  const MyBookingsScreen({super.key, required this.profile});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final _bookingService = BookingService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  List<BookingModel> _bookings = [];
  bool _isLoading = true;
  _BookingHistoryFilter _selectedFilter = _BookingHistoryFilter.all;

  List<BookingModel> get _filteredBookings {
    final list = _bookings.where(_selectedFilter.matches).toList();
    if (_selectedFilter == _BookingHistoryFilter.active) {
      list.sort((a, b) {
        final dateCompare = a.bookingDate.compareTo(b.bookingDate);
        if (dateCompare != 0) return dateCompare;
        return a.startTime.compareTo(b.startTime);
      });
    } else {
      list.sort((a, b) {
        final aDate = a.createdAt ?? a.bookingDate;
        final bDate = b.createdAt ?? b.bookingDate;
        return bDate.compareTo(aDate);
      });
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _openPaymentScreen(BookingModel item) async {
    final uploaded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(booking: item)),
    );
    if (uploaded == true) {
      await _loadBookings(showLoading: false);
    }
  }

  Future<void> _openBookingDetail(BookingModel item) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            BookingDetailScreen(booking: item, profile: widget.profile),
      ),
    );
    if (!mounted) return;
    await _loadBookings(showLoading: false);
  }

  Future<void> _loadBookings({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    try {
      final list = await _bookingService.getMyBookings();
      if (mounted) {
        setState(() {
          _bookings = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: Text(
          'Riwayat Pemesanan',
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => _loadBookings(showLoading: false),
              color: AppTheme.primaryBlue,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(child: _buildFilterBar()),
                  if (_filteredBookings.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final item = _filteredBookings[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _buildBookingCard(item),
                          );
                        }, childCount: _filteredBookings.length),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterBar() {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
        itemCount: _BookingHistoryFilter.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _BookingHistoryFilter.values[index];
          final isSelected = filter == _selectedFilter;
          final count = _bookings.where(filter.matches).length;

          return Material(
            color: isSelected
                ? AppTheme.primaryBlue
                : AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => setState(() => _selectedFilter = filter),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryBlue
                        : AppTheme.border(context),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      filter.label,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppTheme.titleText(context),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.20)
                            : AppTheme.primaryBlue.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppTheme.primaryBlue,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 100),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _selectedFilter.icon,
                size: 36,
                color: AppTheme.primaryBlue.withOpacity(0.55),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _selectedFilter.emptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.titleText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _selectedFilter.emptyMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.subtleText(context),
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
            if (_selectedFilter != _BookingHistoryFilter.all &&
                _bookings.isNotEmpty) ...[
              const SizedBox(height: 10),
              TextButton(
                onPressed: () =>
                    setState(() => _selectedFilter = _BookingHistoryFilter.all),
                child: const Text('Tampilkan semua pemesanan'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(BookingModel item) {
    final formattedDate = DateFormat(
      'EEEE, dd MMM yyyy',
      'id_ID',
    ).format(item.bookingDate);
    final statusColor = item.statusColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openBookingDetail(item),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.border(context)),
            boxShadow: [
              BoxShadow(
                color:
                    (Theme.of(context).brightness == Brightness.dark
                            ? Colors.black
                            : const Color(0xFF0F172A))
                        .withOpacity(0.18),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: statusColor.withOpacity(0.10),
                blurRadius: 14,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Sport Badge, Field Name & Status Chip
                      Row(
                        children: [
                          _buildSportBadge(item.field?.type),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.field?.name ?? 'Lapangan Olahraga',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: AppTheme.titleText(context),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.field?.typeDisplayName ?? 'Lapangan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.subtleText(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildStatusChip(item),
                        ],
                      ),
                      Divider(height: 20, color: AppTheme.mutedBorder(context)),

                      // Date & Time Info Panel
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.cardSurfaceAlt(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.mutedBorder(context),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 15,
                                  color: AppTheme.primaryBlue,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  formattedDate,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.titleText(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 15,
                                  color: AppTheme.primaryBlue,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${item.startTime.substring(0, 5)} - ${item.endTime.substring(0, 5)} WIB',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.titleText(context),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Payment method & Total Price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.paymentMethod == 'kasir_tunai'
                                  ? 'Metode: Kasir Kampus'
                                  : 'Metode: Transfer Bank',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.titleText(context),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _currencyFormat.format(item.totalPrice),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0D6EFD),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppTheme.subtleText(context),
                          ),
                        ],
                      ),

                      if (item.canUploadProof) ...[
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton.icon(
                            onPressed: () => _openPaymentScreen(item),
                            icon: const Icon(
                              Icons.upload_file_rounded,
                              size: 18,
                            ),
                            label: Text(
                              item.paymentProofUrl == null
                                  ? 'Unggah Bukti Bayar'
                                  : 'Ganti Bukti Bayar',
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

                      if (item.paymentProofUrl != null &&
                          item.paymentProofUrl!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: AppTheme.statusSuccess,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                item.status == 'menunggu_konfirmasi'
                                    ? 'Bukti bayar terkirim, menunggu verifikasi admin'
                                    : 'Bukti bayar sudah diunggah',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.subtleText(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                // Status accent bar on the left edge
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [statusColor, statusColor.withOpacity(0.45)],
                      ),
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

  Widget _buildSportBadge(String? type) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D6EFD), Color(0xFF00B4DB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D6EFD).withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(_sportIcon(type), color: Colors.white, size: 20),
    );
  }

  Widget _buildStatusChip(BookingModel item) {
    final color = item.statusColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 5),
          Text(
            item.statusDisplay,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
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
