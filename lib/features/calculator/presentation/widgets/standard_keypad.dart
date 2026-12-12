import 'package:flutter/material.dart';

import '../providers/calculator_provider.dart';
import 'calc_button.dart';

class StandardKeypad extends StatelessWidget {
  final CalculatorNotifier notifier;
  final double spacing;

  const StandardKeypad({super.key, required this.notifier, this.spacing = 10});

  @override
  Widget build(BuildContext context) {
    final rows = <List<Widget>>[
      [
        CalcButton(
          label: 'AC',
          type: CalcButtonType.utility,
          onTap: notifier.clearAll,
        ),
        CalcButton(
          label: 'DEL',
          type: CalcButtonType.utility,
          onTap: notifier.delete,
        ),
        CalcButton(
          label: '%',
          type: CalcButtonType.operator,
          onTap: () => notifier.input('%'),
        ),
        CalcButton(
          label: '÷',
          type: CalcButtonType.operator,
          onTap: () => notifier.input('÷'),
        ),
      ],
      [
        CalcButton(label: '7', onTap: () => notifier.input('7')),
        CalcButton(label: '8', onTap: () => notifier.input('8')),
        CalcButton(label: '9', onTap: () => notifier.input('9')),
        CalcButton(
          label: '×',
          type: CalcButtonType.operator,
          onTap: () => notifier.input('×'),
        ),
      ],
      [
        CalcButton(label: '4', onTap: () => notifier.input('4')),
        CalcButton(label: '5', onTap: () => notifier.input('5')),
        CalcButton(label: '6', onTap: () => notifier.input('6')),
        CalcButton(
          label: '−',
          type: CalcButtonType.operator,
          onTap: () => notifier.input('-'),
        ),
      ],
      [
        CalcButton(label: '1', onTap: () => notifier.input('1')),
        CalcButton(label: '2', onTap: () => notifier.input('2')),
        CalcButton(label: '3', onTap: () => notifier.input('3')),
        CalcButton(
          label: '+',
          type: CalcButtonType.operator,
          onTap: () => notifier.input('+'),
        ),
      ],
      [
        CalcButton(
          label: '+/−',
          type: CalcButtonType.function,
          onTap: notifier.toggleSign,
        ),
        CalcButton(label: '0', onTap: () => notifier.input('0')),
        CalcButton(label: '.', onTap: () => notifier.input('.')),
        CalcButton(
          label: '=',
          type: CalcButtonType.equals,
          onTap: notifier.evaluate,
        ),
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
