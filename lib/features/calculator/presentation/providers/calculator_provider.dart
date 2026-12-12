import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/number_formatter.dart';
import '../../../../database/app_database.dart';
import '../../../../services/calculation_engine.dart';
import '../../../../services/clipboard_service.dart';
import '../../../../services/haptic_service.dart';
import '../../../../shared/models/app_settings.dart';
import '../../../../shared/models/calculation_entry.dart';
import '../../../settings/presentation/providers/settings_provider.dart';

class CalculatorState {
  final String expression;
  final String result;
  final String? error;
  final bool isScientific;
  final double memory;
  final bool hasMemory;
  final bool lastEvaluated;
  final AngleMode angleMode;

  const CalculatorState({
    this.expression = '',
    this.result = '0',
    this.error,
    this.isScientific = false,
    this.memory = 0,
    this.hasMemory = false,
    this.lastEvaluated = false,
    this.angleMode = AngleMode.deg,
  });

  CalculatorState copyWith({
    String? expression,
    String? result,
    String? error,
    bool clearError = false,
    bool? isScientific,
    double? memory,
    bool? hasMemory,
    bool? lastEvaluated,
    AngleMode? angleMode,
  }) {
    return CalculatorState(
      expression: expression ?? this.expression,
      result: result ?? this.result,
      error: clearError ? null : (error ?? this.error),
      isScientific: isScientific ?? this.isScientific,
      memory: memory ?? this.memory,
      hasMemory: hasMemory ?? this.hasMemory,
      lastEvaluated: lastEvaluated ?? this.lastEvaluated,
      angleMode: angleMode ?? this.angleMode,
    );
  }
}

final calculatorProvider =
    NotifierProvider<CalculatorNotifier, CalculatorState>(
      CalculatorNotifier.new,
    );

class CalculatorNotifier extends Notifier<CalculatorState> {
  final CalculationEngine _engine = const CalculationEngine();
  final HapticService _haptics = const HapticService();
  final ClipboardService _clipboard = const ClipboardService();

  @override
  CalculatorState build() {
    final settings = ref.read(settingsProvider);
    ref.listen(settingsProvider, (prev, next) {
      if (prev == null) return;
      if (prev.angleMode != next.angleMode) {
        state = state.copyWith(angleMode: next.angleMode);
      }
      final pristine =
          state.expression.isEmpty &&
          state.result == '0' &&
          !state.lastEvaluated;
      if (pristine && prev.defaultMode != next.defaultMode) {
        state = state.copyWith(
          isScientific: next.defaultMode == CalculatorMode.scientific,
        );
      }
    });
    return CalculatorState(
      isScientific: settings.defaultMode == CalculatorMode.scientific,
      angleMode: settings.angleMode,
    );
  }

  AppSettingsData get _settings => ref.read(settingsProvider);

  void _tick() {
    _haptics.light(enabled: _settings.hapticFeedback);
  }

  void input(String value) {
    _tick();
    var expr = state.expression;
    if (state.lastEvaluated && _isDigitOrDot(value)) {
      expr = '';
    }
    // prevent multiple decimals in current number
    if (value == '.') {
      final current = _currentNumberSegment(expr);
      if (current.contains('.')) return;
      if (current.isEmpty) {
        expr = '${expr}0';
      }
    }

    // avoid two operators in a row (replace except minus for negative)
    if (_isOperator(value)) {
      if (expr.isEmpty) {
        if (value == '-') {
          expr = '-';
        }
        state = state.copyWith(
          expression: expr,
          lastEvaluated: false,
          clearError: true,
        );
        _updatePreview();
        return;
      }
      if (_endsWithOperator(expr)) {
        // allow negative after operator like 5* -3
        if (value == '-' && !_endsWith(expr, '-')) {
          expr = '$expr-';
        } else {
          expr = expr.substring(0, expr.length - 1) + value;
        }
        state = state.copyWith(
          expression: expr,
          lastEvaluated: false,
          clearError: true,
        );
        _updatePreview();
        return;
      }
    }

    state = state.copyWith(
      expression: expr + value,
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  void inputFunction(String fn) {
    _tick();
    var expr = state.expression;
    if (state.lastEvaluated) {
      if (expr.isNotEmpty && !_endsWithOperator(expr)) {
        expr = '$fn($expr)';
        state = state.copyWith(
          expression: expr,
          lastEvaluated: false,
          clearError: true,
        );
        _updatePreview();
        return;
      }
      expr = '';
    }
    if (expr.isNotEmpty &&
        RegExp(r'[0-9)!πeφ]').hasMatch(expr[expr.length - 1])) {
      expr = '$expr×';
    }
    state = state.copyWith(
      expression: '$expr$fn(',
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  void inputConstant(String constant) {
    _tick();
    var expr = state.expression;
    if (state.lastEvaluated) expr = '';
    if (expr.isNotEmpty &&
        RegExp(r'[0-9)!πeφ]').hasMatch(expr[expr.length - 1])) {
      expr = '$expr×';
    }
    state = state.copyWith(
      expression: '$expr$constant',
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  void inputPower(String power) {
    _tick();
    var expr = state.expression;
    if (expr.isEmpty) return;
    state = state.copyWith(
      expression: '$expr$power',
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  void inputFactorial() {
    _tick();
    if (state.expression.isEmpty) return;
    state = state.copyWith(
      expression: '${state.expression}!',
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  void inputParenthesis() {
    _tick();
    var expr = state.expression;
    if (state.lastEvaluated) {
      expr = '';
    }
    final openCount = '('.allMatches(expr).length;
    final closeCount = ')'.allMatches(expr).length;
    if (expr.isEmpty || _endsWithOperator(expr) || expr.endsWith('(')) {
      state = state.copyWith(
        expression: '$expr(',
        lastEvaluated: false,
        clearError: true,
      );
    } else if (openCount > closeCount) {
      state = state.copyWith(
        expression: '$expr)',
        lastEvaluated: false,
        clearError: true,
      );
    } else {
      state = state.copyWith(
        expression: '$expr×(',
        lastEvaluated: false,
        clearError: true,
      );
    }
    _updatePreview();
  }

  void insertText(String text) {
    _tick();
    var expr = state.expression;
    if (state.lastEvaluated && RegExp(r'^[0-9a-zA-Z(√πeφ]').hasMatch(text)) {
      expr = '';
    }
    state = state.copyWith(
      expression: '$expr$text',
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  void delete() {
    _tick();
    final expr = state.expression;
    if (expr.isEmpty) return;
    // remove function tokens like sin(, cos(, sqrt( etc.
    final fnMatch = RegExp(
      r'(asin\(|acos\(|atan\(|sin\(|cos\(|tan\(|sqrt\(|cbrt\(|log\(|ln\(|abs\(|floor\(|ceil\(|nrt\()$',
    ).firstMatch(expr);
    String next;
    if (fnMatch != null) {
      next = expr.substring(0, fnMatch.start);
    } else {
      next = expr.substring(0, expr.length - 1);
    }
    state = state.copyWith(
      expression: next,
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  void clearAll() {
    _tick();
    state = state.copyWith(
      expression: '',
      result: '0',
      clearError: true,
      lastEvaluated: false,
    );
  }

  void clearEntry() {
    _tick();
    // clears current entry; if empty clears all
    final expr = state.expression;
    if (expr.isEmpty) {
      clearAll();
      return;
    }
    // remove last number/token segment
    final match = RegExp(r'(\d+(?:\.\d+)?|[a-zA-Z]+\(|.)$').firstMatch(expr);
    if (match == null) {
      clearAll();
      return;
    }
    final next = expr.substring(0, match.start);
    state = state.copyWith(
      expression: next,
      clearError: true,
      lastEvaluated: false,
    );
    _updatePreview();
  }

  void toggleSign() {
    _tick();
    final expr = state.expression;
    if (expr.isEmpty) {
      state = state.copyWith(
        expression: '(-',
        lastEvaluated: false,
        clearError: true,
      );
      return;
    }
    final match = RegExp(r'(\d+(?:\.\d+)?)$').firstMatch(expr);
    if (match != null) {
      final numStr = match.group(1)!;
      final start = match.start;
      final before = expr.substring(0, start);
      String next;
      if (before.endsWith('(-')) {
        next = before.substring(0, before.length - 2) + numStr;
      } else if (start == 0) {
        next = '(-$numStr)';
      } else if (before.endsWith('-') &&
          (start == 1 ||
              RegExp(r'[+\-×÷(^]').hasMatch(before[before.length - 2]))) {
        // unary minus
        next = before.substring(0, before.length - 1) + numStr;
      } else {
        next = '$before(-$numStr)';
      }
      state = state.copyWith(
        expression: next,
        lastEvaluated: false,
        clearError: true,
      );
      _updatePreview();
    } else {
      // no trailing number - wrap whole expression
      if (expr.startsWith('(-') && expr.endsWith(')')) {
        state = state.copyWith(
          expression: expr.substring(2, expr.length - 1),
          lastEvaluated: false,
          clearError: true,
        );
      } else {
        state = state.copyWith(
          expression: '-($expr)',
          lastEvaluated: false,
          clearError: true,
        );
      }
      _updatePreview();
    }
  }

  Future<void> evaluate() async {
    _haptics.medium(enabled: _settings.hapticFeedback);
    final expr = state.expression.trim();
    if (expr.isEmpty) return;
    final result = _engine.evaluate(expr, angleMode: state.angleMode);
    if (!result.isSuccess) {
      state = state.copyWith(error: result.error, lastEvaluated: false);
      return;
    }
    final formatted = NumberFormatter.formatResult(
      result.value!,
      precision: _settings.decimalPrecision,
      useThousandsSeparator: _settings.useThousandsSeparator,
      scientificNotation: _settings.scientificNotation,
    );

    state = state.copyWith(
      result: formatted,
      clearError: true,
      lastEvaluated: true,
    );

    if (_settings.autoSaveHistory) {
      try {
        await AppDatabase.instance.insertHistory(
          CalculationEntry(
            expression: expr,
            result: formatted,
            calculationMode: state.isScientific ? 'scientific' : 'standard',
            angleMode: state.angleMode.name,
            createdAt: DateTime.now(),
          ),
        );
      } catch (_) {
        // don't break calculation flow
      }
    }
  }

  void _updatePreview() {
    final expr = state.expression.trim();
    if (expr.isEmpty) {
      state = state.copyWith(result: '0', clearError: true);
      return;
    }
    // don't preview if ends with operator or open paren
    if (_endsWithOperator(expr) || expr.endsWith('(')) {
      return;
    }
    final result = _engine.evaluate(expr, angleMode: state.angleMode);
    if (result.isSuccess) {
      final formatted = NumberFormatter.formatResult(
        result.value!,
        precision: _settings.decimalPrecision,
        useThousandsSeparator: _settings.useThousandsSeparator,
        scientificNotation: _settings.scientificNotation,
      );
      state = state.copyWith(result: formatted, clearError: true);
    }
    // if error, keep last valid result (live preview shouldn't be noisy)
  }

  void setScientificMode(bool value) {
    state = state.copyWith(isScientific: value);
  }

  void toggleScientificMode() {
    state = state.copyWith(isScientific: !state.isScientific);
  }

  void setAngleMode(AngleMode mode) {
    state = state.copyWith(angleMode: mode);
    ref.read(settingsProvider.notifier).setAngleMode(mode);
    _updatePreview();
  }

  void toggleAngleMode() {
    setAngleMode(
      state.angleMode == AngleMode.deg ? AngleMode.rad : AngleMode.deg,
    );
  }

  void applyHistoryEntry(CalculationEntry entry) {
    _tick();
    state = state.copyWith(
      expression: entry.expression,
      result: entry.result,
      clearError: true,
      lastEvaluated: false,
      angleMode: entry.angleMode == 'rad' ? AngleMode.rad : AngleMode.deg,
      isScientific: entry.calculationMode == 'scientific'
          ? true
          : state.isScientific,
    );
  }

  Future<void> copyResult() async {
    await _clipboard.copy(state.result);
  }

  // Memory
  void memoryClear() {
    _tick();
    state = state.copyWith(memory: 0, hasMemory: false);
  }

  void memoryRecall() {
    _tick();
    if (!state.hasMemory) return;
    final memStr = _plainNumber(state.memory);
    var expr = state.expression;
    if (state.lastEvaluated || expr.isEmpty) {
      expr = memStr;
    } else if (_endsWithOperator(expr) || expr.endsWith('(')) {
      expr = '$expr$memStr';
    } else {
      expr = '$expr×$memStr';
    }
    state = state.copyWith(
      expression: expr,
      lastEvaluated: false,
      clearError: true,
    );
    _updatePreview();
  }

  String _plainNumber(double value) {
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    var s = value.toStringAsPrecision(12);
    // remove trailing zeros
    if (s.contains('e')) return s;
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '');
      s = s.replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  void memoryAdd() {
    _tick();
    final val = _currentValueForMemory();
    if (val == null) return;
    state = state.copyWith(memory: state.memory + val, hasMemory: true);
  }

  void memorySubtract() {
    _tick();
    final val = _currentValueForMemory();
    if (val == null) return;
    state = state.copyWith(memory: state.memory - val, hasMemory: true);
  }

  double? _currentValueForMemory() {
    // prefer the raw evaluated value from current expression/result
    final expr = state.expression.trim();
    if (expr.isNotEmpty) {
      final r = _engine.evaluate(expr, angleMode: state.angleMode);
      if (r.isSuccess) return r.value;
    }
    // fallback: parse displayed result
    final cleaned = state.result
        .replaceAll(',', '')
        .replaceAll('×10^', 'e')
        .replaceAll('×', '*');
    return double.tryParse(cleaned);
  }

  // helpers
  bool _isOperator(String v) =>
      v == '+' || v == '-' || v == '×' || v == '÷' || v == '^' || v == '%';
  bool _isDigitOrDot(String v) => RegExp(r'^[0-9.]$').hasMatch(v);

  bool _endsWithOperator(String expr) {
    if (expr.isEmpty) return false;
    return _isOperator(expr.substring(expr.length - 1));
  }

  bool _endsWith(String expr, String c) => expr.isNotEmpty && expr.endsWith(c);

  String _currentNumberSegment(String expr) {
    final m = RegExp(r'(\d+(?:\.\d+)?)$').firstMatch(expr);
    return m?.group(1) ?? '';
  }
}
