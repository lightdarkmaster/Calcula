import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_palette.dart';

class AppTypography {
  static TextTheme build({
    required Brightness brightness,
    String fontFamily = 'Inter',
    double scale = 1.0,
  }) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    final themed = GoogleFonts.getTextTheme(fontFamily, base);
    final primary = isDark ? AppPalette.darkTextPrimary : AppPalette.lightTextPrimary;
    final secondary = isDark ? AppPalette.darkTextSecondary : AppPalette.lightTextSecondary;

    TextStyle? s(TextStyle? style, double size, FontWeight weight, Color color, {double? height, double? letterSpacing}) {
      return (style ?? const TextStyle()).copyWith(
        fontSize: size * scale,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }

    return themed.copyWith(
      displayLarge: s(themed.displayLarge, 56, FontWeight.w600, primary, height: 1.1),
      displayMedium: s(themed.displayMedium, 44, FontWeight.w600, primary, height: 1.15),
      headlineMedium: s(themed.headlineMedium, 28, FontWeight.w600, primary),
      titleLarge: s(themed.titleLarge, 20, FontWeight.w600, primary),
      titleMedium: s(themed.titleMedium, 16, FontWeight.w600, primary),
      bodyLarge: s(themed.bodyLarge, 16, FontWeight.w400, primary),
      bodyMedium: s(themed.bodyMedium, 14, FontWeight.w400, secondary),
      labelLarge: s(themed.labelLarge, 14, FontWeight.w600, primary),
      labelMedium: s(themed.labelMedium, 12, FontWeight.w500, secondary),
    );
  }

  // Backward compat
  static TextTheme get darkTextTheme => build(brightness: Brightness.dark);
  static TextTheme get lightTextTheme => build(brightness: Brightness.light);
}
