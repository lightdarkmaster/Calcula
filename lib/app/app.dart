import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/calculator/presentation/screens/calculator_screen.dart';
import '../features/settings/presentation/providers/settings_provider.dart';
import 'theme/app_theme.dart';

class CalculaApp extends ConsumerWidget {
  const CalculaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Calcula',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(
        accent: settings.accentColor,
        fontFamily: settings.fontFamily,
        fontScale: settings.fontScale,
        highContrast: settings.highContrast,
      ),
      darkTheme: AppTheme.dark(
        accent: settings.accentColor,
        fontFamily: settings.fontFamily,
        fontScale: settings.fontScale,
        highContrast: settings.highContrast,
      ),
      themeMode: settings.themeMode,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final disableAnimations = !settings.animationsEnabled || settings.reducedMotion;
        return MediaQuery(
          data: media.copyWith(
            disableAnimations: disableAnimations || media.disableAnimations,
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: settings.largeLabels ? 1.4 : 1.2,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const CalculatorScreen(),
    );
  }
}
