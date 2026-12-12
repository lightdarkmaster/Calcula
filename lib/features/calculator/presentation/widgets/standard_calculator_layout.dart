import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/calculator_provider.dart';
import 'calc_button.dart';
import 'standard_keypad.dart';

class StandardCalculatorLayout extends ConsumerWidget {
  final CalculatorNotifier notifier;
  final CalculatorState state;

  const StandardCalculatorLayout({
    super.key,
    required this.notifier,
    required this.state,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 420;
        final spacing = compact ? (settings.buttonSpacing - 2).clamp(4.0, 12.0) : settings.buttonSpacing;

        return Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(child: CalcButton(label: 'MC', type: CalcButtonType.memory, onTap: notifier.memoryClear)),
                  SizedBox(width: spacing),
                  Expanded(child: CalcButton(label: 'MR', type: CalcButtonType.memory, onTap: notifier.memoryRecall)),
                  SizedBox(width: spacing),
                  Expanded(child: CalcButton(label: 'M+', type: CalcButtonType.memory, onTap: notifier.memoryAdd)),
                  SizedBox(width: spacing),
                  Expanded(child: CalcButton(label: 'M−', type: CalcButtonType.memory, onTap: notifier.memorySubtract)),
                ],
              ),
            ),
            SizedBox(height: spacing),
            Expanded(
              flex: 5,
              child: StandardKeypad(notifier: notifier, spacing: spacing),
            ),
          ],
        );
      },
    );
  }
}
