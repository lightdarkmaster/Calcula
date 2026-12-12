import 'package:flutter/material.dart';

class AppPalette {
  // Dark
  static const Color darkBackground = Color(0xFF080B18);
  static const Color darkBackgroundSecondary = Color(0xFF11182B);
  static const Color darkSurface = Color(0x1AFFFFFF);
  static const Color darkSurfaceStrong = Color(0x2BFFFFFF);
  static const Color darkBorder = Color(0x22FFFFFF);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFA5AEC2);

  static const Color electricBlue = Color(0xFF638CFF);
  static const Color purple = Color(0xFFA477FF);
  static const Color cyan = Color(0xFF55D6FF);
  static const Color pinkGlow = Color(0xFFFF7AD9);
  static const Color error = Color(0xFFFF6B81);
  static const Color success = Color(0xFF5BE4A8);

  // Light
  static const Color lightBackground = Color(0xFFF2F5FC);
  static const Color lightBackgroundSecondary = Color(0xFFE8ECF8);
  static const Color lightSurface = Color(0x99FFFFFF);
  static const Color lightSurfaceStrong = Color(0xD9FFFFFF);
  static const Color lightBorder = Color(0x33202A44);
  static const Color lightTextPrimary = Color(0xFF17213A);
  static const Color lightTextSecondary = Color(0xFF7D879D);
  static const Color lightPrimary = Color(0xFF5578E8);
  static const Color lightSecondary = Color(0xFF9775E8);

  static const LinearGradient darkAmbientGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A1024), Color(0xFF121A33), Color(0xFF0A0D1A)],
  );

  static const LinearGradient lightAmbientGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF6F8FF), Color(0xFFECEFFE), Color(0xFFF7F3FF)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlue, purple],
  );

  static const LinearGradient accentGradientSoft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7A9CFF), Color(0xFFB08CFF)],
  );
}
