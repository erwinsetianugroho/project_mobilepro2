import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Primary Palette (matches reference UI: Deep Electric Blue & Neon Cyan)
  static const Color primaryBlue = Color(0xFF0D6EFD);
  static const Color darkBlue = Color(0xFF0A192F);
  static const Color deepBackground = Color(0xFF06101E);
  static const Color cyanAccent = Color(0xFF00D2FF);
  static const Color surfaceBlue = Color(0xFF132A4A);
  static const Color cardBg = Color(0xFFF6F8FA);

  // Dark mode palette
  static const Color darkScaffold = Color(0xFF000000);
  static const Color darkCard = Color(0xFF162B45);
  static const Color darkCardAlt = Color(0xFF11243B);
  static const Color darkBorder = Color(0xFF27486E);

  // Text Colors
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textLight = Colors.white;

  // Status colors
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusSuccess = Color(0xFF10B981);
  static const Color statusDanger = Color(0xFFEF4444);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color pageBg(BuildContext context) =>
      isDark(context) ? darkScaffold : const Color(0xFFEEF3FA);

  static Color cardSurface(BuildContext context) =>
      isDark(context) ? darkCard : Colors.white;

  static Color cardSurfaceAlt(BuildContext context) =>
      isDark(context) ? darkCardAlt : const Color(0xFFF8FAFC);

  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : const Color(0xFFE2EAF4);

  static Color mutedBorder(BuildContext context) =>
      isDark(context) ? const Color(0xFF2D4F75) : const Color(0xFFDCE5F2);

  static Color titleText(BuildContext context) =>
      isDark(context) ? const Color(0xFFF4F8FF) : textDark;

  static Color bodyText(BuildContext context) =>
      isDark(context) ? const Color(0xFFD9E8FA) : const Color(0xFF475569);

  static Color subtleText(BuildContext context) =>
      isDark(context) ? const Color(0xFFAEC4DD) : textMuted;

  static Color iconMuted(BuildContext context) =>
      isDark(context) ? const Color(0xFFAEC4DD) : const Color(0xFF64748B);

  static Color inputFill(BuildContext context) =>
      isDark(context) ? const Color(0xFF1A3558) : const Color(0xFFF8FAFC);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0958D9), Color(0xFF1677FF), Color(0xFF4096FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xCC0E2A47), Color(0x990A1E35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get theme => lightTheme;

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.light,
      primary: primaryBlue,
      secondary: cyanAccent,
      surface: Colors.white,
      onSurface: textDark,
      error: statusDanger,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      primaryColor: primaryBlue,
      colorScheme: colorScheme,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData(brightness: Brightness.light).textTheme,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textDark,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE2EAF4)),
        ),
      ),
      dividerColor: const Color(0xFFDCE5F2),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      listTileTheme: const ListTileThemeData(iconColor: Color(0xFF475569)),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : const Color(0xFFCBD5E1),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryBlue
              : const Color(0xFFE2E8F0),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.dark,
      primary: const Color(0xFF5EA2FF),
      secondary: cyanAccent,
      surface: darkCard,
      onSurface: const Color(0xFFEAF2FF),
      error: const Color(0xFFF87171),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkScaffold,
      primaryColor: primaryBlue,
      colorScheme: colorScheme,
      textTheme:
          GoogleFonts.plusJakartaSansTextTheme(
            ThemeData(brightness: Brightness.dark).textTheme,
          ).apply(
            bodyColor: const Color(0xFFE6EEF8),
            displayColor: const Color(0xFFF8FAFC),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Color(0xFFF8FAFC),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      dividerColor: const Color(0xFF2D4F75),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      listTileTheme: const ListTileThemeData(iconColor: Color(0xFFD7E6F7)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCardAlt,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : const Color(0xFF94A3B8),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primaryBlue
              : const Color(0xFF334155),
        ),
      ),
    );
  }
}
