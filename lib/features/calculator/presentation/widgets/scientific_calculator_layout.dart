import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/calculator_provider.dart';
import 'calc_button.dart';
import 'scientific_keypad.dart';
import 'standard_keypad.dart';

class ScientificCalculatorLayout extends ConsumerWidget {
  final CalculatorNotifier notifier;
  final CalculatorState state;

  const ScientificCalculatorLayout({
    super.key,
    required this.notifier,
    required this.state,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final isLandscape = width > height;
        final wide = width >= 600;
        final spacing = isLandscape ? 3.0 : (width < 420 ? 6.0 : settingsSpacing(ref));
        final gap = isLandscape ? 6.0 : 8.0;

        Widget memoryRow = Row(
          children: [
            Expanded(
              flex: wide ? 5 : 1,
              child: Row(
                children: [
                  Expanded(child: CalcButton(label: 'MC', type: CalcButtonType.memory, onTap: notifier.memoryClear)),
                  SizedBox(width: spacing),
                  Expanded(child: CalcButton(label: 'MR', type: CalcButtonType.memory, onTap: notifier.memoryRecall)),
                  SizedBox(width: spacing),
                  Expanded(child: CalcButton(label: 'M+', type: CalcButtonType.memory, onTap: notifier.memoryAdd)),
                  SizedBox(width: spacing),
                  Expanded(child: CalcButton(label: 'M−', type: CalcButtonType.memory, onTap: notifier.memorySubtract)),
                  if (wide) ...[
                    SizedBox(width: spacing),
                    const Expanded(child: SizedBox()),
                  ],
                ],
              ),
            ),
            if (wide) ...[
              SizedBox(width: gap),
              const Expanded(flex: 4, child: SizedBox()),
            ],
          ],
        );

        if (wide) {
          final panels = Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: ScientificKeypad(notifier: notifier, state: state, spacing: spacing),
              ),
              SizedBox(width: gap),
              Expanded(
                flex: 4,
                child: StandardKeypad(notifier: notifier, spacing: spacing),
              ),
            ],
          );

          return Column(
            children: [
              Expanded(child: memoryRow),
              SizedBox(height: spacing),
              Expanded(flex: 5, child: panels),
            ],
          );
        }

        // Narrow/portrait: adaptive compact arrangement (numeric primary, scientific secondary)
        return Column(
          children: [
            SizedBox(height: 40, child: memoryRow),
            SizedBox(height: spacing),
            Expanded(
              flex: 5,
              child: StandardKeypad(notifier: notifier, spacing: spacing),
            ),
            SizedBox(height: spacing),
            Expanded(
              flex: 4,
              child: ScientificKeypad(notifier: notifier, state: state, spacing: spacing),
            ),
          ],
        );
      },
    );
  }

  double settingsSpacing(WidgetRef ref) {
    final s = ref.read(settingsProvider).buttonSpacing;
    return s.clamp(6.0, 10.0);
  }
}
