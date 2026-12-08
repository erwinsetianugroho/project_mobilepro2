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

  static const List<String> _navLabels = [
    'Beranda',
    'Pesanan',
    'Turnamen',
    'Profil',
  ];

  // Satu tema biru soft, selaras dengan kombinasi warna halaman beranda.
  static const _NavTheme _theme = _NavTheme(
    accent: Color(0xD900D2FF),
    accentDark: Color(0xE60D6EFD),
    onAccent: Color(0xFFFFFFFF),
    barTop: Color(0x700D3C6E),
    barMiddle: Color(0x4D0E2544),
    barBottom: Color(0x66061326),
    glow: Color(0x6600D2FF),
    inactive: Color(0xFFEDF6FF),
    shadow: Color(0xFF061326),
    borderTop: Color(0xE6BFE8FF),
    borderMid: Color(0x6696D9FF),
    borderBottom: Color(0x9900D2FF),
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
                  const theme = _theme;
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
                                    sigmaX: 12,
                                    sigmaY: 12,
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
    return CustomPaint(
      painter: _FloatingGlassShadowPainter(shadowColor: theme.accent),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: CustomPaint(
            foregroundPainter: _FloatingGlassBorderPainter(
              borderTop: theme.borderTop,
              borderMid: theme.borderMid,
              borderBottom: theme.borderBottom,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.accent,
                    theme.accent.withValues(alpha: 0.58),
                    theme.accentDark,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: Alignment(-0.5, -0.75),
                        radius: 0.78,
                        colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0x00FFFFFF),
                          const Color(0x00FFFFFF),
                          theme.shadow.withValues(alpha: 0.06),
                        ],
                        stops: const [0.0, 0.65, 1.0],
                      ),
                    ),
                  ),
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Icon(
                        _navIcons[_currentIndex],
                        key: ValueKey(_currentIndex),
                        color: theme.onAccent,
                        size: _activeIconSize,
                        shadows: const [
                          Shadow(
                            color: Color(0x80040D1A),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 26,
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
                      child: Icon(
                        _navIcons[index],
                        size: 24,
                        color: theme.inactive,
                        shadows: const [
                          Shadow(
                            color: Color(0x73040D1A),
                            blurRadius: 5,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _navLabels[index],
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9.0,
                      height: 1.1,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w700,
                      color: isSelected
                          ? const Color(0xFF7DD3FC)
                          : theme.inactive.withValues(alpha: 0.92),
                      letterSpacing: 0.1,
                      shadows: const [
                        Shadow(
                          color: Color(0x99040D1A),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
    final outerClip = Path()
      ..addRect((Offset.zero & size).inflate(48))
      ..addPath(path, Offset.zero)
      ..fillType = PathFillType.evenOdd;
    final tightShadow = Paint()
      ..color = shadowColor.withOpacity(0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final softShadow = Paint()
      ..color = shadowColor.withOpacity(0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);
    canvas.save();
    canvas.clipPath(outerClip);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(path, tightShadow);
    canvas.restore();
    canvas.save();
    canvas.translate(0, 8);
    canvas.drawPath(path, softShadow);
    canvas.restore();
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
    final rect = Offset.zero & size;
    final innerHighlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [borderTop, borderMid, borderBottom],
        stops: const [0, 0.55, 1],
      ).createShader(rect);
    canvas.save();
    canvas.clipPath(path);
    canvas.drawPath(path, innerHighlightPaint);
    canvas.restore();

    final outerRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x80061326), Color(0x591E3A5F), Color(0x8C061326)],
        stops: [0, 0.55, 1],
      ).createShader(rect);
    canvas.drawPath(path, outerRimPaint);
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

class _FloatingGlassBorderPainter extends CustomPainter {
  final Color borderTop;
  final Color borderMid;
  final Color borderBottom;

  const _FloatingGlassBorderPainter({
    required this.borderTop,
    required this.borderMid,
    required this.borderBottom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circlePath = Path()..addOval(rect);

    final innerHighlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [borderTop, borderMid, borderBottom],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.save();
    canvas.clipPath(circlePath);
    canvas.drawCircle(rect.center, size.shortestSide / 2, innerHighlightPaint);
    canvas.restore();

    const outerStroke = 1.4;
    final outerRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerStroke
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x80061326), Color(0x591E3A5F), Color(0x8C061326)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawCircle(
      rect.center,
      (size.shortestSide - outerStroke) / 2,
      outerRimPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _FloatingGlassBorderPainter oldDelegate) {
    return oldDelegate.borderTop != borderTop ||
        oldDelegate.borderMid != borderMid ||
        oldDelegate.borderBottom != borderBottom;
  }
}

class _FloatingGlassShadowPainter extends CustomPainter {
  final Color shadowColor;

  const _FloatingGlassShadowPainter({required this.shadowColor});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circlePath = Path()..addOval(rect);
    final outerClip = Path()
      ..addRect(rect.inflate(40))
      ..addOval(rect)
      ..fillType = PathFillType.evenOdd;

    final ambientShadow = Paint()
      ..color = const Color(0x14000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final softShadow = Paint()
      ..color = shadowColor.withValues(alpha: 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    canvas.save();
    canvas.clipPath(outerClip);
    canvas.save();
    canvas.translate(0, 6);
    canvas.drawPath(circlePath, softShadow);
    canvas.restore();
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(circlePath, ambientShadow);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FloatingGlassShadowPainter oldDelegate) {
    return oldDelegate.shadowColor != shadowColor;
  }
}
