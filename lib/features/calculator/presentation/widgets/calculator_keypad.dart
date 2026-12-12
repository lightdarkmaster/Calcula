import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/calculator_provider.dart';
import 'scientific_calculator_layout.dart';
import 'standard_calculator_layout.dart';

class CalculatorKeypad extends ConsumerWidget {
  final CalculatorState state;
  final CalculatorNotifier notifier;
  final bool isLandscape;

  const CalculatorKeypad({
    super.key,
    required this.state,
    required this.notifier,
    this.isLandscape = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: settings.animationsEnabled && !settings.reducedMotion ? 260 : 0),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0.03, 0.02),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: state.isScientific
          ? ScientificCalculatorLayout(
              key: const ValueKey('scientific-layout'),
              notifier: notifier,
              state: state,
            )
          : StandardCalculatorLayout(
              key: const ValueKey('standard-layout'),
              notifier: notifier,
              state: state,
            ),
    );
  }
}
