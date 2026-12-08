import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ubsi_sport/core/theme/app_theme.dart';
import 'package:ubsi_sport/views/auth/login_loading_screen.dart';
import 'package:ubsi_sport/views/auth/register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? notice;

  const LoginScreen({super.key, this.notice});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _animationController;
  late final Animation<double> _logoAnimation;
  late final Animation<double> _titleAnimation;
  late final Animation<double> _cardAnimation;
  late final Animation<double> _footerAnimation;

  late final AnimationController _shakeController;
  late final Animation<double> _shakeOffset;

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
      animationBehavior: AnimationBehavior.preserve,
    );

    Animation<double> buildAnimation(double begin, double end) {
      return CurvedAnimation(
        parent: _animationController,
        curve: Interval(begin, end, curve: Curves.easeOutCubic),
      );
    }

    _logoAnimation = buildAnimation(0.0, 0.35);
    _titleAnimation = buildAnimation(0.08, 0.45);
    _cardAnimation = buildAnimation(0.2, 0.75);
    _footerAnimation = buildAnimation(0.4, 0.95);

    _animationController.forward();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );

    if (widget.notice != null && widget.notice!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _hasError = true;
          _errorMessage = widget.notice;
        });
      });
    }

    _shakeOffset = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween(begin: 0, end: -14), weight: 1),
        TweenSequenceItem(tween: Tween(begin: -14, end: 14), weight: 2),
        TweenSequenceItem(tween: Tween(begin: 14, end: -10), weight: 2),
        TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
        TweenSequenceItem(tween: Tween(begin: 10, end: -6), weight: 2),
        TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
        TweenSequenceItem(tween: Tween(begin: 6, end: 0), weight: 1),
      ],
    ).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animationController.dispose();
    _shakeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _riseUp({
    required Animation<double> animation,
    required Widget child,
    double offset = 32,
    double scaleFrom = 1.0,
  }) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final value = animation.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, offset * (1 - value)),
            child: Transform.scale(
              scale: scaleFrom + (1 - scaleFrom) * value,
              child: child,
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    final message = await Navigator.of(context).push<String>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) =>
            LoginLoadingScreen(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (message != null) {
      _showLoginError(message);
    }
  }

  void _showLoginError(String message) {
    setState(() {
      _hasError = true;
      _errorMessage = message;
    });
    _shakeController.forward(from: 0);
  }

  InputDecoration _buildGlassInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final baseBorderSide = BorderSide(
      color: Colors.white.withValues(alpha: 0.30),
    );
    final focusedBorderSide = BorderSide(
      color: Colors.white.withValues(alpha: 0.85),
      width: 1.5,
    );
    const errorBorderSide = BorderSide(
      color: Color(0xFFFCA5A5),
      width: 1.2,
    );
    const focusedErrorBorderSide = BorderSide(
      color: Color(0xFFF87171),
      width: 1.5,
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
      ),
      errorStyle: const TextStyle(
        color: Color(0xFFFEE2E2),
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(
        prefixIcon,
        color: Colors.white,
        size: 20,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.34),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: baseBorderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: focusedBorderSide,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: errorBorderSide,
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: focusedErrorBorderSide,
      ),
    );
  }

  Widget _buildLiquidGlassLoginButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.14),
            blurRadius: 12,
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: CustomPaint(
          foregroundPainter: const _LiquidGlassBorderPainter(
            radius: 26,
            strokeWidth: 1.25,
            topLeftAlpha: 0.85,
            bottomRightAlpha: 0.55,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.36),
                  Colors.white.withValues(alpha: 0.16),
                  Colors.white.withValues(alpha: 0.24),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                overlayColor: Colors.white.withValues(alpha: 0.18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'Masuk Sekarang',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.4,
                        shadows: [
                          Shadow(
                            color: Color(0x4D000000),
                            blurRadius: 6,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        color: AppTheme.statusDanger.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.statusDanger.withOpacity(0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.statusDanger.withOpacity(0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.priority_high_rounded,
              color: AppTheme.statusDanger,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w600,
                shadows: [
                  Shadow(
                    color: Color(0x80000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() {
              _hasError = false;
              _errorMessage = null;
            }),
            child: Icon(
              Icons.close_rounded,
              color: const Color(0xFFB91C1C).withOpacity(0.7),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        body: Stack(
          children: [
            // Foto latar layar penuh + lapisan agar teks tetap terbaca
            Positioned.fill(child: _LoginBackground()),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo icon
                        _riseUp(
                          animation: _logoAnimation,
                          offset: 56,
                          scaleFrom: 0.9,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0A192F), Color(0xFF1B3554)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0A192F)
                                      .withOpacity(0.22),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.lock_person_rounded,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        _riseUp(
                          animation: _titleAnimation,
                          offset: 64,
                          scaleFrom: 0.95,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xB30A192F),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0x33FFFFFF),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text(
                                  'MASUK AKUN',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x99000000),
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Aplikasi Sewa Lapangan UBSI Tegal Sport',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFE2E8F0),
                                    fontSize: 13,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x99000000),
                                        blurRadius: 4,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Card
                        AnimatedBuilder(
                          animation: _shakeController,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(_shakeOffset.value, 0),
                              child: child,
                            );
                          },
                          child: _riseUp(
                            animation: _cardAnimation,
                            offset: 100,
                            scaleFrom: 0.9,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: _hasError
                                        ? AppTheme.statusDanger.withValues(
                                            alpha: 0.35,
                                          )
                                        : Colors.black.withValues(alpha: 0.22),
                                    blurRadius: _hasError ? 30 : 32,
                                    spreadRadius: _hasError ? 2 : 0,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 16,
                                    sigmaY: 16,
                                  ),
                                  child: CustomPaint(
                                    foregroundPainter:
                                        _LiquidGlassBorderPainter(
                                          radius: 28,
                                          strokeWidth: _hasError ? 1.6 : 1.25,
                                          hasError: _hasError,
                                        ),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(28),
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white.withValues(
                                              alpha: 0.16,
                                            ),
                                            Colors.white.withValues(
                                              alpha: 0.06,
                                            ),
                                            Colors.white.withValues(
                                              alpha: 0.12,
                                            ),
                                          ],
                                          stops: const [0.0, 0.5, 1.0],
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          // Kilau kaca (specular highlight)
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                    colors: [
                                                      Colors.white.withValues(
                                                        alpha: 0.22,
                                                      ),
                                                      Colors.transparent,
                                                      Colors.white.withValues(
                                                        alpha: 0.08,
                                                      ),
                                                    ],
                                                    stops: const [
                                                      0.0,
                                                      0.42,
                                                      1.0,
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(22),
                                            child: Column(
                                              children: [
                                                // Email
                                                TextFormField(
                                                  controller: _emailController,
                                                  cursorColor: AppTheme.darkBlue,
                                                  style: const TextStyle(
                                                    color: AppTheme.darkBlue,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  keyboardType: TextInputType
                                                      .emailAddress,
                                                  validator: (val) =>
                                                      val == null ||
                                                          !val.contains('@')
                                                      ? 'Email tidak valid'
                                                      : null,
                                                  decoration:
                                                      _buildGlassInputDecoration(
                                                        hintText: 'Email',
                                                        prefixIcon: Icons
                                                            .email_outlined,
                                                      ),
                                                ),
                                                const SizedBox(height: 16),

                                                // Password
                                                TextFormField(
                                                  controller:
                                                      _passwordController,
                                                  obscureText: _obscurePassword,
                                                  cursorColor: AppTheme.darkBlue,
                                                  style: const TextStyle(
                                                    color: AppTheme.darkBlue,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  validator: (val) =>
                                                      val == null || val.isEmpty
                                                      ? 'Password wajib diisi'
                                                      : null,
                                                  decoration:
                                                      _buildGlassInputDecoration(
                                                        hintText: 'Password',
                                                        prefixIcon:
                                                            Icons.lock_outline,
                                                        suffixIcon: IconButton(
                                                          icon: Icon(
                                                            _obscurePassword
                                                                ? Icons
                                                                      .visibility_off_outlined
                                                                : Icons
                                                                      .visibility_outlined,
                                                            color: Colors.white,
                                                            size: 19,
                                                          ),
                                                          onPressed: () => setState(
                                                            () =>
                                                                _obscurePassword =
                                                                    !_obscurePassword,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                                const SizedBox(height: 24),

                                                // Login Button (Liquid Glass)
                                                _buildLiquidGlassLoginButton(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.topCenter,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 320),
                            transitionBuilder: (child, animation) {
                              final offset = Tween<Offset>(
                                begin: const Offset(0, -0.4),
                                end: Offset.zero,
                              ).animate(animation);
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: offset,
                                  child: child,
                                ),
                              );
                            },
                            child: _hasError && _errorMessage != null
                                ? Padding(
                                    key: const ValueKey('login-error'),
                                    padding: const EdgeInsets.only(top: 14),
                                    child: _buildErrorBanner(_errorMessage!),
                                  )
                                : const SizedBox(
                                    key: ValueKey('login-no-error'),
                                    width: double.infinity,
                                    height: 0,
                                  ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Back to register
                        _riseUp(
                          animation: _footerAnimation,
                          offset: 56,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xB30A192F),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0x33FFFFFF),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Belum punya akun? ',
                                  style: TextStyle(
                                    color: Color(0xFFE2E8F0),
                                    fontSize: 13,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const RegisterScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Daftar di sini',
                                    style: TextStyle(
                                      color: Color(0xFF7DD3FC),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ==========================================================================
   ARSIP - Background login versi sebelumnya (lib/assets/images/login_bg.jpg)
   Kode ini sengaja tidak dihapus, hanya diarsipkan sebagai komentar blok.
   Cara pakai lagi: buka komentar blok ini, lalu hapus/ubah nama class
   _LoginBackground versi baru di bawah agar tidak dobel deklarasi.
   --------------------------------------------------------------------------
class _LoginBackground extends StatelessWidget {
  const _LoginBackground();

  static const String _assetPath = 'lib/assets/images/login_bg.jpg';

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
          child: Transform.scale(
            scale: 1.12,
            child: Image.asset(
              _assetPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _LoginGradientBackground(),
            ),
          ),
        ),
        // Lapisan tipis agar teks dan kartu kaca tetap jelas di atas foto
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFEAF4FF).withOpacity(0.78),
                Colors.white.withOpacity(0.70),
                const Color(0xFFE8F1FF).withOpacity(0.80),
              ],
            ),
          ),
        ),
        // Soft glow di belakang kartu kaca
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.3, -0.1),
              radius: 1.1,
              colors: [const Color(0x2E00D2FF), Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }
}
   ========================================================================== */

/* ==========================================================================
   ARSIP - Versi background foto yang diburamkan dan ditutup scrim putih tebal.
   Disimpan agar bisa dipakai lagi; cara pakai: buka komentar blok ini dan
   ubah nama class-nya supaya tidak bentrok dengan _LoginBackground aktif.
   --------------------------------------------------------------------------
class _LoginBackgroundBlurred extends StatelessWidget {
  const _LoginBackgroundBlurred();

  static const String _assetPath = 'lib/assets/images/Field (8).jpg';

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
          child: Transform.scale(
            scale: 1.12,
            child: Image.asset(
              _assetPath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _LoginGradientBackground(),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFEAF4FF).withOpacity(0.78),
                Colors.white.withOpacity(0.70),
                const Color(0xFFE8F1FF).withOpacity(0.80),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.3, -0.1),
              radius: 1.1,
              colors: [const Color(0x2E00D2FF), Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }
}
   ========================================================================== */

class _LoginBackground extends StatelessWidget {
  const _LoginBackground();

  static const String _assetPath = 'lib/assets/images/Field (5).jpg';

  // Titik fokus horizontal foto: 0 = tengah, 1 = tepi kanan.
  static const Alignment _imageAlignment = Alignment(0.45, 0);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Gambar lapangan ditampilkan jelas sebagai background utama.
        Positioned.fill(
          child: Image.asset(
            _assetPath,
            fit: BoxFit.cover,
            alignment: _imageAlignment,
            errorBuilder: (_, _, _) => const _LoginGradientBackground(),
          ),
        ),
        // Scrim ringan: menjaga teks terbaca tanpa menutupi foto lapangan.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0.22),
                  Colors.white.withOpacity(0.04),
                  Colors.black.withOpacity(0.18),
                ],
                stops: const [0.0, 0.42, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tampilan cadangan jika file gambar latar tidak ditemukan.
class _LoginGradientBackground extends StatelessWidget {
  const _LoginGradientBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEAF4FF), Colors.white, Color(0xFFE8F1FF)],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.3, -0.1),
              radius: 1.1,
              colors: [Color(0x2E00D2FF), Colors.transparent],
            ),
          ),
        ),
        Positioned(
          top: -100,
          left: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0D6EFD).withOpacity(0.16),
            ),
          ),
        ),
        Positioned(
          top: 130,
          right: -110,
          child: Container(
            width: 330,
            height: 330,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00D2FF).withOpacity(0.28),
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: -130,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF6366F1).withOpacity(0.16),
            ),
          ),
        ),
        Positioned(
          bottom: -120,
          right: -100,
          child: Container(
            width: 340,
            height: 340,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF3B82F6).withOpacity(0.18),
            ),
          ),
        ),
      ],
    );
  }
}

/// Melukis tepi gradien specular (efek refraksi tepi liquid glass).
class _LiquidGlassBorderPainter extends CustomPainter {
  final double radius;
  final double strokeWidth;
  final bool hasError;
  final double topLeftAlpha;
  final double bottomRightAlpha;

  const _LiquidGlassBorderPainter({
    required this.radius,
    this.strokeWidth = 1.25,
    this.hasError = false,
    this.topLeftAlpha = 0.72,
    this.bottomRightAlpha = 0.45,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(radius),
    );

    final colors = hasError
        ? [
            AppTheme.statusDanger.withValues(alpha: 0.85),
            AppTheme.statusDanger.withValues(alpha: 0.45),
            AppTheme.statusDanger.withValues(alpha: 0.75),
          ]
        : [
            Colors.white.withValues(alpha: topLeftAlpha),
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: bottomRightAlpha),
          ];

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBorderPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.hasError != hasError ||
        oldDelegate.topLeftAlpha != topLeftAlpha ||
        oldDelegate.bottomRightAlpha != bottomRightAlpha;
  }
}
