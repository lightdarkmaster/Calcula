import 'package:flutter/material.dart';

enum AngleMode { deg, rad }

enum CalculatorMode { standard, scientific }

enum ButtonStyleType { glass, solid, gradient, outlined, minimal }

enum HapticStrength { light, medium, strong }

class AppSettingsData {
  final ThemeMode themeMode;
  final Color accentColor;
  final int decimalPrecision;
  final CalculatorMode defaultMode;
  final AngleMode angleMode;
  final bool useThousandsSeparator;
  final bool hapticFeedback;
  final bool soundFeedback;
  final bool animationsEnabled;
  final bool autoSaveHistory;
  final bool scientificNotation;
  final String backgroundGradient;

  // New personalization
  final String activeThemePreset;
  final String fontFamily;
  final String displayFontFamily;
  final double fontScale;
  final double buttonRadius;
  final double buttonSpacing;
  final ButtonStyleType buttonStyle;
  final double glassBlur;
  final double glassOpacity;
  final bool highContrast;
  final bool reducedMotion;
  final bool largeLabels;
  final HapticStrength hapticStrength;
  final bool showHistoryTimestamps;
  final bool compactHistory;
  final String soundProfile;

  const AppSettingsData({
    this.themeMode = ThemeMode.dark,
    this.accentColor = const Color(0xFF638CFF),
    this.decimalPrecision = 10,
    this.defaultMode = CalculatorMode.standard,
    this.angleMode = AngleMode.deg,
    this.useThousandsSeparator = true,
    this.hapticFeedback = true,
    this.soundFeedback = false,
    this.animationsEnabled = true,
    this.autoSaveHistory = true,
    this.scientificNotation = false,
    this.backgroundGradient = 'midnight',
    this.activeThemePreset = 'midnight_glass',
    this.fontFamily = 'Inter',
    this.displayFontFamily = 'Inter',
    this.fontScale = 1.0,
    this.buttonRadius = 22.0,
    this.buttonSpacing = 8.0,
    this.buttonStyle = ButtonStyleType.glass,
    this.glassBlur = 18.0,
    this.glassOpacity = 0.07,
    this.highContrast = false,
    this.reducedMotion = false,
    this.largeLabels = false,
    this.hapticStrength = HapticStrength.light,
    this.showHistoryTimestamps = true,
    this.compactHistory = false,
    this.soundProfile = 'soft',
  });

  AppSettingsData copyWith({
    ThemeMode? themeMode,
    Color? accentColor,
    int? decimalPrecision,
    CalculatorMode? defaultMode,
    AngleMode? angleMode,
    bool? useThousandsSeparator,
    bool? hapticFeedback,
    bool? soundFeedback,
    bool? animationsEnabled,
    bool? autoSaveHistory,
    bool? scientificNotation,
    String? backgroundGradient,
    String? activeThemePreset,
    String? fontFamily,
    String? displayFontFamily,
    double? fontScale,
    double? buttonRadius,
    double? buttonSpacing,
    ButtonStyleType? buttonStyle,
    double? glassBlur,
    double? glassOpacity,
    bool? highContrast,
    bool? reducedMotion,
    bool? largeLabels,
    HapticStrength? hapticStrength,
    bool? showHistoryTimestamps,
    bool? compactHistory,
    String? soundProfile,
  }) {
    return AppSettingsData(
      themeMode: themeMode ?? this.themeMode,
      accentColor: accentColor ?? this.accentColor,
      decimalPrecision: decimalPrecision ?? this.decimalPrecision,
      defaultMode: defaultMode ?? this.defaultMode,
      angleMode: angleMode ?? this.angleMode,
      useThousandsSeparator: useThousandsSeparator ?? this.useThousandsSeparator,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      soundFeedback: soundFeedback ?? this.soundFeedback,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      autoSaveHistory: autoSaveHistory ?? this.autoSaveHistory,
      scientificNotation: scientificNotation ?? this.scientificNotation,
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      activeThemePreset: activeThemePreset ?? this.activeThemePreset,
      fontFamily: fontFamily ?? this.fontFamily,
      displayFontFamily: displayFontFamily ?? this.displayFontFamily,
      fontScale: fontScale ?? this.fontScale,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      buttonSpacing: buttonSpacing ?? this.buttonSpacing,
      buttonStyle: buttonStyle ?? this.buttonStyle,
      glassBlur: glassBlur ?? this.glassBlur,
      glassOpacity: glassOpacity ?? this.glassOpacity,
      highContrast: highContrast ?? this.highContrast,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      largeLabels: largeLabels ?? this.largeLabels,
      hapticStrength: hapticStrength ?? this.hapticStrength,
      showHistoryTimestamps: showHistoryTimestamps ?? this.showHistoryTimestamps,
      compactHistory: compactHistory ?? this.compactHistory,
      soundProfile: soundProfile ?? this.soundProfile,
    );
  }

  Map<String, String> toMap() {
    return {
      'theme_mode': themeMode.name,
      'accent_color': accentColor.toARGB32().toRadixString(16),
      'decimal_precision': decimalPrecision.toString(),
      'default_mode': defaultMode.name,
      'angle_mode': angleMode.name,
      'thousands_separator': useThousandsSeparator.toString(),
      'haptic_feedback': hapticFeedback.toString(),
      'sound_feedback': soundFeedback.toString(),
      'animation_enabled': animationsEnabled.toString(),
      'auto_save_history': autoSaveHistory.toString(),
      'scientific_notation': scientificNotation.toString(),
      'background_gradient': backgroundGradient,
      'active_theme_preset': activeThemePreset,
      'font_family': fontFamily,
      'display_font_family': displayFontFamily,
      'font_scale': fontScale.toString(),
      'button_radius': buttonRadius.toString(),
      'button_spacing': buttonSpacing.toString(),
      'button_style': buttonStyle.name,
      'glass_blur': glassBlur.toString(),
      'glass_opacity': glassOpacity.toString(),
      'high_contrast': highContrast.toString(),
      'reduced_motion': reducedMotion.toString(),
      'large_labels': largeLabels.toString(),
      'haptic_strength': hapticStrength.name,
      'show_history_timestamps': showHistoryTimestamps.toString(),
      'compact_history': compactHistory.toString(),
      'sound_profile': soundProfile,
    };
  }

  factory AppSettingsData.fromMap(Map<String, String> map) {
    ThemeMode parseTheme(String? v) {
      switch (v) {
        case 'light':
          return ThemeMode.light;
        case 'system':
          return ThemeMode.system;
        case 'dark':
        default:
          return ThemeMode.dark;
      }
    }

    AngleMode parseAngle(String? v) => v == 'rad' ? AngleMode.rad : AngleMode.deg;
    CalculatorMode parseMode(String? v) => v == 'scientific' ? CalculatorMode.scientific : CalculatorMode.standard;
    ButtonStyleType parseButtonStyle(String? v) {
      for (final e in ButtonStyleType.values) {
        if (e.name == v) return e;
      }
      return ButtonStyleType.glass;
    }
    HapticStrength parseHaptic(String? v) {
      for (final e in HapticStrength.values) {
        if (e.name == v) return e;
      }
      return HapticStrength.light;
    }
    bool parseBool(String? v, bool fallback) {
      if (v == null) return fallback;
      return v == 'true';
    }
    double parseDouble(String? v, double fallback) => double.tryParse(v ?? '') ?? fallback;
    int parseInt(String? v, int fallback) => int.tryParse(v ?? '') ?? fallback;

    Color parseColor(String? v) {
      if (v == null) return const Color(0xFF638CFF);
      final parsed = int.tryParse(v, radix: 16);
      if (parsed == null) return const Color(0xFF638CFF);
      return Color(parsed);
    }

    return AppSettingsData(
      themeMode: parseTheme(map['theme_mode']),
      accentColor: parseColor(map['accent_color']),
      decimalPrecision: parseInt(map['decimal_precision'], 10),
      defaultMode: parseMode(map['default_mode']),
      angleMode: parseAngle(map['angle_mode']),
      useThousandsSeparator: parseBool(map['thousands_separator'], true),
      hapticFeedback: parseBool(map['haptic_feedback'], true),
      soundFeedback: parseBool(map['sound_feedback'], false),
      animationsEnabled: parseBool(map['animation_enabled'], true),
      autoSaveHistory: parseBool(map['auto_save_history'], true),
      scientificNotation: parseBool(map['scientific_notation'], false),
      backgroundGradient: map['background_gradient'] ?? 'midnight',
      activeThemePreset: map['active_theme_preset'] ?? 'midnight_glass',
      fontFamily: (map['font_family'] == null || map['font_family'] == 'Manrope') ? 'Inter' : map['font_family']!,
      displayFontFamily: (map['display_font_family'] == null || map['display_font_family'] == 'Manrope') ? 'Inter' : map['display_font_family']!,
      fontScale: parseDouble(map['font_scale'], 1.0).clamp(0.85, 1.3),
      buttonRadius: parseDouble(map['button_radius'], 22.0).clamp(8.0, 32.0),
      buttonSpacing: parseDouble(map['button_spacing'], 8.0).clamp(4.0, 16.0),
      buttonStyle: parseButtonStyle(map['button_style']),
      glassBlur: parseDouble(map['glass_blur'], 18.0).clamp(0.0, 30.0),
      glassOpacity: parseDouble(map['glass_opacity'], 0.07).clamp(0.02, 0.25),
      highContrast: parseBool(map['high_contrast'], false),
      reducedMotion: parseBool(map['reduced_motion'], false),
      largeLabels: parseBool(map['large_labels'], false),
      hapticStrength: parseHaptic(map['haptic_strength']),
      showHistoryTimestamps: parseBool(map['show_history_timestamps'], true),
      compactHistory: parseBool(map['compact_history'], false),
      soundProfile: map['sound_profile'] ?? 'soft',
    );
  }
}
