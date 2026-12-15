import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/models/field_model.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/services/field_service.dart';
import 'package:ubsi_sport/views/booking/checkout_screen.dart';
import 'package:ubsi_sport/widgets/field_artwork.dart';

class FieldDetailScreen extends StatefulWidget {
  final FieldModel field;
  final ProfileModel profile;

  const FieldDetailScreen({
    super.key,
    required this.field,
    required this.profile,
  });

  @override
  State<FieldDetailScreen> createState() => _FieldDetailScreenState();
}

class _FieldDetailScreenState extends State<FieldDetailScreen> {
  final _fieldService = FieldService();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  late DateTime _selectedDate;
  String? _selectedSlot;
  String? _selectedStartTime;
  String? _selectedEndTime;
  List<String> _bookedSlots = [];
  Map<String, List<String>> _bookedSlotsByDate = {};
  bool _isLoadingSlots = false;

  // Standard operational slots
  final List<String> _availableSlots = [
    '09:00 - 10:00',
    '10:00 - 11:00',
    '11:00 - 12:00',
    '13:00 - 14:00',
    '14:00 - 15:00',
    '15:00 - 16:00',
    '16:00 - 17:00',
    '18:00 - 19:00',
    '19:00 - 20:00',
    '20:00 - 21:00',
    '21:00 - 22:00',
  ];

  bool get _hasSelection =>
      _selectedStartTime != null && _selectedEndTime != null;

  int get _durationHours {
    if (!_hasSelection) return 0;
    return ((_timeToMinutes(_selectedEndTime!) -
                _timeToMinutes(_selectedStartTime!)) /
            60)
        .round();
  }

  String get _selectedTimeLabel => _hasSelection
      ? '$_selectedStartTime - $_selectedEndTime'
      : 'Belum ada jam dipilih';

  int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  List<int> _parseRange(String value) {
    final parts = value.split(' - ');
    return [_timeToMinutes(parts[0]), _timeToMinutes(parts[1])];
  }

  String _dateKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isSlotPast(String slot) {
    if (!_isToday(_selectedDate)) return false;
    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final start = _parseRange(slot)[0];
    return start <= nowMinutes;
  }

  bool _isSlotBooked(String slot) => _isSlotBookedIn(slot, _bookedSlots);

  bool _isSlotBookedIn(String slot, List<String> bookedSlots) {
    final range = _parseRange(slot);
    for (final booked in bookedSlots) {
      final bookedRange = _parseRange(booked);
      if (range[0] < bookedRange[1] && bookedRange[0] < range[1]) return true;
    }
    return false;
  }

  bool _isSlotUnavailable(String slot) =>
      _isSlotBooked(slot) || _isSlotPast(slot);

  bool _isDateFullyBooked(DateTime date) {
    final booked = _bookedSlotsByDate[_dateKey(date)] ?? const <String>[];
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final nowMinutes = now.hour * 60 + now.minute;

    // Cek seluruh jam operasional 09.00-22.00, termasuk celah 12.00-13.00
    // yang bisa dipesan lewat pengaturan jam sendiri.
    for (var hour = 9; hour < 22; hour++) {
      final slotStart = hour * 60;
      final isPast = isToday && slotStart <= nowMinutes;
      if (isPast) continue;
      if (!_isRangeBookedIn(hour, hour + 1, booked)) return false;
    }
    return true;
  }

  DateTime? _nextAvailableDate(DateTime start, DateTime end) {
    var date = start;
    while (!date.isAfter(end)) {
      if (!_isDateFullyBooked(date)) return date;
      date = date.add(const Duration(days: 1));
    }
    return null;
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
      _selectedSlot = null;
      _selectedStartTime = null;
      _selectedEndTime = null;
      _bookedSlots = _bookedSlotsByDate[_dateKey(date)] ?? [];
    });
  }

  bool _isRangeBooked(int startHour, int endHour) =>
      _isRangeBookedIn(startHour, endHour, _bookedSlots);

  bool _isRangeBookedIn(int startHour, int endHour, List<String> bookedSlots) {
    final startMinutes = startHour * 60;
    final endMinutes = endHour * 60;
    for (final booked in bookedSlots) {
      final bookedRange = _parseRange(booked);
      if (startMinutes < bookedRange[1] && bookedRange[0] < endMinutes) {
        return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    setState(() => _isLoadingSlots = true);
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final end = start.add(const Duration(days: 60));
      final bookedByDate = await _fieldService.getBookedSlotsForRange(
        fieldId: widget.field.id,
        startDate: start,
        endDate: end,
      );
      if (mounted) {
        setState(() {
          _bookedSlotsByDate = bookedByDate;
          _bookedSlots = bookedByDate[_dateKey(_selectedDate)] ?? [];
          _isLoadingSlots = false;
          // Deselect slot if it's already booked on the new date
          if (_selectedSlot != null && _isSlotUnavailable(_selectedSlot!)) {
            _selectedSlot = null;
            _selectedStartTime = null;
            _selectedEndTime = null;
          }
          if (_selectedSlot == null && _hasSelection) {
            final startHour = _timeToMinutes(_selectedStartTime!) ~/ 60;
            final endHour = (_timeToMinutes(_selectedEndTime!) / 60).ceil();
            final now = DateTime.now();
            final isToday = _isToday(_selectedDate);
            final minStartHour = isToday ? (now.hour + 1).clamp(9, 22) : 9;
            final past = isToday && startHour < minStartHour;
            if (past || _isRangeBooked(startHour, endHour)) {
              _selectedStartTime = null;
              _selectedEndTime = null;
            }
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingSlots = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMahasiswa = widget.profile.isMahasiswa;

    return Scaffold(
      backgroundColor: AppTheme.pageBg(context),
      body: Column(
        children: [
          // Scrollable upper content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Field Image Banner with Back Button & Rating
                  _buildImageHeader(),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Field Name
                        Text(
                          widget.field.name,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.titleText(context),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Stars, Indoor Tag & Location
                        Row(
                          children: [
                            Row(
                              children: List.generate(
                                5,
                                (i) => const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFBBF24),
                                  size: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.cardSurfaceAlt(context),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                widget.field.isIndoor ? 'Indoor' : 'Outdoor',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.bodyText(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: AppTheme.subtleText(context),
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.field.location,
                                style: TextStyle(
                                  color: AppTheme.subtleText(context),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildRateInfo(),

                        const SizedBox(height: 20),

                        // Date picker: quick strip + monthly calendar
                        _buildDateSection(),

                        const SizedBox(height: 24),

                        // Time Slots Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pilih Slot Jam',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.titleText(context),
                              ),
                            ),
                            if (_isLoadingSlots)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pilih satu slot untuk 1 jam, atau atur durasi sendiri di bawah.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.subtleText(context),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Time Slots Grid
                        _buildTimeSlotsGrid(),

                        const SizedBox(height: 20),

                        // Active Discount Banner (Mockup Screen 3: "% Diskon mahasiswa 70% aktif!")
                        if (isMahasiswa)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.isDark(context)
                                  ? const Color(0xFF123A67)
                                  : const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.isDark(context)
                                    ? const Color(0xFF2E5F96)
                                    : const Color(0xFFBFDBFE),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF0D6EFD),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.percent_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Diskon mahasiswa 70% aktif!',
                                    style: TextStyle(
                                      color: AppTheme.isDark(context)
                                          ? const Color(0xFFD8EBFF)
                                          : const Color(0xFF1D4ED8),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Action Button ("Pilih & Lanjutkan")
          _buildBottomAction(),
        ],
      ),
    );
  }

  Widget _buildRateInfo() {
    final isMahasiswa = widget.profile.isMahasiswa;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardSurfaceAlt(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildRateItem(
              icon: Icons.wb_sunny_rounded,
              label: 'Siang (09.00 - 18.00)',
              price: widget.field.getPrice(isMahasiswa),
              color: const Color(0xFFF59E0B),
            ),
          ),
          Container(
            width: 1,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: AppTheme.border(context),
          ),
          Expanded(
            child: _buildRateItem(
              icon: Icons.nightlight_round,
              label: 'Malam (18.00 - 22.00)',
              price: widget.field.getNightPrice(isMahasiswa),
              color: const Color(0xFF6366F1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRateItem({
    required IconData icon,
    required String label,
    required int price,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.subtleText(context),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          '${_currencyFormat.format(price)}/jam',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppTheme.titleText(context),
          ),
        ),
      ],
    );
  }

  Widget _buildImageHeader() {
    return Stack(
      children: [
        SizedBox(
          height: 240,
          width: double.infinity,
          child: widget.field.imageUrl != null
              ? Image.network(
                  widget.field.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      FieldArtwork(field: widget.field, height: 240),
                )
              : FieldArtwork(field: widget.field, height: 240),
        ),
        // Dark gradient overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        // Back Button
        Positioned(
          top: 48,
          left: 20,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: Colors.black87,
              ),
            ),
          ),
        ),
        // Rating Badge (e.g. "★ 4.8")
        Positioned(
          top: 48,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFF59E0B),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.field.rating.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pilih Tanggal',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.titleText(context),
              ),
            ),
            TextButton.icon(
              onPressed: _pickDateFromCalendar,
              icon: const Icon(Icons.calendar_month_rounded, size: 16),
              label: const Text('Kalender'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryBlue,
                backgroundColor: AppTheme.isDark(context)
                    ? const Color(0xFF123A67)
                    : const Color(0xFFEFF6FF),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        Text(
          DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate),
          style: TextStyle(fontSize: 12, color: AppTheme.subtleText(context)),
        ),
        const SizedBox(height: 10),
        _buildHorizontalDatePicker(),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 13,
              color: AppTheme.subtleText(context),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                'Tanggal penuh, jam yang sudah dibooking, dan jam yang sudah lewat otomatis tidak bisa dipilih.',
                style: TextStyle(
                  fontSize: 10.5,
                  color: AppTheme.subtleText(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickDateFromCalendar() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = today.add(const Duration(days: 60));

    var initialDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    if (initialDate.isBefore(today)) initialDate = today;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;
    if (_isDateFullyBooked(initialDate)) {
      initialDate =
          _nextAvailableDate(initialDate, lastDate) ??
          _nextAvailableDate(today, lastDate) ??
          today;
    }
    if (_isDateFullyBooked(initialDate)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua tanggal dalam 60 hari sudah penuh.'),
        ),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
      helpText: 'Pilih Tanggal Sewa',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      selectableDayPredicate: (date) => !_isDateFullyBooked(date),
    );
    if (picked == null || !mounted) return;

    _selectDate(picked);
    _loadAvailability();
  }

  Widget _buildHorizontalDatePicker() {
    final now = DateTime.now();
    return SizedBox(
      height: 75,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: 14, // Next 14 days
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final date = now.add(Duration(days: index));
          final isFull = _isDateFullyBooked(date);
          final isSelected =
              !isFull && DateUtils.isSameDay(_selectedDate, date);
          final dayName = DateFormat('E', 'id_ID').format(date);
          final dayNum = DateFormat('d').format(date);

          return GestureDetector(
            onTap: () {
              if (isFull) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Tanggal ${DateFormat('d MMMM', 'id_ID').format(date)} sudah penuh. Pilih tanggal lain.',
                    ),
                  ),
                );
                return;
              }
              _selectDate(date);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 54,
              decoration: BoxDecoration(
                color: isFull
                    ? AppTheme.cardSurfaceAlt(context)
                    : isSelected
                    ? const Color(0xFF0D6EFD)
                    : AppTheme.cardSurface(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isFull
                      ? AppTheme.border(context)
                      : isSelected
                      ? const Color(0xFF0D6EFD)
                      : AppTheme.mutedBorder(context),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF0D6EFD).withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      decoration: isFull ? TextDecoration.lineThrough : null,
                      color: isFull
                          ? AppTheme.subtleText(context)
                          : isSelected
                          ? Colors.white70
                          : AppTheme.subtleText(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dayNum,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      decoration: isFull ? TextDecoration.lineThrough : null,
                      color: isFull
                          ? AppTheme.subtleText(context)
                          : isSelected
                          ? Colors.white
                          : AppTheme.titleText(context),
                    ),
                  ),
                  if (isFull) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Penuh',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.subtleText(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSlotsGrid() {
    return Column(
      children: [
        Opacity(
          opacity: _isLoadingSlots ? 0.55 : 1,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _availableSlots.map((slot) {
              final isBooked = _isSlotBooked(slot);
              final isPast = _isSlotPast(slot);
              final isSelected = _selectedSlot == slot;

              if (isBooked || isPast) {
                final label = isBooked ? 'Sudah dibooking' : 'Sudah lewat';
                return Container(
                  width: (MediaQuery.of(context).size.width - 50) / 2,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cardSurfaceAlt(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.border(context)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        slot,
                        style: TextStyle(
                          color: AppTheme.subtleText(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          color: AppTheme.subtleText(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return GestureDetector(
                onTap: _isLoadingSlots ? null : () => _selectSlot(slot),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: (MediaQuery.of(context).size.width - 50) / 2,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF0D6EFD)
                        : AppTheme.cardSurface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0D6EFD)
                          : AppTheme.mutedBorder(context),
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF0D6EFD).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSelected) ...[
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                          ],
                          Text(
                            slot,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : (AppTheme.isDark(context)
                                        ? const Color(0xFF8FC2FF)
                                        : const Color(0xFF0D6EFD)),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _currencyFormat.format(
                          widget.field.getPriceForHour(
                            widget.profile.isMahasiswa,
                            int.parse(slot.substring(0, 2)),
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white70
                              : AppTheme.subtleText(context),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        _buildCustomTimeTile(),
      ],
    );
  }

  void _selectSlot(String slot) {
    final parts = slot.split(' - ');
    setState(() {
      if (_selectedSlot == slot) {
        _selectedSlot = null;
        _selectedStartTime = null;
        _selectedEndTime = null;
      } else {
        _selectedSlot = slot;
        _selectedStartTime = parts[0];
        _selectedEndTime = parts[1];
      }
    });
  }

  Widget _buildCustomTimeTile() {
    final isCustomSelected = _selectedSlot == null && _hasSelection;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showCustomTimeSheet(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isCustomSelected
                ? (AppTheme.isDark(context)
                      ? const Color(0xFF123A67)
                      : const Color(0xFFEFF6FF))
                : AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCustomSelected
                  ? const Color(0xFF0D6EFD)
                  : AppTheme.mutedBorder(context),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isCustomSelected
                      ? const Color(0xFF0D6EFD)
                      : (AppTheme.isDark(context)
                            ? const Color(0xFF123A67)
                            : const Color(0xFFEFF6FF)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.schedule_rounded,
                  color: isCustomSelected ? Colors.white : AppTheme.primaryBlue,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCustomSelected
                          ? 'Jam Custom Dipilih'
                          : 'Atur Jam Sendiri',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.titleText(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCustomSelected
                          ? '$_selectedTimeLabel • $_durationHours jam'
                          : 'Butuh lebih dari 1 jam? Pilih jam mulai & selesai',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.subtleText(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.subtleText(context),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCustomTimeSheet() async {
    final now = DateTime.now();
    final isToday = _isToday(_selectedDate);
    // Slot tidak bisa dipilih jika jam mulai sudah lewat/sedang berjalan.
    // Contoh: sekarang 16:30, maka slot 16:00-17:00 tidak bisa dipilih.
    final minStartHour = isToday ? (now.hour + 1) : 9;

    if (isToday && minStartHour > 21) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Jam operasional hari ini sudah lewat. Pilih tanggal lain.',
          ),
        ),
      );
      return;
    }
    final effectiveMinStartHour = minStartHour < 9 ? 9 : minStartHour;

    var startHour = effectiveMinStartHour;
    var endHour = (startHour + 1).clamp(startHour + 1, 22);

    if (_hasSelection) {
      final start = _timeToMinutes(_selectedStartTime!) ~/ 60;
      final end = (_timeToMinutes(_selectedEndTime!) / 60).ceil();
      final candidateStart = start.clamp(effectiveMinStartHour, 21).toInt();
      startHour = candidateStart;
      endHour = end.clamp(startHour + 1, 22).toInt();
    }

    final result = await showModalBottomSheet<_HourRange>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardSurface(context),
      barrierColor: Colors.black.withOpacity(0.4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final endHours = List<int>.generate(
              22 - startHour,
              (i) => startHour + 1 + i,
            );
            final hasConflict = _isRangeBooked(startHour, endHour);
            final duration = endHour - startHour;
            final total = widget.field.calculatePrice(
              isMahasiswa: widget.profile.isMahasiswa,
              startHour: startHour,
              endHour: endHour,
            );

            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppTheme.mutedBorder(context),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Atur Jam Sendiri',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.titleText(context),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(sheetContext),
                          customBorder: const CircleBorder(),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.cardSurfaceAlt(context),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppTheme.subtleText(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih durasi sewa sesuai kebutuhanmu. Tarif malam berlaku mulai 18.00.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.subtleText(context),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildHourDropdown(
                            label: 'Jam Mulai',
                            value: startHour,
                            items: List<int>.generate(
                              22 - effectiveMinStartHour,
                              (i) => effectiveMinStartHour + i,
                            ),
                            onChanged: (value) {
                              if (value == null) return;
                              setSheetState(() {
                                startHour = value;
                                if (endHour <= startHour)
                                  endHour = startHour + 1;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildHourDropdown(
                            label: 'Jam Selesai',
                            value: endHour,
                            items: endHours,
                            onChanged: (value) {
                              if (value == null) return;
                              setSheetState(() => endHour = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: hasConflict
                            ? (AppTheme.isDark(context)
                                  ? const Color(0xFF4A1F27)
                                  : const Color(0xFFFEF2F2))
                            : (AppTheme.isDark(context)
                                  ? const Color(0xFF123A67)
                                  : const Color(0xFFF0F7FF)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: hasConflict
                              ? (AppTheme.isDark(context)
                                    ? const Color(0xFF7F3340)
                                    : const Color(0xFFFECACA))
                              : (AppTheme.isDark(context)
                                    ? const Color(0xFF2E5F96)
                                    : const Color(0xFFD6E8FF)),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                hasConflict
                                    ? Icons.error_outline_rounded
                                    : Icons.timelapse_rounded,
                                size: 18,
                                color: hasConflict
                                    ? (AppTheme.isDark(context)
                                          ? const Color(0xFFFCA5A5)
                                          : const Color(0xFFDC2626))
                                    : (AppTheme.isDark(context)
                                          ? const Color(0xFF8FC2FF)
                                          : const Color(0xFF0D6EFD)),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  hasConflict
                                      ? 'Jam tersebut sudah dibooking'
                                      : '$duration jam • ${_formatHour(startHour)} - ${_formatHour(endHour)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: hasConflict
                                        ? (AppTheme.isDark(context)
                                              ? const Color(0xFFFCA5A5)
                                              : const Color(0xFFDC2626))
                                        : (AppTheme.isDark(context)
                                              ? const Color(0xFFCBE3FF)
                                              : const Color(0xFF1D4ED8)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total biaya',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.subtleText(context),
                                ),
                              ),
                              Text(
                                _currencyFormat.format(total),
                                style: TextStyle(
                                  fontSize: 16,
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
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: hasConflict
                            ? null
                            : () => Navigator.pop(
                                sheetContext,
                                _HourRange(
                                  startHour: startHour,
                                  endHour: endHour,
                                ),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D6EFD),
                          disabledBackgroundColor: AppTheme.mutedBorder(
                            context,
                          ),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Gunakan Jam Ini',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    setState(() {
      _selectedSlot = null;
      _selectedStartTime = _formatHour(result.startHour);
      _selectedEndTime = _formatHour(result.endHour);
    });
  }

  Widget _buildHourDropdown({
    required String label,
    required int value,
    required List<int> items,
    required ValueChanged<int?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.subtleText(context),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          value: value,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.inputFill(context),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppTheme.border(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFF0D6EFD),
                width: 1.5,
              ),
            ),
          ),
          items: items
              .map(
                (hour) => DropdownMenuItem<int>(
                  value: hour,
                  child: Text(
                    _formatHour(hour),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.titleText(context),
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  String _formatHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  Widget _buildBottomAction() {
    final isMahasiswa = widget.profile.isMahasiswa;
    final dayPrice = widget.field.getPrice(isMahasiswa);
    final duration = _durationHours;
    final totalPrice = _hasSelection
        ? widget.field.calculatePrice(
            isMahasiswa: isMahasiswa,
            startHour: int.parse(_selectedStartTime!.substring(0, 2)),
            endHour: int.parse(_selectedEndTime!.substring(0, 2)),
          )
        : 0;
    final canContinue = _hasSelection && duration > 0 && totalPrice > 0;
    final dateLabel = DateFormat(
      'EEE, d MMM yyyy',
      'id_ID',
    ).format(_selectedDate);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              AppTheme.isDark(context) ? 0.3 : 0.06,
            ),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.subtleText(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      canContinue ? _selectedTimeLabel : 'Pilih jam main dulu',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.titleText(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    canContinue ? '$duration jam' : 'Durasi',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.subtleText(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _currencyFormat.format(canContinue ? totalPrice : dayPrice),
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
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: canContinue
                  ? () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CheckoutScreen(
                            field: widget.field,
                            profile: widget.profile,
                            bookingDate: _selectedDate,
                            startTime: '${_selectedStartTime!}:00',
                            endTime: '${_selectedEndTime!}:00',
                            totalPrice: totalPrice,
                          ),
                        ),
                      );
                      if (mounted) _loadAvailability();
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D6EFD),
                disabledBackgroundColor: AppTheme.mutedBorder(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: Text(
                canContinue ? 'Lanjut ke Pembayaran' : 'Pilih Jam Dulu',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HourRange {
  final int startHour;
  final int endHour;

  const _HourRange({required this.startHour, required this.endHour});
}
