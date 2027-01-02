import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/core/theme/theme_controller.dart';
import 'package:ubsi_sport/models/booking_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/auth_service.dart';
import 'package:ubsi_sport/services/booking_service.dart';
import 'package:ubsi_sport/views/auth/auth_wrapper.dart';

Future<bool?> _showStatusConfirmSheet(
  BuildContext context, {
  required bool isReject,
  required String customerName,
}) {
  final color = isReject ? AppTheme.statusDanger : AppTheme.statusSuccess;
  final icon = isReject ? Icons.close_rounded : Icons.check_rounded;

  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.45),
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: AppTheme.cardSurface(context),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.mutedBorder(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 14),
            Text(
              isReject ? 'Tolak pesanan?' : 'Setujui pembayaran?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.titleText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isReject
                  ? 'Pesanan atas nama $customerName akan dibatalkan. Tindakan ini bisa diurungkan lewat tombol Undo.'
                  : 'Pesanan atas nama $customerName akan ditandai lunas.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.subtleText(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.titleText(context),
                        side: BorderSide(color: AppTheme.mutedBorder(context)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        isReject ? 'Ya, Tolak' : 'Ya, Setujui',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool?> _showLogoutConfirmSheet(BuildContext context) {
  final isDark = AppTheme.isDark(context);
  final cancelGreen = isDark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF15803D);
  final cancelFill = isDark ? const Color(0xFF123527) : const Color(0xFFDCFCE7);
  final cancelBorder = isDark
      ? const Color(0xFF1E6B4B)
      : const Color(0xFF86EFAC);

  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.55),
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Container(
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [Color(0xFF162B45), Color(0xFF11243B)]
                : const [Color(0xFFFFFFFF), Color(0xFFF4F8FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isDark ? const Color(0xFF27486E) : const Color(0xFFE2EAF4),
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : const Color(0xFF0A192F))
                  .withOpacity(isDark ? 0.35 : 0.18),
              blurRadius: 36,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.mutedBorder(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.statusDanger.withOpacity(
                      isDark ? 0.12 : 0.07,
                    ),
                  ),
                ),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF7A7A), Color(0xFFD32F2F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.statusDanger.withOpacity(0.38),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Keluar dari akun?',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: AppTheme.titleText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Kamu akan kembali ke halaman login untuk masuk kembali.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.subtleText(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1A3558)
                    : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF2D4F75)
                      : const Color(0xFFD6E8FF),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: isDark
                        ? const Color(0xFF8FC2FF)
                        : AppTheme.primaryBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Sesi admin akan berakhir',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.bodyText(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(ctx, false),
                      icon: const Icon(Icons.close_rounded, size: 17),
                      label: const Text(
                        'Batal',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: cancelFill,
                        foregroundColor: cancelGreen,
                        side: BorderSide(color: cancelBorder, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(ctx, true),
                      icon: const Icon(Icons.logout_rounded, size: 17),
                      label: const Text(
                        'Ya, Keluar',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.statusDanger,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class AdminDashboardScreen extends StatefulWidget {
  final ProfileModel profile;

  const AdminDashboardScreen({super.key, required this.profile});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _bookingService = BookingService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );
  final _searchController = TextEditingController();

  List<BookingModel> _allBookings = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';
  String _selectedDateFilter = 'all';
  final Set<String> _processingIds = {};

  static const _statusFilters = <String, String>{
    'all': 'Semua',
    'menunggu_konfirmasi': 'Menunggu Konfirmasi',
    'menunggu_pembayaran': 'Menunggu Bayar',
    'lunas': 'Lunas',
    'dibatalkan': 'Dibatalkan',
  };

  static const _dateFilters = <String, String>{
    'all': 'Semua Tanggal',
    'today': 'Hari Ini',
    'week': 'Minggu Ini',
    'month': 'Bulan Ini',
  };

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadAllBookings();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadAllBookings({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    try {
      final list = await _bookingService.getAllBookingsForAdmin();
      if (!mounted) return;
      setState(() {
        _allBookings = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: ${e.toString()}'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  List<BookingModel> get _filteredBookings {
    var list = _allBookings;

    if (_selectedFilter != 'all') {
      list = list.where((b) => b.status == _selectedFilter).toList();
    }

    if (_selectedDateFilter != 'all') {
      final now = DateTime.now();
      list = list.where((b) {
        final date = DateTime(
          b.bookingDate.year,
          b.bookingDate.month,
          b.bookingDate.day,
        );
        switch (_selectedDateFilter) {
          case 'today':
            return date == DateTime(now.year, now.month, now.day);
          case 'week':
            final today = DateTime(now.year, now.month, now.day);
            final start = today.subtract(Duration(days: today.weekday - 1));
            final end = start.add(const Duration(days: 7));
            return !date.isBefore(start) && date.isBefore(end);
          case 'month':
            return date.year == now.year && date.month == now.month;
          default:
            return true;
        }
      }).toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((b) {
        final name = b.profile?.fullName.toLowerCase() ?? '';
        final nim = b.profile?.nim?.toLowerCase() ?? '';
        final phone = b.profile?.phone?.toLowerCase() ?? '';
        final field = b.field?.name.toLowerCase() ?? '';
        final date = DateFormat('dd MMM yyyy')
            .format(b.bookingDate)
            .toLowerCase();
        return name.contains(query) ||
            nim.contains(query) ||
            phone.contains(query) ||
            field.contains(query) ||
            date.contains(query);
      }).toList();
    }

    return list;
  }

  bool get _hasActiveFilters =>
      _selectedFilter != 'all' ||
      _selectedDateFilter != 'all' ||
      _searchController.text.trim().isNotEmpty;

  int get _todayCount {
    final now = DateTime.now();
    return _allBookings.where((b) {
      return b.bookingDate.year == now.year &&
          b.bookingDate.month == now.month &&
          b.bookingDate.day == now.day;
    }).length;
  }

  int get _pendingCount =>
      _allBookings.where((b) => b.status == 'menunggu_konfirmasi').length;

  int get _paidCount => _allBookings.where((b) => b.status == 'lunas').length;

  int get _monthRevenue {
    final now = DateTime.now();
    return _allBookings
        .where(
          (b) =>
              b.status == 'lunas' &&
              b.bookingDate.year == now.year &&
              b.bookingDate.month == now.month,
        )
        .fold(0, (sum, b) => sum + b.totalPrice);
  }

  int _countForStatus(String key) {
    if (key == 'all') return _allBookings.length;
    return _allBookings.where((b) => b.status == key).length;
  }

  void _resetFilters() {
    setState(() {
      _selectedFilter = 'all';
      _selectedDateFilter = 'all';
      _searchController.clear();
    });
  }

  Future<void> _confirmReject(BookingModel item) async {
    final confirmed = await _showStatusConfirmSheet(
      context,
      isReject: true,
      customerName: item.profile?.fullName ?? 'penyewa',
    );

    if (confirmed == true) {
      await _updateStatus(item.id, 'dibatalkan', previousStatus: item.status);
    }
  }

  void _showStatusToast({
    required String message,
    required Color color,
    required IconData icon,
    VoidCallback? onUndo,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: const Color(0xFF0F2238),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onUndo != null)
                TextButton(
                  onPressed: onUndo,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF00D2FF),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Undo',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateStatus(
    String bookingId,
    String newStatus, {
    String? previousStatus,
  }) async {
    if (_processingIds.contains(bookingId)) return;
    setState(() => _processingIds.add(bookingId));

    try {
      await _bookingService.updateBookingStatus(bookingId, newStatus);
      if (!mounted) return;

      final color = newStatus == 'lunas'
          ? AppTheme.statusSuccess
          : newStatus == 'dibatalkan'
          ? AppTheme.statusDanger
          : AppTheme.primaryBlue;
      final icon = newStatus == 'lunas'
          ? Icons.check_rounded
          : newStatus == 'dibatalkan'
          ? Icons.close_rounded
          : Icons.info_outline_rounded;

      _showStatusToast(
        message: 'Status diubah menjadi ${_statusLabel(newStatus)}',
        color: color,
        icon: icon,
        onUndo: previousStatus == null
            ? null
            : () => _updateStatus(bookingId, previousStatus),
      );

      await _loadAllBookings(showLoading: false);
    } catch (e) {
      if (!mounted) return;
      _showStatusToast(
        message: 'Gagal mengubah status: ${e.toString()}',
        color: AppTheme.statusDanger,
        icon: Icons.error_outline_rounded,
      );
    } finally {
      if (mounted) setState(() => _processingIds.remove(bookingId));
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'menunggu_pembayaran':
        return 'Menunggu Pembayaran';
      case 'menunggu_konfirmasi':
        return 'Menunggu Konfirmasi';
      case 'lunas':
        return 'Lunas';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }

  Future<void> _handleLogout() async {
    final confirmed = await _showLogoutConfirmSheet(context);
    if (confirmed != true || !mounted) return;

    await AuthService().signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
      (route) => false,
    );
  }

  Widget _buildAppBarAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Color color = Colors.white,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          splashColor: Colors.white.withOpacity(0.1),
          highlightColor: Colors.white.withOpacity(0.06),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 19, color: color),
          ),
        ),
      ),
    );
  }

  void _openBookingDetail(BookingModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _BookingDetailPage(
          booking: item,
          currencyFormat: _currencyFormat,
          onUpdateStatus: (status) =>
              _updateStatus(item.id, status, previousStatus: item.status),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF000000)
          : const Color(0xFFEEF3FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 74,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF00D2FF), Color(0xFF0D6EFD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D2FF).withOpacity(0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 19,
                backgroundColor: const Color(0xFF0F2238),
                child: Text(
                  _initials(widget.profile.fullName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'ADMIN PANEL',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: Color(0xFF00D2FF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.profile.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildAppBarAction(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Muat ulang',
                  onPressed: () => _loadAllBookings(),
                ),
                Container(
                  width: 1,
                  height: 22,
                  color: Colors.white.withOpacity(0.12),
                ),
                AnimatedBuilder(
                  animation: ThemeController.instance,
                  builder: (context, _) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    return _buildAppBarAction(
                      icon: isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      tooltip: isDark ? 'Mode terang' : 'Mode gelap',
                      color: const Color(0xFF7DD3FC),
                      onPressed: () =>
                          ThemeController.instance.toggleDark(!isDark),
                    );
                  },
                ),
                Container(
                  width: 1,
                  height: 22,
                  color: Colors.white.withOpacity(0.12),
                ),
                _buildAppBarAction(
                  icon: Icons.logout_rounded,
                  tooltip: 'Keluar',
                  color: const Color(0xFFFF8A80),
                  onPressed: _handleLogout,
                ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllBookings,
        color: AppTheme.primaryBlue,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            if (_isLoading)
              _buildSkeletonGrid()
            else if (_filteredBookings.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              _buildBookingGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A192F), Color(0xFF12294A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryPanel(),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari nama, NIM, lapangan, tanggal...',
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF00D2FF),
                size: 20,
              ),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white54,
                        size: 18,
                      ),
                      onPressed: () => setState(_searchController.clear),
                    ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.08),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.12)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFF00D2FF),
                  width: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _dateFilters.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildFilterChip(
                    label: entry.value,
                    isSelected: _selectedDateFilter == entry.key,
                    onTap: () =>
                        setState(() => _selectedDateFilter = entry.key),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusFilters.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildStatusChip(entry.key, entry.value),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryPanel() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF162B45), Color(0xFF11243B)]
              : const [Color(0xFFFFFFFF), Color(0xFFF3F8FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? const Color(0xFF27486E)
              : Colors.white.withOpacity(0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : const Color(0xFF020617))
                .withOpacity(isDark ? 0.24 : 0.16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1A3558)
                      : const Color(0xFFE8F1FF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.insights_rounded,
                  size: 19,
                  color: isDark
                      ? const Color(0xFF8FC2FF)
                      : const Color(0xFF0D6EFD),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat(
                        'EEEE, dd MMM yyyy',
                        'id_ID',
                      ).format(DateTime.now()),
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurface
                            .withOpacity(0.68),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF123527)
                      : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF1E6B4B)
                        : const Color(0xFFBBF7D0),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 6,
                      height: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Hari Ini',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildStatCards(),
        ],
      ),
    );
  }

  Widget _buildStatCards() {
    final cards = [
      _StatData(
        label: 'Booking Hari Ini',
        value: '$_todayCount',
        icon: Icons.event_available_rounded,
        color: const Color(0xFF00D2FF),
      ),
      _StatData(
        label: 'Menunggu Konfirmasi',
        value: '$_pendingCount',
        icon: Icons.pending_actions_rounded,
        color: const Color(0xFFF59E0B),
      ),
      _StatData(
        label: 'Lunas',
        value: '$_paidCount',
        icon: Icons.verified_rounded,
        color: const Color(0xFF10B981),
      ),
      _StatData(
        label: 'Pendapatan Bulan Ini',
        value: _currencyFormat.format(_monthRevenue),
        icon: Icons.payments_rounded,
        color: const Color(0xFF8B5CF6),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final columns = isWide ? 4 : 2;
        const spacing = 10.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((stat) {
            return SizedBox(
              width: cardWidth,
              child: Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    stat.color.withOpacity(
                      AppTheme.isDark(context) ? 0.12 : 0.06,
                    ),
                    AppTheme.cardSurface(context),
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: stat.color.withOpacity(0.14)),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (AppTheme.isDark(context)
                                  ? Colors.black
                                  : const Color(0xFF0A192F))
                              .withOpacity(
                                AppTheme.isDark(context) ? 0.12 : 0.04,
                              ),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: stat.color.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(stat.icon, color: stat.color, size: 16),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            stat.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppTheme.subtleText(context),
                              fontSize: 10,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        stat.value,
                        style: TextStyle(
                          color: AppTheme.titleText(context),
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00D2FF) : const Color(0xFF1B3554),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00D2FF)
                : const Color(0xFF2C4C73),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF0A192F) : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String key, String label) {
    final isSelected = _selectedFilter == key;
    final count = _countForStatus(key);

    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00D2FF) : const Color(0xFF1B3554),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00D2FF)
                : const Color(0xFF2C4C73),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF0A192F) : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF0A192F).withOpacity(0.15)
                    : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? const Color(0xFF0A192F) : Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonGrid() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 620,
          mainAxisExtent: 244,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, __) => const _SkeletonCard(),
          childCount: 4,
        ),
      ),
    );
  }

  Widget _buildBookingGrid() {
    final bookings = _filteredBookings;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 620,
          mainAxisExtent: 244,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildAdminCard(bookings[index]),
          childCount: bookings.length,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.isDark(context)
                  ? const Color(0xFF142C4A)
                  : const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_rounded,
              size: 46,
              color: AppTheme.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _hasActiveFilters
                ? 'Tidak ada pesanan yang cocok'
                : 'Belum ada pesanan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.titleText(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _hasActiveFilters
                ? 'Coba ubah kata kunci atau filter tanggal/status.'
                : 'Pesanan dari pengguna akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.subtleText(context), fontSize: 12),
          ),
          if (_hasActiveFilters) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _resetFilters,
              icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
              label: const Text('Reset Filter'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                side: const BorderSide(color: AppTheme.primaryBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdminCard(BookingModel item) {
    final name = item.profile?.fullName ?? 'Penyewa';
    final subtitleParts = [
      if (item.profile?.nim != null && item.profile!.nim!.isNotEmpty)
        item.profile!.nim!,
      if (item.profile?.displayCategory != null) item.profile!.displayCategory,
    ];
    final isPending =
        item.status == 'menunggu_konfirmasi' ||
        item.status == 'menunggu_pembayaran';

    return GestureDetector(
      onTap: () => _openBookingDetail(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardSurface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.border(context), width: 1),
          boxShadow: [
            BoxShadow(
              color:
                  (AppTheme.isDark(context)
                          ? Colors.black
                          : const Color(0xFF0A192F))
                      .withOpacity(AppTheme.isDark(context) ? 0.25 : 0.09),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color:
                  (AppTheme.isDark(context)
                          ? Colors.black
                          : const Color(0xFF0A192F))
                      .withOpacity(AppTheme.isDark(context) ? 0.12 : 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: item.statusColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 19,
                          backgroundColor: item.statusColor.withOpacity(0.14),
                          child: Text(
                            _initials(name),
                            style: TextStyle(
                              color: item.statusColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              if (subtitleParts.isNotEmpty)
                                Text(
                                  subtitleParts.join(' • '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppTheme.subtleText(context),
                                    fontSize: 10,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: item.statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.statusDisplay,
                            style: TextStyle(
                              color: item.statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildInfoChip(
                          Icons.sports_soccer_rounded,
                          item.field?.name ?? 'Lapangan',
                        ),
                        _buildInfoChip(
                          Icons.calendar_today_rounded,
                          DateFormat('dd MMM yyyy').format(item.bookingDate),
                        ),
                        _buildInfoChip(
                          Icons.access_time_rounded,
                          '${item.startTime.substring(0, 5)}-${item.endTime.substring(0, 5)}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _currencyFormat.format(item.totalPrice),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0D6EFD),
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (item.paymentProofUrl != null &&
                            item.paymentProofUrl!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.isDark(context)
                                  ? const Color(0xFF142C4A)
                                  : const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.attachment_rounded,
                                  size: 12,
                                  color: AppTheme.primaryBlue,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'Bukti',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: AppTheme.primaryBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Spacer(),
                        Text(
                          '#${item.id.length >= 8 ? item.id.substring(0, 8).toUpperCase() : item.id.toUpperCase()}',
                          style: TextStyle(
                            color: AppTheme.subtleText(context),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Divider(height: 16, color: AppTheme.mutedBorder(context)),
                    if (isPending)
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 34,
                              child: OutlinedButton(
                                onPressed: _processingIds.contains(item.id)
                                    ? null
                                    : () => _confirmReject(item),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.statusDanger,
                                  side: const BorderSide(
                                    color: AppTheme.statusDanger,
                                  ),
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Tolak',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 34,
                              child: ElevatedButton(
                                onPressed: _processingIds.contains(item.id)
                                    ? null
                                    : () => _updateStatus(
                                        item.id,
                                        'lunas',
                                        previousStatus: item.status,
                                      ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.statusSuccess,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: _processingIds.contains(item.id)
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Setujui',
                                        style: TextStyle(fontSize: 11),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: TextButton.icon(
                          onPressed: () => _openBookingDetail(item),
                          icon: const Icon(Icons.visibility_rounded, size: 16),
                          label: const Text(
                            'Lihat Detail',
                            style: TextStyle(fontSize: 11),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.primaryBlue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardSurfaceAlt(context),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppTheme.iconMuted(context)),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.titleText(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final grey = AppTheme.isDark(context)
        ? const Color(0xFF24405F)
        : Colors.grey.shade200;

    Widget line(double width, double height) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: grey,
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context), width: 1),
        boxShadow: [
          BoxShadow(
            color:
                (AppTheme.isDark(context)
                        ? Colors.black
                        : const Color(0xFF0A192F))
                    .withOpacity(AppTheme.isDark(context) ? 0.25 : 0.09),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color:
                (AppTheme.isDark(context)
                        ? Colors.black
                        : const Color(0xFF0A192F))
                    .withOpacity(AppTheme.isDark(context) ? 0.12 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: grey, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  line(120, 12),
                  const SizedBox(height: 6),
                  line(80, 9),
                ],
              ),
              const Spacer(),
              line(70, 18),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [line(90, 20), line(80, 20), line(70, 20)],
          ),
          const SizedBox(height: 14),
          line(100, 14),
          const Spacer(),
          line(double.infinity, 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: line(double.infinity, 30)),
              const SizedBox(width: 8),
              Expanded(child: line(double.infinity, 30)),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingDetailPage extends StatelessWidget {
  final BookingModel booking;
  final NumberFormat currencyFormat;
  final Future<void> Function(String status) onUpdateStatus;

  const _BookingDetailPage({
    required this.booking,
    required this.currencyFormat,
    required this.onUpdateStatus,
  });

  String get _initials {
    final parts = (booking.profile?.fullName ?? 'Penyewa')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }

  bool get _isPending =>
      booking.status == 'menunggu_konfirmasi' ||
      booking.status == 'menunggu_pembayaran';

  Future<void> _approve(BuildContext context) async {
    Navigator.pop(context);
    await onUpdateStatus('lunas');
  }

  Future<void> _reject(BuildContext context) async {
    final confirmed = await _showStatusConfirmSheet(
      context,
      isReject: true,
      customerName: booking.profile?.fullName ?? 'penyewa',
    );

    if (confirmed != true || !context.mounted) return;
    Navigator.pop(context);
    await onUpdateStatus('dibatalkan');
  }

  Future<void> _copyPhone(BuildContext context) async {
    final phone = booking.profile?.phone;
    if (phone == null || phone.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Nomor HP disalin. Buka WhatsApp untuk menghubungi penyewa.',
        ),
        backgroundColor: AppTheme.statusSuccess,
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String label,
    String value, {
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.subtleText(context),
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: AppTheme.titleText(context),
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat(
      'EEEE, dd MMM yyyy',
      'id_ID',
    ).format(booking.bookingDate);
    final phone = booking.profile?.phone;

    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        title: const Text('Detail Booking'),
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardSurface(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border(context), width: 1),
                boxShadow: [
                  BoxShadow(
                    color:
                        (AppTheme.isDark(context)
                                ? Colors.black
                                : const Color(0xFF0A192F))
                            .withOpacity(
                              AppTheme.isDark(context) ? 0.25 : 0.09,
                            ),
                    blurRadius: 26,
                    offset: const Offset(0, 12),
                  ),
                  BoxShadow(
                    color:
                        (AppTheme.isDark(context)
                                ? Colors.black
                                : const Color(0xFF0A192F))
                            .withOpacity(
                              AppTheme.isDark(context) ? 0.12 : 0.04,
                            ),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: booking.statusColor.withOpacity(0.14),
                        child: Text(
                          _initials,
                          style: TextStyle(
                            color: booking.statusColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.profile?.fullName ?? 'Penyewa',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              booking.profile?.displayCategory ?? '-',
                              style: TextStyle(
                                color: AppTheme.subtleText(context),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: booking.statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          booking.statusDisplay,
                          style: TextStyle(
                            color: booking.statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 28, color: AppTheme.mutedBorder(context)),
                  _detailRow(context, 'NIM', booking.profile?.nim ?? '-'),
                  _detailRow(
                    context,
                    'Kategori',
                    booking.profile?.displayCategory ?? '-',
                  ),
                  _detailRow(
                    context,
                    'No. HP / WA',
                    phone == null || phone.isEmpty ? '-' : phone,
                    trailing: (phone == null || phone.isEmpty)
                        ? null
                        : IconButton(
                            onPressed: () => _copyPhone(context),
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            color: AppTheme.primaryBlue,
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Salin nomor HP',
                          ),
                  ),
                  _detailRow(context, 'Lapangan', booking.field?.name ?? '-'),
                  _detailRow(context, 'Tanggal', formattedDate),
                  _detailRow(
                    context,
                    'Jam Main',
                    '${booking.startTime.substring(0, 5)} - ${booking.endTime.substring(0, 5)} WIB',
                  ),
                  _detailRow(
                    context,
                    'Metode',
                    booking.paymentMethod == 'kasir_tunai'
                        ? 'Bayar Tunai di Kasir'
                        : 'Transfer Bank',
                  ),
                  _detailRow(
                    context,
                    'Total Tagihan',
                    currencyFormat.format(booking.totalPrice),
                  ),
                  _detailRow(
                    context,
                    'Kode Booking',
                    '#${booking.id.length >= 8 ? booking.id.substring(0, 8).toUpperCase() : booking.id.toUpperCase()}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardSurface(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border(context), width: 1),
                boxShadow: [
                  BoxShadow(
                    color:
                        (AppTheme.isDark(context)
                                ? Colors.black
                                : const Color(0xFF0A192F))
                            .withOpacity(
                              AppTheme.isDark(context) ? 0.25 : 0.09,
                            ),
                    blurRadius: 26,
                    offset: const Offset(0, 12),
                  ),
                  BoxShadow(
                    color:
                        (AppTheme.isDark(context)
                                ? Colors.black
                                : const Color(0xFF0A192F))
                            .withOpacity(
                              AppTheme.isDark(context) ? 0.12 : 0.04,
                            ),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 18,
                        color: AppTheme.primaryBlue,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Bukti Pembayaran',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (booking.paymentProofUrl != null &&
                      booking.paymentProofUrl!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        color: const Color(0xFF0A192F),
                        height: 280,
                        width: double.infinity,
                        child: InteractiveViewer(
                          minScale: 1,
                          maxScale: 4,
                          child: Image.network(
                            booking.paymentProofUrl!,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF00D2FF),
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => const Center(
                              child: Text(
                                'Gagal memuat gambar',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(20),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.cardSurfaceAlt(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.image_not_supported_rounded,
                            size: 34,
                            color: AppTheme.subtleText(context),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Tidak ada bukti transfer (bayar di kasir / belum diunggah)',
                            style: TextStyle(
                              color: AppTheme.subtleText(context),
                              fontSize: 11,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  if (booking.paymentProofUrl != null &&
                      booking.paymentProofUrl!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Cubit/scroll pada gambar untuk zoom.',
                      style: TextStyle(
                        color: AppTheme.subtleText(context),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (_isPending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _reject(context),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Tolak / Batalkan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.statusDanger,
                        side: const BorderSide(color: AppTheme.statusDanger),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approve(context),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Setujui / Lunas'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.statusSuccess,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryBlue,
                    side: const BorderSide(color: AppTheme.primaryBlue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
