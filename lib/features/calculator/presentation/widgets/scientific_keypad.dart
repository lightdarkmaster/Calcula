import 'package:flutter/material.dart';

import '../../../../shared/models/app_settings.dart';
import '../providers/calculator_provider.dart';
import 'calc_button.dart';

class ScientificKeypad extends StatelessWidget {
  final CalculatorNotifier notifier;
  final CalculatorState state;
  final double spacing;

  const ScientificKeypad({
    super.key,
    required this.notifier,
    required this.state,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <List<Widget>>[
      [
        CalcButton(label: 'sin', type: CalcButtonType.function, onTap: () => notifier.inputFunction('sin')),
        CalcButton(label: 'cos', type: CalcButtonType.function, onTap: () => notifier.inputFunction('cos')),
        CalcButton(label: 'tan', type: CalcButtonType.function, onTap: () => notifier.inputFunction('tan')),
        CalcButton(label: state.angleMode == AngleMode.deg ? 'DEG' : 'RAD', type: CalcButtonType.function, onTap: notifier.toggleAngleMode),
        CalcButton(label: 'π', type: CalcButtonType.function, onTap: () => notifier.inputConstant('π')),
      ],
      [
        CalcButton(label: 'sin⁻¹', type: CalcButtonType.function, onTap: () => notifier.inputFunction('asin')),
        CalcButton(label: 'cos⁻¹', type: CalcButtonType.function, onTap: () => notifier.inputFunction('acos')),
        CalcButton(label: 'tan⁻¹', type: CalcButtonType.function, onTap: () => notifier.inputFunction('atan')),
        CalcButton(label: 'ln', type: CalcButtonType.function, onTap: () => notifier.inputFunction('ln')),
        CalcButton(label: 'log', type: CalcButtonType.function, onTap: () => notifier.inputFunction('log')),
      ],
      [
        CalcButton(label: 'x²', type: CalcButtonType.function, onTap: () => notifier.inputPower('^2')),
        CalcButton(label: 'x³', type: CalcButtonType.function, onTap: () => notifier.inputPower('^3')),
        CalcButton(label: 'xʸ', type: CalcButtonType.function, onTap: () => notifier.input('^')),
        CalcButton(label: '√x', type: CalcButtonType.function, onTap: () => notifier.inputFunction('sqrt')),
        CalcButton(label: '∛x', type: CalcButtonType.function, onTap: () => notifier.inputFunction('cbrt')),
      ],
      [
        CalcButton(label: '1/x', type: CalcButtonType.function, onTap: () => notifier.insertText('1/(')),
        CalcButton(label: 'eˣ', type: CalcButtonType.function, onTap: () => notifier.insertText('e^(')),
        CalcButton(label: '10ˣ', type: CalcButtonType.function, onTap: () => notifier.insertText('10^(')),
        CalcButton(label: 'ⁿ√x', type: CalcButtonType.function, onTap: () => notifier.insertText('nrt(')),
        CalcButton(label: 'n!', type: CalcButtonType.function, onTap: notifier.inputFactorial),
      ],
      [
        CalcButton(label: '(', type: CalcButtonType.function, onTap: () => notifier.input('(')),
        CalcButton(label: ')', type: CalcButtonType.function, onTap: () => notifier.input(')')),
        CalcButton(label: '|x|', type: CalcButtonType.function, onTap: () => notifier.inputFunction('abs')),
        CalcButton(label: '⌊x⌋', type: CalcButtonType.function, onTap: () => notifier.inputFunction('floor')),
        CalcButton(label: '⌈x⌉', type: CalcButtonType.function, onTap: () => notifier.inputFunction('ceil')),
      ],
    ];

    return Column(
      children: [
        for (int r = 0; r < rows.length; r++) ...[
          Expanded(child: _row(rows[r])),
          if (r != rows.length - 1) SizedBox(height: spacing),
        ],
      ],
    );
  }

  Widget _row(List<Widget> buttons) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < buttons.length; i++) ...[
          Expanded(child: buttons[i]),
          if (i != buttons.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}
