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

class _MainNavigationState extends State<MainNavigation>
    with SingleTickerProviderStateMixin {
  static const _accent = Color(0xFF3A86FF);
  static const _accentDark = Color(0xFF3A86FF);
  static const _inactive = Color(0xFF5B7296);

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
                              child: CustomPaint(
                                painter: _NavBarShadowPainter(
                                  notchRadius: _notchRadius,
                                  notchCenterY: _cardCenterY,
                                  notchCenterX: notchX,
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
                                              Color(0x54FFFFFF),
                                              Color(0x4DC2D8F2),
                                              Color(0x59A9C7E8),
                                            ],
                                            stops: [0, 0.5, 1],
                                          ),
                                        ),
                                      ),
                                      const DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: RadialGradient(
                                            center: Alignment(-0.25, -1.05),
                                            radius: 1.05,
                                            colors: [
                                              Color(0xA6FFFFFF),
                                              Color(0x00FFFFFF),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color(0x00FFFFFF),
                                              Color(0x00FFFFFF),
                                              Color(0x332B6CB0),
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
                        child: IgnorePointer(child: _buildFloatingIcon()),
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

  Widget _buildFloatingIcon() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_accent, _accentDark],
        ),
        border: Border.all(color: const Color(0x99FFFFFF), width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D3A86FF),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 9),
          ),
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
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
                color: Colors.white,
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
    );
  }

  Widget _buildNavItem(int index) {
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
              child: Icon(_navIcons[index], size: 26, color: _inactive),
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

  const _NavBarShadowPainter({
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
    final tightShadow = Paint()
      ..color = const Color(0x1F2B6CB0)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final softShadow = Paint()
      ..color = const Color(0x1A2B6CB0)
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
        oldDelegate.notchCenterX != notchCenterX;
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
        colors: [Color(0xFFFFFFFF), Color(0x8CFFFFFF), Color(0xE6A9C2DF)],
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
