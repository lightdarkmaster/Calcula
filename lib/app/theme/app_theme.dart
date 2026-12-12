import 'package:flutter/material.dart';
import 'color_palette.dart';
import 'typography.dart';

class AppTheme {
  static ThemeData dark({
    Color accent = AppPalette.electricBlue,
    String fontFamily = 'Inter',
    double fontScale = 1.0,
    bool highContrast = false,
  }) {
    final colorScheme = ColorScheme.dark(
      primary: accent,
      secondary: AppPalette.purple,
      surface: AppPalette.darkBackgroundSecondary,
      error: AppPalette.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: highContrast ? Colors.white : AppPalette.darkTextPrimary,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppPalette.darkBackground,
      textTheme: AppTypography.build(brightness: Brightness.dark, fontFamily: fontFamily, scale: fontScale),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerColor: AppPalette.darkBorder,
      iconTheme: const IconThemeData(color: AppPalette.darkTextPrimary),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return AppPalette.darkTextSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent.withValues(alpha: 0.7);
          return Colors.white.withValues(alpha: 0.12);
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1A223A),
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 14 * fontScale),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF141B30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent),
    );
  }

  static ThemeData light({
    Color accent = AppPalette.lightPrimary,
    String fontFamily = 'Inter',
    double fontScale = 1.0,
    bool highContrast = false,
  }) {
    final colorScheme = ColorScheme.light(
      primary: accent,
      secondary: AppPalette.lightSecondary,
      surface: Colors.white,
      error: AppPalette.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: highContrast ? const Color(0xFF0D1424) : AppPalette.lightTextPrimary,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppPalette.lightBackground,
      textTheme: AppTypography.build(brightness: Brightness.light, fontFamily: fontFamily, scale: fontScale),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerColor: AppPalette.lightBorder,
      iconTheme: const IconThemeData(color: AppPalette.lightTextPrimary),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return const Color(0xFF94A0BA);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent.withValues(alpha: 0.6);
          return Colors.black.withValues(alpha: 0.10);
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1E2A44),
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 14 * fontScale),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent),
    );
  }
}
