import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ubsi_sport/models/profile_model.dart';
import 'package:ubsi_sport/views/events/events_screen.dart';
import 'package:ubsi_sport/views/history/my_bookings_screen.dart';
import 'package:ubsi_sport/views/home/home_screen.dart';
import 'package:ubsi_sport/views/profile/profile_screen.dart';

const double _navBarHeight = 66;
const double _barCornerRadius = _navBarHeight / 2;
const double _notchFilletRadius = 12;

class MainNavigation extends StatefulWidget {
  final ProfileModel profile;
  final int initialIndex;

  const MainNavigation({
    super.key,
    required this.profile,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _NavTheme {
  final Color accent;
  final Color accentDark;
  final Color onAccent;
  final Color barTop;
  final Color barMiddle;
  final Color barBottom;
  final Color glow;
  final Color inactive;
  final Color shadow;
  final Color borderTop;
  final Color borderMid;
  final Color borderBottom;

  const _NavTheme({
    required this.accent,
    required this.accentDark,
    required this.onAccent,
    required this.barTop,
    required this.barMiddle,
    required this.barBottom,
    required this.glow,
    required this.inactive,
    required this.shadow,
    required this.borderTop,
    required this.borderMid,
    required this.borderBottom,
  });
}

class _MainNavigationState extends State<MainNavigation>
    with SingleTickerProviderStateMixin {
  static const double _containerHeight = 104;

  static const double _notchRadius = 33;
  static const double _cardCenterY = -4;
  static const double _cardDiameter = 42;
  static const double _cardRadius = _cardDiameter / 2;
  static const double _activeIconSize = 23;

  static const List<IconData> _navIcons = [
    Icons.home_rounded,
    Icons.receipt_long_rounded,
    Icons.emoji_events_rounded,
    Icons.person_rounded,
  ];

  static const _NavTheme _liquidGlassTheme = _NavTheme(
    accent: Color(0xD90B5ED7),
    accentDark: Color(0xCC00B4DB),
    onAccent: Color(0xFFFFFFFF),
    barTop: Color(0x5CEBF4FF),
    barMiddle: Color(0x2EEAF4FF),
    barBottom: Color(0x4DD6E8FA),
    glow: Color(0x99FFFFFF),
    inactive: Color(0xD90B5ED7),
    shadow: Color(0xFF0B5ED7),
    borderTop: Color(0xF2FFFFFF),
    borderMid: Color(0x8CFFFFFF),
    borderBottom: Color(0xBFADD2F7),
  );

  int _currentIndex = 0;

  late final AnimationController _notchController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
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

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = index);
    _notchController.animateTo(
      index.toDouble(),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(profile: widget.profile, onProfileTap: () => _selectTab(3)),
      MyBookingsScreen(profile: widget.profile),
      const EventsScreen(),
      ProfileScreen(profile: widget.profile),
    ];

    return Scaffold(
      extendBody: true,
      body: screens[_currentIndex],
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
                  final notchValue = _notchController.value
                      .clamp(0.0, 3.0)
                      .toDouble();
                  const theme = _liquidGlassTheme;
                  final notchX = centerFor(notchValue);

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
                              child: CustomPaint(
                                painter: _NavBarShadowPainter(
                                  notchRadius: _notchRadius,
                                  notchCenterY: _cardCenterY,
                                  notchCenterX: notchX,
                                  shadowColor: theme.shadow,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: ClipPath(
                                clipper: _NavBarClipper(
                                  notchRadius: _notchRadius,
                                  notchCenterY: _cardCenterY,
                                  notchCenterX: notchX,
                                ),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 18,
                                    sigmaY: 18,
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              theme.barTop,
                                              theme.barMiddle,
                                              theme.barBottom,
                                            ],
                                            stops: [0, 0.5, 1],
                                          ),
                                        ),
                                      ),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: RadialGradient(
                                            center: Alignment(-0.25, -1.05),
                                            radius: 1.05,
                                            colors: [
                                              theme.glow,
                                              theme.glow.withValues(alpha: 0),
                                            ],
                                          ),
                                        ),
                                      ),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              const Color(0x00FFFFFF),
                                              const Color(0x00FFFFFF),
                                              theme.shadow.withValues(
                                                alpha: 0.14,
                                              ),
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
                                  borderTop: theme.borderTop,
                                  borderMid: theme.borderMid,
                                  borderBottom: theme.borderBottom,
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
                                      Expanded(child: _buildNavItem(i, theme)),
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
                        child: IgnorePointer(child: _buildFloatingIcon(theme)),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingIcon(_NavTheme theme) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: theme.shadow.withValues(alpha: 0.30),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
          const BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.accent, theme.accentDark],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.72),
                width: 1.4,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(-0.4, -0.7),
                      radius: 0.95,
                      colors: [Color(0x8CFFFFFF), Color(0x00FFFFFF)],
                    ),
                  ),
                ),
                Center(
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
                      color: theme.onAccent,
                      size: _activeIconSize,
                      shadows: const [
                        Shadow(
                          color: Color(0x40000000),
                          blurRadius: 6,
                          offset: Offset(0, 1),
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
    );
  }

  Widget _buildNavItem(int index, _NavTheme theme) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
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
              child: Icon(_navIcons[index], size: 26, color: theme.inactive),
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

class _NavBarShadowPainter extends CustomPainter {
  final double notchRadius;
  final double notchCenterY;
  final double notchCenterX;
  final Color shadowColor;

  const _NavBarShadowPainter({
    required this.notchRadius,
    required this.notchCenterY,
    required this.notchCenterX,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildNavBarPath(
      size,
      notchRadius: notchRadius,
      notchCenterY: notchCenterY,
      notchCenterX: notchCenterX,
    );
    final tightShadow = Paint()
      ..color = shadowColor.withOpacity(0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final softShadow = Paint()
      ..color = shadowColor.withOpacity(0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(path, tightShadow);
    canvas.restore();
    canvas.save();
    canvas.translate(0, 8);
    canvas.drawPath(path, softShadow);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NavBarShadowPainter oldDelegate) {
    return oldDelegate.notchRadius != notchRadius ||
        oldDelegate.notchCenterY != notchCenterY ||
        oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.shadowColor != shadowColor;
  }
}

class _NavBarBorderPainter extends CustomPainter {
  final double notchRadius;
  final double notchCenterY;
  final double notchCenterX;
  final Color borderTop;
  final Color borderMid;
  final Color borderBottom;

  const _NavBarBorderPainter({
    required this.notchRadius,
    required this.notchCenterY,
    required this.notchCenterX,
    required this.borderTop,
    required this.borderMid,
    required this.borderBottom,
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
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [borderTop, borderMid, borderBottom],
        stops: const [0, 0.55, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NavBarBorderPainter oldDelegate) {
    return oldDelegate.notchRadius != notchRadius ||
        oldDelegate.notchCenterY != notchCenterY ||
        oldDelegate.notchCenterX != notchCenterX ||
        oldDelegate.borderTop != borderTop ||
        oldDelegate.borderMid != borderMid ||
        oldDelegate.borderBottom != borderBottom;
  }
}
