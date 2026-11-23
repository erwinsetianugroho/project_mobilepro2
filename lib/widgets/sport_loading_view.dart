import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';

class SportLoadingView extends StatefulWidget {
  final List<String> messages;
  final IconData icon;

  const SportLoadingView({
    super.key,
    this.messages = const [
      'Menyiapkan lapangan…',
      'Memuat jadwal…',
      'Menyiapkan dashboard…',
      'Hampir siap…',
    ],
    this.icon = Icons.sports_soccer_rounded,
  });

  @override
  State<SportLoadingView> createState() => _SportLoadingViewState();
}

class _SportLoadingViewState extends State<SportLoadingView>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _entranceController;
  late final Animation<double> _entrance;
  Timer? _messageTimer;
  int _messageIndex = 0;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _entrance = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );

    _messageTimer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
      if (!mounted || widget.messages.length <= 1) return;
      setState(() {
        _messageIndex = (_messageIndex + 1) % widget.messages.length;
      });
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _pulseController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF06101E),
              Color(0xFF0A192F),
              Color(0xFF071426),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -130,
              right: -90,
              child: IgnorePointer(
                child: _Glow(
                  color: AppTheme.cyanAccent.withOpacity(0.22),
                  size: 340,
                ),
              ),
            ),
            Positioned(
              bottom: -150,
              left: -110,
              child: IgnorePointer(
                child: _Glow(
                  color: AppTheme.primaryBlue.withOpacity(0.20),
                  size: 360,
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 28,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildLogo(),
                            const SizedBox(height: 28),
                            _buildTitle(),
                            const SizedBox(height: 10),
                            _buildBar(),
                            const SizedBox(height: 20),
                            _buildStatusText(),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return SizedBox(
      width: 220,
      height: 220,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              for (var i = 0; i < 3; i++) _buildPulseRing(i),
              child!,
            ],
          );
        },
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.72, end: 1).animate(_entrance),
          child: FadeTransition(
            opacity: _entrance,
            child: Container(
              width: 106,
              height: 106,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0A192F), Color(0xFF0D6EFD)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.cyanAccent.withOpacity(0.45),
                    blurRadius: 36,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(widget.icon, size: 54, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPulseRing(int index) {
    const ringCount = 3;
    final phase = (_pulseController.value + index / ringCount) % 1.0;
    final size = 106 + 118 * phase;
    final opacity = (1 - phase) * 0.48;
    final color = Color.lerp(
      AppTheme.cyanAccent,
      AppTheme.primaryBlue,
      phase,
    )!.withOpacity(opacity);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
    );
  }

  Widget _buildTitle() {
    return FadeTransition(
      opacity: _entrance,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(_entrance),
        child: Column(
          children: [
            const Text(
              'UBSI TEGAL SPORT',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Aplikasi Sewa Lapangan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.white.withOpacity(0.62),
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar() {
    return SizedBox(
      width: 190,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: SizedBox(
          height: 6,
          child: Stack(
            children: [
              Container(color: Colors.white.withOpacity(0.10)),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final t = _pulseController.value;
                  return Align(
                    alignment: Alignment(-1.6 + 3.2 * t, 0),
                    child: FractionallySizedBox(
                      widthFactor: 0.42,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          gradient: const LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppTheme.cyanAccent,
                              Color(0xFF0D6EFD),
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.cyanAccent.withOpacity(0.6),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildStatusText() {
    return SizedBox(
      height: 24,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 340),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.5),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: Text(
          widget.messages[_messageIndex],
          key: ValueKey<int>(_messageIndex),
          style: TextStyle(
            color: Colors.white.withOpacity(0.72),
            fontSize: 13,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;

  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}
