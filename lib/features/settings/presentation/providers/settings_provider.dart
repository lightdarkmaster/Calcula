import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../database/app_database.dart';
import '../../../../shared/models/app_settings.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettingsData>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettingsData> {
  @override
  AppSettingsData build() {
    _load();
    return const AppSettingsData();
  }

  Future<void> _load() async {
    try {
      final map = await AppDatabase.instance.getAllSettings();
      if (map.isNotEmpty) {
        state = AppSettingsData.fromMap(map);
      }
    } catch (_) {}
  }

  Future<void> update(AppSettingsData newSettings) async {
    state = newSettings;
    await _persist();
  }

  Future<void> _set(AppSettingsData newSettings) async {
    state = newSettings;
    await _persist();
  }

  Future<void> setThemeMode(ThemeMode mode) => _set(state.copyWith(themeMode: mode));
  Future<void> setAccentColor(Color color) => _set(state.copyWith(accentColor: color));
  Future<void> setDecimalPrecision(int value) => _set(state.copyWith(decimalPrecision: value.clamp(2, 16)));
  Future<void> setAngleMode(AngleMode mode) => _set(state.copyWith(angleMode: mode));
  Future<void> setDefaultMode(CalculatorMode mode) => _set(state.copyWith(defaultMode: mode));
  Future<void> toggleThousandsSeparator() => _set(state.copyWith(useThousandsSeparator: !state.useThousandsSeparator));
  Future<void> toggleHaptic() => _set(state.copyWith(hapticFeedback: !state.hapticFeedback));
  Future<void> toggleSound() => _set(state.copyWith(soundFeedback: !state.soundFeedback));
  Future<void> toggleAnimations() => _set(state.copyWith(animationsEnabled: !state.animationsEnabled));
  Future<void> toggleAutoSaveHistory() => _set(state.copyWith(autoSaveHistory: !state.autoSaveHistory));
  Future<void> toggleScientificNotation() => _set(state.copyWith(scientificNotation: !state.scientificNotation));
  Future<void> setBackgroundGradient(String value) => _set(state.copyWith(backgroundGradient: value));

  Future<void> setActiveThemePreset(String value) => _set(state.copyWith(activeThemePreset: value));
  Future<void> setFontFamily(String value) => _set(state.copyWith(fontFamily: value));
  Future<void> setDisplayFontFamily(String value) => _set(state.copyWith(displayFontFamily: value));
  Future<void> setFontScale(double value) => _set(state.copyWith(fontScale: value.clamp(0.85, 1.3)));
  Future<void> setButtonRadius(double value) => _set(state.copyWith(buttonRadius: value.clamp(8, 32)));
  Future<void> setButtonSpacing(double value) => _set(state.copyWith(buttonSpacing: value.clamp(4, 16)));
  Future<void> setButtonStyle(ButtonStyleType value) => _set(state.copyWith(buttonStyle: value));
  Future<void> setGlassBlur(double value) => _set(state.copyWith(glassBlur: value.clamp(0, 30)));
  Future<void> setGlassOpacity(double value) => _set(state.copyWith(glassOpacity: value.clamp(0.02, 0.25)));
  Future<void> toggleHighContrast() => _set(state.copyWith(highContrast: !state.highContrast));
  Future<void> toggleReducedMotion() => _set(state.copyWith(reducedMotion: !state.reducedMotion));
  Future<void> toggleLargeLabels() => _set(state.copyWith(largeLabels: !state.largeLabels));
  Future<void> setHapticStrength(HapticStrength value) => _set(state.copyWith(hapticStrength: value));
  Future<void> toggleHistoryTimestamps() => _set(state.copyWith(showHistoryTimestamps: !state.showHistoryTimestamps));
  Future<void> toggleCompactHistory() => _set(state.copyWith(compactHistory: !state.compactHistory));
  Future<void> setSoundProfile(String value) => _set(state.copyWith(soundProfile: value));

  Future<void> resetAppearance() => _set(state.copyWith(
    themeMode: ThemeMode.dark,
    accentColor: const Color(0xFF638CFF),
    backgroundGradient: 'midnight',
    activeThemePreset: 'midnight_glass',
    glassBlur: 18.0,
    glassOpacity: 0.07,
    buttonStyle: ButtonStyleType.glass,
    buttonRadius: 22.0,
    buttonSpacing: 8.0,
    highContrast: false,
  ));

  Future<void> resetTypography() => _set(state.copyWith(
    fontFamily: 'Inter',
    displayFontFamily: 'Inter',
    fontScale: 1.0,
    largeLabels: false,
  ));

  Future<void> resetAll() => _set(const AppSettingsData());

  Future<void> _persist() async {
    try {
      await AppDatabase.instance.saveSettingsMap(state.toMap());
    } catch (_) {}
  }
}
