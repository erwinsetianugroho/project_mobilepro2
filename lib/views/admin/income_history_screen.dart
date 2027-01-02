import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/booking_model.dart';
import 'package:ubsi_sport/models/field_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/booking_service.dart';
import 'package:ubsi_sport/services/field_service.dart';
import 'package:ubsi_sport/services/report_pdf_service.dart';
import 'package:url_launcher/url_launcher.dart';

enum FilterPeriodMode { monthly, daily, yearly, all }

class IncomeHistoryScreen extends StatefulWidget {
  final ProfileModel profile;
  final bool showBottomActionBar;

  const IncomeHistoryScreen({
    super.key,
    required this.profile,
    this.showBottomActionBar = true,
  });

  @override
  State<IncomeHistoryScreen> createState() => _IncomeHistoryScreenState();
}

class _IncomeHistoryScreenState extends State<IncomeHistoryScreen> {
  final _bookingService = BookingService();
  final _fieldService = FieldService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _searchController = TextEditingController();

  bool _isLoading = true;
  bool _isExporting = false;
  List<BookingModel> _allBookings = [];
  List<FieldModel> _fields = [];
  final Set<String> _processingIds = {};

  // Filter States
  FilterPeriodMode _periodMode = FilterPeriodMode.monthly;
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  DateTimeRange? _selectedDateRange;
  String _selectedFieldId = 'all';
  String _selectedStatus =
      'all'; // Default shows all bookings so list is immediately visible

  static const _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _statusOptions = <String, String>{
    'all': 'Semua Status',
    'lunas': 'Hanya Lunas',
    'menunggu_konfirmasi': 'Menunggu Konfirmasi',
    'menunggu_pembayaran': 'Menunggu Bayar',
    'dibatalkan': 'Dibatalkan',
  };

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDateRange = DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month, now.day),
    );
    _searchController.addListener(_onSearchChanged);
    _loadData();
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

  Future<void> _loadData({bool showLoading = true}) async {
    if (showLoading) setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        _bookingService.getAllBookingsForAdmin(),
        _fieldService.getAllFieldsForAdmin(),
      ]);

      if (!mounted) return;
      final bookings = results[0] as List<BookingModel>;
      final fields = results[1] as List<FieldModel>;

      // Auto-fallback: if current month has no data but bookings exist elsewhere, switch to 'all'
      final now = DateTime.now();
      final hasBookingsThisMonth = bookings.any(
        (b) =>
            b.bookingDate.year == now.year && b.bookingDate.month == now.month,
      );

      setState(() {
        _allBookings = bookings;
        _fields = fields;
        if (!hasBookingsThisMonth && bookings.isNotEmpty) {
          _periodMode = FilterPeriodMode.all;
        }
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

  Future<void> _confirmMarkAsPaid(BookingModel booking) async {
    final isCash = booking.paymentMethod == 'kasir_tunai';
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) {
        final isDark = AppTheme.isDark(ctx);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
            decoration: BoxDecoration(
              color: AppTheme.cardSurface(ctx),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppTheme.border(ctx)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.35 : 0.12),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.statusSuccess.withOpacity(
                      isDark ? 0.18 : 0.10,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    color: AppTheme.statusSuccess,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Konfirmasi Pelunasan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleText(ctx),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isCash
                      ? 'Tandai transaksi tunai ini sebagai lunas setelah uang diterima di kasir.'
                      : 'Tandai transaksi ini sebagai lunas dan masukkan ke pemasukan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: AppTheme.subtleText(ctx),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.bodyText(ctx),
                            side: BorderSide(
                              color: AppTheme.mutedBorder(ctx),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Batal',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.statusSuccess,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Ya, Lunas',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) return;
    await _markAsPaid(booking);
  }

  Future<void> _markAsPaid(BookingModel booking) async {
    if (_processingIds.contains(booking.id)) return;
    setState(() => _processingIds.add(booking.id));
    try {
      await _bookingService.updateBookingStatus(booking.id, 'lunas');
      if (!mounted) return;
      Navigator.of(context).maybePop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembayaran dikonfirmasi lunas. Total pemasukan diperbarui.',
          ),
          backgroundColor: AppTheme.statusSuccess,
        ),
      );
      await _loadData(showLoading: false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengonfirmasi pelunasan: $e'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _processingIds.remove(booking.id));
      }
    }
  }

  List<int> get _availableYears {
    final currentYear = DateTime.now().year;
    final years = <int>{
      currentYear - 2,
      currentYear - 1,
      currentYear,
      currentYear + 1,
    };
    for (final b in _allBookings) {
      years.add(b.bookingDate.year);
    }
    final sorted = years.toList()..sort();
    return sorted;
  }

  List<BookingModel> get _filteredBookings {
    var list = _allBookings;

    // 1. Period Filter
    switch (_periodMode) {
      case FilterPeriodMode.monthly:
        list = list.where((b) {
          return b.bookingDate.year == _selectedYear &&
              b.bookingDate.month == _selectedMonth;
        }).toList();
        break;

      case FilterPeriodMode.daily:
        if (_selectedDateRange != null) {
          final start = DateTime(
            _selectedDateRange!.start.year,
            _selectedDateRange!.start.month,
            _selectedDateRange!.start.day,
          );
          final end = DateTime(
            _selectedDateRange!.end.year,
            _selectedDateRange!.end.month,
            _selectedDateRange!.end.day,
            23,
            59,
            59,
          );
          list = list.where((b) {
            return !b.bookingDate.isBefore(start) &&
                !b.bookingDate.isAfter(end);
          }).toList();
        }
        break;

      case FilterPeriodMode.yearly:
        list = list.where((b) => b.bookingDate.year == _selectedYear).toList();
        break;

      case FilterPeriodMode.all:
        break;
    }

    // 2. Field Filter
    if (_selectedFieldId != 'all') {
      list = list.where((b) => b.fieldId == _selectedFieldId).toList();
    }

    // 3. Status Filter
    if (_selectedStatus != 'all') {
      list = list.where((b) => b.status == _selectedStatus).toList();
    }

    // 4. Search Query Filter
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((b) {
        final name = b.profile?.fullName.toLowerCase() ?? '';
        final nim = b.profile?.nim?.toLowerCase() ?? '';
        final phone = b.profile?.phone?.toLowerCase() ?? '';
        final fieldName = b.field?.name.toLowerCase() ?? '';
        final id = b.id.toLowerCase();
        return name.contains(query) ||
            nim.contains(query) ||
            phone.contains(query) ||
            fieldName.contains(query) ||
            id.contains(query);
      }).toList();
    }

    // Sort by booking date descending
    list.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));

    return list;
  }

  int get _totalRevenue {
    return _filteredBookings
        .where((b) => b.status == 'lunas')
        .fold(0, (sum, b) => sum + b.totalPrice);
  }

  int get _totalPaidCount {
    return _filteredBookings.where((b) => b.status == 'lunas').length;
  }

  int get _totalHours {
    return _filteredBookings.fold(0, (sum, b) {
      try {
        final sHour = int.parse(b.startTime.split(':')[0]);
        final eHour = int.parse(b.endTime.split(':')[0]);
        final diff = eHour - sHour;
        return sum + (diff > 0 ? diff : 1);
      } catch (_) {
        return sum + 1;
      }
    });
  }

  String get _periodLabel {
    switch (_periodMode) {
      case FilterPeriodMode.monthly:
        return '${_monthNames[_selectedMonth - 1]} $_selectedYear';
      case FilterPeriodMode.daily:
        if (_selectedDateRange == null) return 'Rentang Tanggal';
        final start = DateFormat(
          'dd MMM yyyy',
          'id_ID',
        ).format(_selectedDateRange!.start);
        final end = DateFormat(
          'dd MMM yyyy',
          'id_ID',
        ).format(_selectedDateRange!.end);
        return start == end ? start : '$start - $end';
      case FilterPeriodMode.yearly:
        return 'Tahun $_selectedYear';
      case FilterPeriodMode.all:
        return 'Semua Waktu';
    }
  }

  String get _selectedFieldLabel {
    if (_selectedFieldId == 'all') return 'Semua Lapangan';
    final match = _fields.where((f) => f.id == _selectedFieldId);
    return match.isNotEmpty ? match.first.name : 'Lapangan Dipilih';
  }

  Future<void> _handleExportPdf({bool isShare = false}) async {
    final bookings = _filteredBookings;
    if (bookings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada data transaksi yang cocok dengan filter saat ini.',
          ),
          backgroundColor: AppTheme.statusPending,
        ),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      if (isShare) {
        await ReportPdfService.sharePdfToWhatsApp(
          bookings: bookings,
          periodLabel: _periodLabel,
          filterStatusLabel: _statusOptions[_selectedStatus] ?? _selectedStatus,
          fieldFilterLabel: _selectedFieldLabel,
          adminName: widget.profile.fullName,
        );
      } else {
        await ReportPdfService.printOrDownloadPdf(
          bookings: bookings,
          periodLabel: _periodLabel,
          filterStatusLabel: _statusOptions[_selectedStatus] ?? _selectedStatus,
          fieldFilterLabel: _selectedFieldLabel,
          adminName: widget.profile.fullName,
        );
      }
    } catch (e) {
      if (!mounted) return;
      final errStr = e.toString();
      final msg = e is ReportShareException
          ? e.message
          : errStr.contains('MissingPluginException')
          ? 'Perlu restart aplikasi: Hentikan dan jalankan ulang "flutter run" agar dependensi PDF aktif.'
          : 'Gagal membuat dokumen PDF: $errStr';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppTheme.statusDanger,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _handleExportExcel() async {
    final bookings = _filteredBookings;
    if (bookings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada data transaksi yang cocok dengan filter saat ini.',
          ),
          backgroundColor: AppTheme.statusPending,
        ),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      await ReportPdfService.exportExcel(
        bookings: bookings,
        periodLabel: _periodLabel,
        filterStatusLabel: _statusOptions[_selectedStatus] ?? _selectedStatus,
        fieldFilterLabel: _selectedFieldLabel,
      );
    } catch (e) {
      if (!mounted) return;
      final errStr = e.toString();
      final msg = errStr.contains('MissingPluginException')
          ? 'Perlu restart aplikasi: Hentikan dan jalankan ulang "flutter run" agar plugin ekspor aktif.'
          : 'Gagal mengunduh Excel: $errStr';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppTheme.statusDanger,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  String _cleanPhoneForWhatsApp(String phone) {
    var cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.startsWith('0')) {
      cleaned = '62${cleaned.substring(1)}';
    } else if (cleaned.startsWith('+62')) {
      cleaned = cleaned.substring(1);
    } else if (!cleaned.startsWith('62')) {
      cleaned = '62$cleaned';
    }
    return cleaned;
  }

  String _generateReportSummaryText() {
    final now = DateTime.now();
    final timestamp = DateFormat('dd/MM/yyyy HH:mm', 'id_ID').format(now);
    final bookings = _filteredBookings;
    final lunasBookings = bookings.where((b) => b.status == 'lunas').toList();

    final buffer = StringBuffer();
    buffer.writeln('📊 *LAPORAN PEMASUKAN & BOOKING UBSI SPORT*');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('🗓 *Periode:* $_periodLabel');
    buffer.writeln('🏟 *Lapangan:* $_selectedFieldLabel');
    buffer.writeln(
      '📌 *Filter Status:* ${_statusOptions[_selectedStatus] ?? _selectedStatus}',
    );
    buffer.writeln('🕒 *Waktu Laporan:* $timestamp WIB');
    buffer.writeln('👤 *Admin Pelapor:* ${widget.profile.fullName}');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln(
      '💰 *Total Pendapatan (Lunas):* ${_currencyFormat.format(_totalRevenue)}',
    );
    buffer.writeln('✅ *Jumlah Booking Lunas:* $_totalPaidCount transaksi');
    buffer.writeln('📋 *Total Keseluruhan Data:* ${bookings.length} transaksi');
    buffer.writeln('⏱ *Total Jam Sewa:* $_totalHours Jam');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    if (lunasBookings.isNotEmpty) {
      buffer.writeln('📝 *Ringkasan Transaksi Lunas Terakhir:*');
      final previewCount = lunasBookings.length > 5 ? 5 : lunasBookings.length;
      for (int i = 0; i < previewCount; i++) {
        final b = lunasBookings[i];
        final date = DateFormat('dd/MM/yyyy', 'id_ID').format(b.bookingDate);
        final customerName = b.profile?.fullName ?? 'Pengguna';
        final fieldName = b.field?.name ?? 'Lapangan';
        final price = _currencyFormat.format(b.totalPrice);
        buffer.writeln('${i + 1}. $date - $customerName ($fieldName) : $price');
      }
      if (lunasBookings.length > 5) {
        buffer.writeln(
          '... dan ${lunasBookings.length - 5} transaksi lunas lainnya.',
        );
      }
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    }

    buffer.writeln('_Dibuat otomatis oleh Sistem Aplikasi UBSI Sport Tegal_');
    return buffer.toString();
  }

  String _generateBookingSummaryText(BookingModel booking) {
    final customer = booking.profile;
    final isMahasiswa = booking.kategoriPemesan == 'mahasiswa_ubsi';
    final date = DateFormat(
      'EEEE, dd MMMM yyyy',
      'id_ID',
    ).format(booking.bookingDate);
    final shortId = booking.id
        .substring(0, booking.id.length > 8 ? 8 : booking.id.length)
        .toUpperCase();

    final buffer = StringBuffer();
    buffer.writeln('📋 *RINCIAN BOOKING LAPANGAN UBSI SPORT*');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('🆔 *ID Booking:* #$shortId');
    buffer.writeln('🗓 *Tanggal Main:* $date');
    buffer.writeln('⏰ *Jam Sewa:* ${booking.startTime} - ${booking.endTime}');
    buffer.writeln('🏟 *Lapangan:* ${booking.field?.name ?? '-'}');
    buffer.writeln('📌 *Status:* ${booking.statusDisplay}');
    buffer.writeln(
      '💳 *Metode Pembayaran:* ${_formatPaymentMethod(booking.paymentMethod)}',
    );
    buffer.writeln(
      '💰 *Total Biaya:* ${_currencyFormat.format(booking.totalPrice)}',
    );
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('👤 *Data Pemesan:*');
    buffer.writeln('• Nama: ${customer?.fullName ?? 'Pengguna'}');
    buffer.writeln(
      '• Kategori: ${isMahasiswa ? 'Mahasiswa UBSI' : 'Orang Umum'}',
    );
    if (customer?.nim != null && customer!.nim!.isNotEmpty) {
      buffer.writeln('• NIM: ${customer.nim}');
    }
    if (customer?.phone != null && customer!.phone!.isNotEmpty) {
      buffer.writeln('• No. WhatsApp: ${customer.phone}');
    }
    if (booking.notes != null && booking.notes!.isNotEmpty) {
      buffer.writeln('• Catatan: ${booking.notes}');
    }
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('_UBSI Sport Tegal - Konfirmasi Pemesanan Lapangan_');
    return buffer.toString();
  }

  Future<void> _openWhatsAppWithText(String text) async {
    final encoded = Uri.encodeComponent(text);
    final appUri = Uri.parse('whatsapp://send?text=$encoded');
    final webUri = Uri.parse('https://wa.me/?text=$encoded');

    try {
      if (await launchUrl(appUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // WhatsApp app not installed; fall back to WhatsApp Web.
    }

    try {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat membuka WhatsApp: $e'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  Future<void> _shareToWhatsApp() async {
    await _openWhatsAppWithText(_generateReportSummaryText());
  }

  Future<void> _copyReportToClipboard() async {
    final text = _generateReportSummaryText();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Ringkasan laporan berhasil disalin ke clipboard! Siap ditempel di WhatsApp atau catatan.',
        ),
        backgroundColor: AppTheme.statusSuccess,
        duration: Duration(seconds: 3),
      ),
    );
  }

  Future<void> _shareViaEmail() async {
    final subject = 'Laporan Pemasukan UBSI Sport - $_periodLabel';
    final body = _generateReportSummaryText();
    final emailUri = Uri(
      scheme: 'mailto',
      queryParameters: {'subject': subject, 'body': body},
    );

    try {
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat membuka aplikasi email: $e'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  Future<void> _shareViaSystem() async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: _generateReportSummaryText(),
          subject: 'Laporan Pemasukan UBSI Sport - $_periodLabel',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka menu berbagi sistem: $e'),
          backgroundColor: AppTheme.statusDanger,
        ),
      );
    }
  }

  void _shareBookingDetail(BookingModel booking) {
    final text = _generateBookingSummaryText(booking);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.mutedBorder(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Bagikan Rincian Pemesanan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.titleText(context),
                ),
              ),
              const SizedBox(height: 14),
              _buildExportOptionTile(
                icon: Icons.chat_rounded,
                color: const Color(0xFF25D366),
                title: 'Bagikan ke WhatsApp',
                subtitle:
                    'Kirim rincian pemesanan ini ke kontak atau grup WhatsApp',
                onTap: () async {
                  Navigator.pop(ctx);
                  await _openWhatsAppWithText(text);
                },
              ),
              const SizedBox(height: 10),
              _buildExportOptionTile(
                icon: Icons.copy_rounded,
                color: const Color(0xFF2563EB),
                title: 'Salin Teks ke Clipboard',
                subtitle:
                    'Salin rincian pemesanan untuk ditempel di aplikasi lain',
                onTap: () async {
                  Navigator.pop(ctx);
                  await Clipboard.setData(ClipboardData(text: text));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Rincian pemesanan berhasil disalin ke papan klip!',
                      ),
                      backgroundColor: AppTheme.statusSuccess,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildExportOptionTile(
                icon: Icons.share_rounded,
                color: const Color(0xFF8B5CF6),
                title: 'Bagikan via Aplikasi Lain (Share Sheet)',
                subtitle:
                    'Bagikan melalui dialog berbagi sistem di perangkat Anda',
                onTap: () async {
                  Navigator.pop(ctx);
                  await SharePlus.instance.share(
                    ShareParams(
                      text: text,
                      subject:
                          'Rincian Booking UBSI Sport #${booking.id.substring(0, booking.id.length > 8 ? 8 : booking.id.length).toUpperCase()}',
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showShareOptionsSheet() {
    final bookings = _filteredBookings;
    if (bookings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada data transaksi yang cocok dengan filter saat ini.',
          ),
          backgroundColor: AppTheme.statusPending,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.mutedBorder(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.share_rounded,
                      color: AppTheme.primaryBlue,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bagikan Laporan Pemasukan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.titleText(context),
                          ),
                        ),
                        Text(
                          'Periode: $_periodLabel (${bookings.length} data)',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.subtleText(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Summary Highlight Box
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.cardSurfaceAlt(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.mutedBorder(context)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Pemasukan (Lunas)',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.subtleText(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _currencyFormat.format(_totalRevenue),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.statusSuccess.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$_totalPaidCount Lunas',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.statusSuccess,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Option 1: WhatsApp
              _buildExportOptionTile(
                icon: Icons.chat_rounded,
                color: const Color(0xFF25D366),
                title: 'Bagikan ke WhatsApp',
                subtitle: 'Kirim format ringkasan laporan langsung ke chat atau grup WhatsApp',
                onTap: () {
                  Navigator.pop(ctx);
                  _shareToWhatsApp();
                },
              ),
              const SizedBox(height: 10),

              // Option 2: Copy Text
              _buildExportOptionTile(
                icon: Icons.copy_rounded,
                color: const Color(0xFF2563EB),
                title: 'Salin Ringkasan Teks',
                subtitle: 'Salin rincian transaksi ke papan klip untuk ditempel di aplikasi lain',
                onTap: () {
                  Navigator.pop(ctx);
                  _copyReportToClipboard();
                },
              ),
              const SizedBox(height: 10),

              // Option 3: System Share Sheet
              _buildExportOptionTile(
                icon: Icons.share_outlined,
                color: const Color(0xFF8B5CF6),
                title: 'Bagikan via Aplikasi Lain (Share Sheet)',
                subtitle: 'Gunakan dialog berbagi perangkat untuk Telegram, Catatan, dll',
                onTap: () {
                  Navigator.pop(ctx);
                  _shareViaSystem();
                },
              ),
              const SizedBox(height: 10),

              // Option 4: Share PDF File
              _buildExportOptionTile(
                icon: Icons.picture_as_pdf_rounded,
                color: const Color(0xFFEF4444),
                title: 'Bagikan Dokumen PDF ke WhatsApp',
                subtitle: 'Kirim file dokumen PDF resmi berlogo UBSI langsung ke WhatsApp',
                onTap: () {
                  Navigator.pop(ctx);
                  _handleExportPdf(isShare: true);
                },
              ),
              const SizedBox(height: 10),

              // Option 5: Email
              _buildExportOptionTile(
                icon: Icons.email_outlined,
                color: const Color(0xFFF59E0B),
                title: 'Kirim via Email',
                subtitle: 'Buka aplikasi email dengan draf laporan lengkap',
                onTap: () {
                  Navigator.pop(ctx);
                  _shareViaEmail();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDownloadOptionsSheet() {
    final bookings = _filteredBookings;
    if (bookings.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak ada data untuk filter saat ini. Ubah filter ke "Semua Waktu" atau "Semua Status".',
          ),
          backgroundColor: AppTheme.statusPending,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.mutedBorder(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.download_rounded,
                      color: AppTheme.primaryBlue,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih Format Unduh Laporan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.titleText(context),
                          ),
                        ),
                        Text(
                          'Periode: $_periodLabel (${bookings.length} data)',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.subtleText(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Option 1: PDF Document
              _buildExportOptionTile(
                icon: Icons.picture_as_pdf_rounded,
                color: const Color(0xFFEF4444),
                title: 'Dokumen PDF Resmi',
                subtitle: 'Laporan rapi berlogo UBSI, siap cetak atau simpan ke file PDF',
                onTap: () {
                  Navigator.pop(ctx);
                  _handleExportPdf(isShare: false);
                },
              ),
              const SizedBox(height: 10),

              // Option 2: Excel
              _buildExportOptionTile(
                icon: Icons.table_chart_rounded,
                color: const Color(0xFF10B981),
                title: 'Spreadsheet Excel (.xlsx)',
                subtitle: 'Data tabular rapi dengan lebar kolom otomatis untuk pembukuan di Excel / Google Sheets',
                onTap: () {
                  Navigator.pop(ctx);
                  _handleExportExcel();
                },
              ),
              const SizedBox(height: 10),

              // Option 3: Share
              _buildExportOptionTile(
                icon: Icons.share_rounded,
                color: AppTheme.primaryBlue,
                title: 'Buka Menu Berbagi (WhatsApp / Email / Teks)',
                subtitle: 'Bagikan ringkasan laporan langsung ke WhatsApp, email, atau salin teks',
                onTap: () {
                  Navigator.pop(ctx);
                  _showShareOptionsSheet();
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardSurfaceAlt(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.mutedBorder(context)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.titleText(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppTheme.subtleText(context),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: AppTheme.subtleText(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2022),
      lastDate: DateTime(now.year + 2),
      initialDateRange:
          _selectedDateRange ??
          DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppTheme.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppTheme.titleText(context),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDateRange = picked);
    }
  }

  void _showBookingDetailModal(BookingModel booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (ctx) => _buildBookingDetailSheet(booking),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredBookings;

    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat & Laporan Pemasukan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _periodLabel,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF00D2FF),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Bagikan Laporan',
            icon: const Icon(Icons.share_rounded, size: 20),
            onPressed: _isExporting ? null : _showShareOptionsSheet,
          ),
          IconButton(
            tooltip: 'Unduh / Cetak Laporan',
            icon: _isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.download_rounded, size: 22),
            onPressed: _isExporting ? null : _showDownloadOptionsSheet,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryBlue),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppTheme.primaryBlue,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(child: _buildFilterSection()),
                  SliverToBoxAdapter(child: _buildRevenueSummaryCard()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Daftar Transaksi',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.titleText(context),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${filtered.length}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            _statusOptions[_selectedStatus] ?? _selectedStatus,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.subtleText(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (filtered.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) =>
                              _buildBookingCard(filtered[index]),
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
      bottomNavigationBar: widget.showBottomActionBar
          ? _buildBottomActionBar(filtered.length)
          : null,
    );
  }

  Widget _buildFilterSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0A192F),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Period Mode Segmented Buttons
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _buildModeTab(
                  'Bulanan',
                  FilterPeriodMode.monthly,
                  Icons.calendar_month_rounded,
                ),
                _buildModeTab(
                  'Harian',
                  FilterPeriodMode.daily,
                  Icons.date_range_rounded,
                ),
                _buildModeTab(
                  'Tahunan',
                  FilterPeriodMode.yearly,
                  Icons.bar_chart_rounded,
                ),
                _buildModeTab(
                  'Semua',
                  FilterPeriodMode.all,
                  Icons.all_inclusive_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Period Specific Controls
          _buildPeriodSpecificSelector(),
          const SizedBox(height: 12),

          // Search Field
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Cari pemesan, NIM, lapangan, ID...',
              hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: Color(0xFF00D2FF),
                size: 18,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white54,
                        size: 16,
                      ),
                      onPressed: () => setState(_searchController.clear),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white.withOpacity(0.07),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              isDense: true,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFF00D2FF),
                  width: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Status & Field Dropdown / Chips Row
          Row(
            children: [
              // Field dropdown
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedFieldId,
                      dropdownColor: const Color(0xFF0F2238),
                      icon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text(
                            'Semua Lapangan',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ..._fields.map(
                          (f) => DropdownMenuItem(
                            value: f.id,
                            child: Text(
                              f.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedFieldId = val);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Status dropdown
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedStatus,
                      dropdownColor: const Color(0xFF0F2238),
                      icon: const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      items: _statusOptions.entries.map((e) {
                        return DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedStatus = val);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab(String title, FilterPeriodMode mode, IconData icon) {
    final isSelected = _periodMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _periodMode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF00D2FF) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? const Color(0xFF0A192F) : Colors.white70,
              ),
              const SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? const Color(0xFF0A192F) : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSpecificSelector() {
    switch (_periodMode) {
      case FilterPeriodMode.monthly:
        return Row(
          children: [
            // Month Picker Dropdown
            Expanded(
              flex: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedMonth,
                    dropdownColor: const Color(0xFF0F2238),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF00D2FF),
                    ),
                    isExpanded: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    items: List.generate(12, (index) {
                      return DropdownMenuItem(
                        value: index + 1,
                        child: Text(_monthNames[index]),
                      );
                    }),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedMonth = val);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Year Picker Dropdown
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedYear,
                    dropdownColor: const Color(0xFF0F2238),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF00D2FF),
                    ),
                    isExpanded: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    items: _availableYears.map((yr) {
                      return DropdownMenuItem(value: yr, child: Text('$yr'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedYear = val);
                    },
                  ),
                ),
              ),
            ),
          ],
        );

      case FilterPeriodMode.daily:
        return InkWell(
          onTap: _pickDateRange,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00D2FF).withOpacity(0.4),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 16,
                  color: Color(0xFF00D2FF),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedDateRange != null
                        ? '${DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDateRange!.start)}  s/d  ${DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDateRange!.end)}'
                        : 'Pilih Rentang Tanggal',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(
                  Icons.edit_calendar_rounded,
                  size: 16,
                  color: Colors.white70,
                ),
              ],
            ),
          ),
        );

      case FilterPeriodMode.yearly:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedYear,
              dropdownColor: const Color(0xFF0F2238),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF00D2FF),
              ),
              isExpanded: true,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              items: _availableYears.map((yr) {
                return DropdownMenuItem(
                  value: yr,
                  child: Text('Tahun Laporan: $yr'),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedYear = val);
              },
            ),
          ),
        );

      case FilterPeriodMode.all:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: Color(0xFF00D2FF),
              ),
              SizedBox(width: 8),
              Text(
                'Menampilkan seluruh riwayat transaksi sejak awal sistem.',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildRevenueSummaryCard() {
    final lunasCount = _totalPaidCount;
    final totalCount = _filteredBookings.length;
    final avgPerOrder = lunasCount > 0
        ? (_totalRevenue / lunasCount).round()
        : 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppTheme.isDark(context)
              ? const [Color(0xFF162B45), Color(0xFF11243B)]
              : const [Color(0xFF0D6EFD), Color(0xFF0044B3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color:
                (AppTheme.isDark(context)
                        ? Colors.black
                        : const Color(0xFF0D6EFD))
                    .withOpacity(AppTheme.isDark(context) ? 0.3 : 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'TOTAL PEMASUKAN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFBFE3FF),
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _periodLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _currencyFormat.format(_totalRevenue),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Berasal dari $lunasCount transaksi lunas ($totalCount pesanan terfilter)',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSubStat(
                    label: 'Durasi Terpakai',
                    value: '$_totalHours Jam',
                    icon: Icons.timer_outlined,
                  ),
                ),
                Container(width: 1, height: 28, color: Colors.white24),
                Expanded(
                  child: _buildSubStat(
                    label: 'Rata-rata / Sewa',
                    value: _currencyFormat.format(avgPerOrder),
                    icon: Icons.insights_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF00D2FF)),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 9, color: Colors.white70),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBookingCard(BookingModel booking) {
    final isMahasiswa = booking.kategoriPemesan == 'mahasiswa_ubsi';
    final customerName = booking.profile?.fullName ?? 'Pengguna';
    final nim = booking.profile?.nim;
    final fieldName = booking.field?.name ?? 'Lapangan';

    final Color statusColor;
    final String statusLabel;
    final IconData statusIcon;

    switch (booking.status) {
      case 'lunas':
        statusColor = AppTheme.statusSuccess;
        statusLabel = 'Lunas';
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'menunggu_konfirmasi':
        statusColor = const Color(0xFF3B82F6);
        statusLabel = 'Menunggu Konfirmasi';
        statusIcon = Icons.hourglass_top_rounded;
        break;
      case 'menunggu_pembayaran':
        statusColor = AppTheme.statusPending;
        statusLabel = 'Menunggu Bayar';
        statusIcon = Icons.access_time_rounded;
        break;
      case 'dibatalkan':
        statusColor = AppTheme.statusDanger;
        statusLabel = 'Dibatalkan';
        statusIcon = Icons.cancel_rounded;
        break;
      default:
        statusColor = AppTheme.iconMuted(context);
        statusLabel = booking.status;
        statusIcon = Icons.info_outline_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              AppTheme.isDark(context) ? 0.18 : 0.03,
            ),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showBookingDetailModal(booking),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Date & Status Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_note_rounded,
                          size: 14,
                          color: AppTheme.subtleText(context),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          DateFormat(
                            'EEE, dd MMM yyyy',
                            'id_ID',
                          ).format(booking.bookingDate),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.titleText(context),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 12, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Field and Time
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A192F).withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.sports_soccer_rounded,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fieldName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.titleText(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Jam ${booking.startTime} - ${booking.endTime}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.subtleText(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _currencyFormat.format(booking.totalPrice),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: AppTheme.mutedBorder(context)),
                const SizedBox(height: 10),

                // Customer info row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: AppTheme.primaryBlue.withOpacity(
                              0.15,
                            ),
                            child: Text(
                              customerName.isNotEmpty
                                  ? customerName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              customerName,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.titleText(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isMahasiswa
                                  ? (AppTheme.isDark(context)
                                        ? const Color(0xFF142C4A)
                                        : const Color(0xFFEFF6FF))
                                  : AppTheme.cardSurfaceAlt(context),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isMahasiswa
                                    ? (AppTheme.isDark(context)
                                          ? const Color(0xFF2D4F75)
                                          : const Color(0xFFBFDBFE))
                                    : AppTheme.mutedBorder(context),
                              ),
                            ),
                            child: Text(
                              isMahasiswa
                                  ? (nim != null ? 'Mhs • $nim' : 'Mahasiswa')
                                  : 'Umum',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: isMahasiswa
                                    ? (AppTheme.isDark(context)
                                          ? const Color(0xFF8FC2FF)
                                          : AppTheme.primaryBlue)
                                    : AppTheme.subtleText(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatPaymentMethod(booking.paymentMethod),
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.subtleText(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 42,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak Ada Data Riwayat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.titleText(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tidak ditemukan transaksi pada periode $_periodLabel dengan filter yang dipilih.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.subtleText(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _periodMode = FilterPeriodMode.all;
                  _selectedStatus = 'all';
                  _selectedFieldId = 'all';
                  _searchController.clear();
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset Semua Filter'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                side: const BorderSide(color: AppTheme.primaryBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(int count) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              AppTheme.isDark(context) ? 0.22 : 0.06,
            ),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: OutlinedButton.icon(
                onPressed: _isExporting ? null : _handleExportExcel,
                icon: const Icon(Icons.table_chart_rounded, size: 16),
                label: const Text(
                  'Excel',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.titleText(context),
                  side: BorderSide(color: AppTheme.mutedBorder(context)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 6,
              child: ElevatedButton.icon(
                onPressed: _isExporting ? null : _showDownloadOptionsSheet,
                icon: _isExporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.download_rounded, size: 18),
                label: Text(
                  _isExporting ? 'Memproses...' : 'Unduh Laporan ($count)',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingDetailSheet(BookingModel booking) {
    final customer = booking.profile;
    final isMahasiswa = booking.kategoriPemesan == 'mahasiswa_ubsi';

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.cardSurface(context),
          borderRadius: BorderRadius.circular(28),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.mutedBorder(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Detail Riwayat Transaksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.titleText(context),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Bagikan Rincian Booking',
                        icon: const Icon(
                          Icons.share_rounded,
                          size: 20,
                          color: AppTheme.primaryBlue,
                        ),
                        onPressed: () => _shareBookingDetail(booking),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Summary Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.mutedBorder(context)),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'ID Booking',
                      booking.id
                          .substring(
                            0,
                            booking.id.length > 8 ? 8 : booking.id.length,
                          )
                          .toUpperCase(),
                    ),
                    _buildDetailRow(
                      'Tanggal',
                      DateFormat(
                        'EEEE, dd MMMM yyyy',
                        'id_ID',
                      ).format(booking.bookingDate),
                    ),
                    _buildDetailRow(
                      'Jam Sewa',
                      '${booking.startTime} - ${booking.endTime}',
                    ),
                    _buildDetailRow('Lapangan', booking.field?.name ?? '-'),
                    _buildDetailRow('Status', booking.statusDisplay),
                    _buildDetailRow(
                      'Metode Bayar',
                      _formatPaymentMethod(booking.paymentMethod),
                    ),
                    const Divider(height: 18),
                    _buildDetailRow(
                      'Total Pembayaran',
                      _currencyFormat.format(booking.totalPrice),
                      isHighlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Customer Info
              Text(
                'Informasi Pemesan',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.titleText(context),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.mutedBorder(context)),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'Nama Lengkap',
                      customer?.fullName ?? 'Pengguna',
                    ),
                    _buildDetailRow(
                      'Kategori',
                      isMahasiswa ? 'Mahasiswa UBSI' : 'Orang Umum',
                    ),
                    if (customer?.nim != null && customer!.nim!.isNotEmpty)
                      _buildDetailRow('NIM', customer.nim!),
                    if (customer?.phone != null && customer!.phone!.isNotEmpty)
                      _buildDetailRow('Nomor WhatsApp', customer.phone!),
                    if (booking.notes != null && booking.notes!.isNotEmpty)
                      _buildDetailRow('Catatan Khusus', booking.notes!),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (customer?.phone != null &&
                      customer!.phone!.isNotEmpty) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF16A34A),
                          side: const BorderSide(color: Color(0xFF86EFAC)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.chat_rounded, size: 16),
                        label: const Text(
                          'Chat WA',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () {
                          final cleaned = _cleanPhoneForWhatsApp(
                            customer.phone!,
                          );
                          final text = Uri.encodeComponent(
                            'Halo kak ${customer.fullName}, saya Admin UBSI Sport terkait booking lapangan (${booking.field?.name ?? 'Lapangan'}) pada tanggal ${DateFormat('dd/MM/yyyy').format(booking.bookingDate)} jam ${booking.startTime}-${booking.endTime}.',
                          );
                          launchUrl(
                            Uri.parse('https://wa.me/$cleaned?text=$text'),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: const Text(
                        'Bagikan Rincian',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () => _shareBookingDetail(booking),
                    ),
                  ),
                ],
              ),

              if (booking.paymentProofUrl != null &&
                  booking.paymentProofUrl!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Bukti Pembayaran',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.titleText(context),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    booking.paymentProofUrl!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 100,
                      color: AppTheme.cardSurfaceAlt(context),
                      alignment: Alignment.center,
                      child: Text(
                        'Gagal memuat foto bukti bayar',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.subtleText(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              if (booking.status != 'lunas' &&
                  booking.status != 'dibatalkan') ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _processingIds.contains(booking.id)
                        ? null
                        : () => _confirmMarkAsPaid(booking),
                    icon: _processingIds.contains(booking.id)
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.verified_rounded, size: 18),
                    label: Text(
                      booking.paymentMethod == 'kasir_tunai'
                          ? 'Konfirmasi Lunas (Tunai Diterima)'
                          : 'Konfirmasi Pembayaran Lunas',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.statusSuccess,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  booking.paymentMethod == 'kasir_tunai'
                      ? 'Gunakan tombol ini setelah uang tunai diterima. Setelah lunas, transaksi masuk ke Total Pemasukan & laporan.'
                      : 'Setelah dikonfirmasi lunas, transaksi masuk ke Total Pemasukan & laporan.',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.subtleText(context),
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppTheme.subtleText(context)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: isHighlight ? 14 : 12,
                fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w700,
                color: isHighlight
                    ? (AppTheme.isDark(context)
                          ? const Color(0xFF8FC2FF)
                          : AppTheme.primaryBlue)
                    : AppTheme.titleText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'transfer_bank':
        return 'Transfer Bank';
      case 'kasir_tunai':
        return 'Tunai Kasir';
      case 'qris':
        return 'QRIS';
      default:
        return method.replaceAll('_', ' ').toUpperCase();
    }
  }
}
