import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/views/admin/admin_dashboard_screen.dart';
import 'package:ubsi_sport/views/admin/income_history_screen.dart';
import 'package:ubsi_sport/views/admin/manage_events_screen.dart';
import 'package:ubsi_sport/views/admin/manage_fields_screen.dart';

const double _navBarHeight = 66;
const double _barCornerRadius = _navBarHeight / 2;
const double _notchFilletRadius = 12;

class AdminMainNavigation extends StatefulWidget {
  final ProfileModel profile;
  final int initialIndex;

  const AdminMainNavigation({
    super.key,
    required this.profile,
    this.initialIndex = 0,
  });

  @override
  State<AdminMainNavigation> createState() => _AdminMainNavigationState();
}

class _AdminMainNavigationState extends State<AdminMainNavigation>
    with SingleTickerProviderStateMixin {
  static const _navTop = Color(0xEE1B2735);
  static const _navMiddle = Color(0xEE121C28);
  static const _navBottom = Color(0xEE0A111A);
  static const _floatingCard = Color(0xFFBFC9D1);
  static const _activeIcon = Color(0xFF0A111A);
  static const _inactive = Color(0xFFA8B6C5);

  static const double _containerHeight = 104;
  static const double _notchRadius = 33;
  static const double _cardCenterY = -4;
  static const double _cardDiameter = 42;
  static const double _cardRadius = _cardDiameter / 2;
  static const double _activeIconSize = 23;
  static const double _contentBottomInset = _navBarHeight + 24;

  static const List<IconData> _navIcons = [
    Icons.space_dashboard_rounded,
    Icons.stadium_rounded,
    Icons.emoji_events_rounded,
    Icons.receipt_long_rounded,
  ];

  static const List<String> _navLabels = [
    'Dashboard',
    'Kelola Lapangan',
    'Kelola Turnamen',
    'Riwayat & Laporan',
  ];

  int _currentIndex = 0;
  late final List<Widget?> _screens;
  late final AnimationController _notchController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
    _screens = List<Widget?>.filled(4, null);
    _screens[_currentIndex] = _buildScreen(_currentIndex);
    _notchController = AnimationController.unbounded(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..value = _currentIndex.toDouble();
  }

  @override
  void dispose() {
    _notchController.dispose();
    super.dispose();
  }

  Widget _buildScreen(int index) {
    switch (index) {
      case 0:
        return AdminDashboardScreen(profile: widget.profile);
      case 1:
        return const ManageFieldsScreen();
      case 2:
        return const ManageEventsScreen();
      case 3:
        return IncomeHistoryScreen(
          profile: widget.profile,
          showBottomActionBar: false,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTab(int index, MediaQueryData mediaQuery) {
    final screen = _screens[index] ?? const SizedBox.shrink();
    return MediaQuery(
      data: mediaQuery.copyWith(
        padding: mediaQuery.padding.copyWith(
          bottom: mediaQuery.padding.bottom + _contentBottomInset,
        ),
      ),
      child: screen,
    );
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _screens[index] ??= _buildScreen(index);
      _currentIndex = index;
    });
    _notchController.animateTo(
      index.toDouble(),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _selectTab(0);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEEF3FA),
        resizeToAvoidBottomInset: false,
        extendBody: true,
        body: IndexedStack(
          index: _currentIndex,
          children: List<Widget>.generate(
            4,
            (index) => _buildTab(index, mediaQuery),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(8, 0, 8, 24),
          child: SizedBox(
            height: _containerHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final barWidth = constraints.maxWidth;
                final filletDistance = math.sqrt(
                  math.pow(_notchRadius + _notchFilletRadius, 2) -
                      math.pow(_notchFilletRadius - _cardCenterY, 2),
                );
                final tangentDx =
                    filletDistance /
                    (_notchRadius + _notchFilletRadius) *
                    _notchRadius;
                final minOuterCenter = _barCornerRadius + tangentDx + 1;
                final outerCenter = math.max(minOuterCenter, barWidth * 0.18);
                final inset = (outerCenter - barWidth / 8) / 0.75;
                final itemWidth = (barWidth - inset * 2) / 4;

                double centerFor(double index) =>
                    inset + (index + 0.5) * itemWidth;

                return AnimatedBuilder(
                  animation: _notchController,
                  builder: (context, _) {
                    final notchX = centerFor(
                      _notchController.value.clamp(0.0, 3.0).toDouble(),
                    );

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: _navBarHeight,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: ClipPath(
                                  clipper: _NavBarClipper(
                                    notchRadius: _notchRadius,
                                    notchCenterY: _cardCenterY,
                                    notchCenterX: notchX,
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 28,
                                      sigmaY: 28,
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        const DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                _navTop,
                                                _navMiddle,
                                                _navBottom,
                                              ],
                                              stops: [0, 0.5, 1],
                                            ),
                                          ),
                                        ),
                                        const DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0x00000000),
                                                Color(0x00000000),
                                                Color(0x66020B14),
                                              ],
                                              stops: [0, 0.62, 1],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _NavBarBorderPainter(
                                    notchRadius: _notchRadius,
                                    notchCenterY: _cardCenterY,
                                    notchCenterX: notchX,
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: inset,
                                  ),
                                  child: Row(
                                    children: [
                                      for (var i = 0; i < _navIcons.length; i++)
                                        Expanded(child: _buildNavItem(i)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: notchX - _cardRadius,
                          bottom: _navBarHeight - _cardCenterY - _cardRadius,
                          width: _cardDiameter,
                          height: _cardDiameter,
                          child: IgnorePointer(
                            child: Semantics(
                              label: _navLabels[_currentIndex],
                              selected: true,
                              button: true,
                              child: _buildFloatingIcon(),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingIcon() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: _floatingCard,
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: Icon(
            _navIcons[_currentIndex],
            key: ValueKey(_currentIndex),
            color: _activeIcon,
            size: _activeIconSize,
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final isSelected = _currentIndex == index;
    return Semantics(
      label: _navLabels[index],
      selected: isSelected,
      button: true,
      child: GestureDetector(
        onTap: () => _selectTab(index),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: _navBarHeight,
          child: Center(
            child: AnimatedOpacity(
              opacity: isSelected ? 0 : 1,
              duration: isSelected
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: AnimatedScale(
                scale: isSelected ? 0.7 : 1,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Icon(_navIcons[index], size: 26, color: _inactive),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Path _buildNavBarPath(
  Size size, {
  required double notchRadius,
  required double notchCenterY,
  required double notchCenterX,
}) {
  const filletRadius = _notchFilletRadius;
  final notchCenter = Offset(notchCenterX, notchCenterY);
  final filletDistance = math.sqrt(
    math.pow(notchRadius + filletRadius, 2) -
        math.pow(filletRadius - notchCenterY, 2),
  );
  final tangentDx = filletDistance / (notchRadius + filletRadius) * notchRadius;
  final tangentDy =
      (filletRadius - notchCenterY) /
      (notchRadius + filletRadius) *
      notchRadius;

  final leftTangent = Offset(
    notchCenter.dx - tangentDx,
    notchCenter.dy + tangentDy,
  );
  final rightTangent = Offset(
    notchCenter.dx + tangentDx,
    notchCenter.dy + tangentDy,
  );

  final leftNotchAngle = math.atan2(
    leftTangent.dy - notchCenter.dy,
    leftTangent.dx - notchCenter.dx,
  );
  final rightNotchAngle = math.atan2(
    rightTangent.dy - notchCenter.dy,
    rightTangent.dx - notchCenter.dx,
  );

  final leftStartX = math.max(
    _barCornerRadius,
    notchCenter.dx - filletDistance,
  );
  final rightStartX = math.min(
    size.width - _barCornerRadius,
    notchCenter.dx + filletDistance,
  );
  final leftStart = Offset(leftStartX, 0);
  final rightStart = Offset(rightStartX, 0);

  final leftDir = Offset(math.sin(leftNotchAngle), -math.cos(leftNotchAngle));
  final rightDir = Offset(
    math.sin(rightNotchAngle),
    -math.cos(rightNotchAngle),
  );

  final leftK = (leftTangent - leftStart).distance * 0.42;
  final rightK = (rightStart - rightTangent).distance * 0.42;

  final leftControl1 = Offset(leftStart.dx + leftK, 0);
  final leftControl2 = leftTangent - leftDir * leftK;
  final rightControl1 = rightTangent + rightDir * rightK;
  final rightControl2 = Offset(rightStart.dx - rightK, 0);

  return Path()
    ..moveTo(0, _barCornerRadius)
    ..arcToPoint(
      Offset(_barCornerRadius, 0),
      radius: const Radius.circular(_barCornerRadius),
    )
    ..lineTo(leftStart.dx, 0)
    ..cubicTo(
      leftControl1.dx,
      leftControl1.dy,
      leftControl2.dx,
      leftControl2.dy,
      leftTangent.dx,
      leftTangent.dy,
    )
    ..arcTo(
      Rect.fromCircle(center: notchCenter, radius: notchRadius),
      leftNotchAngle,
      rightNotchAngle - leftNotchAngle,
      false,
    )
    ..cubicTo(
      rightControl1.dx,
      rightControl1.dy,
      rightControl2.dx,
      rightControl2.dy,
      rightStart.dx,
      rightStart.dy,
    )
    ..lineTo(size.width - _barCornerRadius, 0)
    ..arcToPoint(
      Offset(size.width, _barCornerRadius),
      radius: const Radius.circular(_barCornerRadius),
    )
    ..lineTo(size.width, size.height - _barCornerRadius)
    ..arcToPoint(
      Offset(size.width - _barCornerRadius, size.height),
      radius: const Radius.circular(_barCornerRadius),
    )
    ..lineTo(_barCornerRadius, size.height)
    ..arcToPoint(
      Offset(0, size.height - _barCornerRadius),
      radius: const Radius.circular(_barCornerRadius),
    )
    ..close();
}

class _NavBarClipper extends CustomClipper<Path> {
  final double notchRadius;
  final double notchCenterY;
  final double notchCenterX;

  const _NavBarClipper({
    required this.notchRadius,
    required this.notchCenterY,
    required this.notchCenterX,
  });

  @override
  Path getClip(Size size) {
    return _buildNavBarPath(
      size,
      notchRadius: notchRadius,
      notchCenterY: notchCenterY,
      notchCenterX: notchCenterX,
    );
  }

  @override
  bool shouldReclip(covariant _NavBarClipper oldClipper) {
    return oldClipper.notchRadius != notchRadius ||
        oldClipper.notchCenterY != notchCenterY ||
        oldClipper.notchCenterX != notchCenterX;
  }
}

class _NavBarBorderPainter extends CustomPainter {
  final double notchRadius;
  final double notchCenterY;
  final double notchCenterX;

  const _NavBarBorderPainter({
    required this.notchRadius,
    required this.notchCenterY,
    required this.notchCenterX,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildNavBarPath(
      size,
      notchRadius: notchRadius,
      notchCenterY: notchCenterY,
      notchCenterX: notchCenterX,
    );
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x4D9FB6CE), Color(0x267A8EA3), Color(0x4D7A8EA3)],
        stops: [0, 0.55, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NavBarBorderPainter oldDelegate) {
    return oldDelegate.notchRadius != notchRadius ||
        oldDelegate.notchCenterY != notchCenterY ||
        oldDelegate.notchCenterX != notchCenterX;
  }
}
