import 'dart:math' as math;

import 'package:math_expressions/math_expressions.dart';

import '../shared/models/app_settings.dart';

class CalcResult {
  final double? value;
  final String? error;

  const CalcResult.success(this.value) : error = null;
  const CalcResult.failure(this.error) : value = null;

  bool get isSuccess => value != null && error == null;
}

class CalculationEngine {
  const CalculationEngine();

  CalcResult evaluate(
    String rawExpression, {
    AngleMode angleMode = AngleMode.deg,
  }) {
    final trimmed = rawExpression.trim();
    if (trimmed.isEmpty) return const CalcResult.failure('Enter an expression');

    try {
      var expr = _normalize(trimmed);
      expr = _handlePercent(expr);
      expr = _handleFactorial(expr);
      expr = _handleTrig(expr, angleMode);
      expr = _handleConstantsAndFunctions(expr);

      if (RegExp(r'[+*/^]{2,}').hasMatch(expr.replaceAll('**', '^'))) {
        // allow patterns like *-? not possible after normalize since - is kept; check explicitly
      }
      if (RegExp(r'(?<![eE])[+*/^]{2,}').hasMatch(expr) || RegExp(r'--').hasMatch(expr)) {
        return const CalcResult.failure('Invalid expression');
      }

      final parser = GrammarParser();
      final exp = parser.parse(expr);
      final cm = ContextModel();
      cm.bindVariable(Variable('pi'), Number(math.pi));
      cm.bindVariable(Variable('e'), Number(math.e));
      cm.bindVariable(Variable('phi'), Number((1 + math.sqrt(5)) / 2));

      final value = exp.evaluate(EvaluationType.REAL, cm);
      if (value is! num) {
        return const CalcResult.failure('Invalid result');
      }
      final doubleVal = value.toDouble();
      if (doubleVal.isNaN) return const CalcResult.failure('Math domain error');
      if (doubleVal.isInfinite)
        return const CalcResult.failure('Cannot divide by zero');

      return CalcResult.success(doubleVal);
    } on FormatException {
      return const CalcResult.failure('Invalid expression');
    } on RangeError {
      return const CalcResult.failure('Invalid expression');
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('division by zero')) {
        return const CalcResult.failure('Cannot divide by zero');
      }
      if (msg.contains('domain') || msg.contains('nan')) {
        return const CalcResult.failure('Math domain error');
      }
      return const CalcResult.failure('Invalid expression');
    }
  }

  String _normalize(String input) {
    var s = input;
    s = s.replaceAll('×', '*');
    s = s.replaceAll('÷', '/');
    s = s.replaceAll('−', '-');
    s = s.replaceAll('–', '-');
    s = s.replaceAll('—', '-');
    s = s.replaceAll('π', 'pi');
    s = s.replaceAll('φ', 'phi');
    s = s.replaceAll('√', 'sqrt');
    // handle unicode minus
    s = s.replaceAll('\u2212', '-');
    // fancy spaces
    s = s.replaceAll(RegExp(r'\s+'), '');
    // Handle implicit multiplication: 2pi, 2(3), )(, 2sqrt, )sqrt, 2sin
    s = _insertImplicitMultiplication(s);
    return s;
  }

  String _insertImplicitMultiplication(String s) {
    final out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final c = s[i];
      out.write(c);
      if (i + 1 >= s.length) break;
      final n = s[i + 1];
      final isDigitOrDot = RegExp(r'[0-9.]').hasMatch(c);
      final isRightParen = c == ')';
      final isLeftParen = n == '(';
      final isDigit = RegExp(r'[0-9]').hasMatch(n);
      final isLetter = RegExp(r'[a-zA-Z]').hasMatch(n);

      if ((isDigitOrDot || isRightParen) && isLeftParen) {
        out.write('*');
      } else if ((isDigitOrDot || isRightParen) && isLetter) {
        out.write('*');
      } else if (isRightParen && isDigit) {
        out.write('*');
      } else if (c == '!' && (isDigit || isLeftParen || isLetter)) {
        out.write('*');
      }
    }
    return out.toString();
  }

  String _handlePercent(String s) {
    // Replace number% with (number/100)
    // handles 50%, 12.5%, (5+5)%
    var out = s;
    // Simple repeated pass for number%
    final re = RegExp(r'(\d+(?:\.\d+)?)%');
    while (re.hasMatch(out)) {
      out = out.replaceFirstMapped(re, (m) => '(${m.group(1)}/100)');
    }
    // handle )%
    while (out.contains(')%')) {
      final idx = out.indexOf(')%');
      final start = _findMatchingOpenParen(out, idx);
      if (start == -1) break;
      final inner = out.substring(start, idx + 1);
      out = out.replaceRange(start, idx + 2, '($inner/100)');
    }
    return out;
  }

  int _findMatchingOpenParen(String s, int closeIndex) {
    int depth = 0;
    for (int i = closeIndex; i >= 0; i--) {
      if (s[i] == ')') depth++;
      if (s[i] == '(') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  String _handleFactorial(String s) {
    // Supports n! where n is an integer number or parenthesized expression.
    var out = s;
    int guard = 0;
    while (out.contains('!') && guard < 50) {
      guard++;
      final idx = out.indexOf('!');
      if (idx <= 0) break;
      String target;
      int start;
      if (out[idx - 1] == ')') {
        start = _findMatchingOpenParen(out, idx - 1);
        if (start == -1) return out; // let parser fail
        target = out.substring(start, idx);
      } else {
        final prefix = out.substring(0, idx);
        final numMatch = RegExp(r'(\d+(?:\.\d+)?)$').firstMatch(prefix);
        if (numMatch == null) break;
        target = numMatch.group(1)!;
        start = numMatch.start;
      }
      final val = _evalSimple(target);
      if (val == null) {
        throw const FormatException('Invalid factorial');
      }
      if (val < 0 || val != val.roundToDouble()) {
        throw const FormatException(
          'Factorial requires a non-negative integer',
        );
      }
      final n = val.round();
      if (n > 170) throw const FormatException('Factorial too large');
      final fact = _factorial(n);
      out = out.replaceRange(start, idx + 1, fact.toString());
    }
    return out;
  }

  double _factorial(int n) {
    double r = 1;
    for (int i = 2; i <= n; i++) {
      r *= i;
    }
    return r;
  }

  double? _evalSimple(String expr) {
    try {
      final p = GrammarParser();
      final e = p.parse(expr);
      final v = e.evaluate(EvaluationType.REAL, ContextModel());
      if (v is num) return v.toDouble();
      return null;
    } catch (_) {
      return null;
    }
  }

  String _handleTrig(String s, AngleMode mode) {
    var out = s;
    // Normalize inverse trig names to math_expressions names
    out = out.replaceAll('asin(', 'arcsin(');
    out = out.replaceAll('acos(', 'arccos(');
    out = out.replaceAll('atan(', 'arctan(');

    if (mode == AngleMode.rad) return out;

    // Inverse trig: wrap result with (.. * 180/pi)
    out = _wrapFunctionResult(out, 'arcsin', '(180/pi)*');
    out = _wrapFunctionResult(out, 'arccos', '(180/pi)*');
    out = _wrapFunctionResult(out, 'arctan', '(180/pi)*');

    // Direct trig: convert arg to radians: sin(arg) -> sin((arg)*pi/180)
    out = _wrapFunctionArg(out, 'sin', '*pi/180');
    out = _wrapFunctionArg(out, 'cos', '*pi/180');
    out = _wrapFunctionArg(out, 'tan', '*pi/180');
    return out;
  }

  String _wrapFunctionArg(String s, String fn, String suffix) {
    // Replace fn(arg) with fn((arg)suffix) respecting nested parens
    var out = s;
    int searchFrom = 0;
    int guard = 0;
    while (guard < 100) {
      guard++;
      final idx = out.toLowerCase().indexOf('$fn(', searchFrom);
      if (idx == -1) break;
      // make sure it's not part of another name (e.g. asin contains sin)
      if (idx > 0 && RegExp(r'[a-zA-Z0-9_]').hasMatch(out[idx - 1])) {
        searchFrom = idx + 1;
        continue;
      }
      final open = idx + fn.length;
      final close = _findMatchingCloseParen(out, open);
      if (close == -1) break;
      final arg = out.substring(open + 1, close);
      final replacement = '$fn(($arg)$suffix)';
      out = out.replaceRange(idx, close + 1, replacement);
      searchFrom = idx + replacement.length;
    }
    return out;
  }

  String _wrapFunctionResult(String s, String fn, String prefix) {
    var out = s;
    int searchFrom = 0;
    int guard = 0;
    while (guard < 100) {
      guard++;
      final idx = out.toLowerCase().indexOf('$fn(', searchFrom);
      if (idx == -1) break;
      if (idx > 0 && RegExp(r'[a-zA-Z0-9_]').hasMatch(out[idx - 1])) {
        searchFrom = idx + 1;
        continue;
      }
      final open = idx + fn.length;
      final close = _findMatchingCloseParen(out, open);
      if (close == -1) break;
      final inner = out.substring(idx, close + 1);
      final replacement = '($prefix$inner)';
      out = out.replaceRange(idx, close + 1, replacement);
      searchFrom = idx + replacement.length;
    }
    return out;
  }

  int _findMatchingCloseParen(String s, int openIndex) {
    int depth = 0;
    for (int i = openIndex; i < s.length; i++) {
      if (s[i] == '(') depth++;
      if (s[i] == ')') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  String _handleConstantsAndFunctions(String s) {
    var out = s;
    out = out.replaceAll('log10(', 'log(');
    out = _replaceLogBase10(out);
    out = _replaceCbrt(out);
    // constants are bound in context model
    return out;
  }

  String _replaceLogBase10(String s) {
    // Convert log(x) (single argument) to log base 10.
    // math_expressions 2.x treats log as natural log, so use ln(x)/ln(10).
    // If log has two args log(base, x), convert to ln(x)/ln(base).
    var out = s;
    int searchFrom = 0;
    int guard = 0;
    while (guard < 100) {
      guard++;
      final idx = out.toLowerCase().indexOf('log(', searchFrom);
      if (idx == -1) break;
      if (idx > 0 && RegExp(r'[a-zA-Z0-9_]').hasMatch(out[idx - 1])) {
        searchFrom = idx + 1;
        continue;
      }
      final open = idx + 3;
      final close = _findMatchingCloseParen(out, open);
      if (close == -1) break;
      final args = out.substring(open + 1, close);
      final comma = _findTopLevelComma(args);
      String replacement;
      if (comma == -1) {
        replacement = '(ln($args)/ln(10))';
      } else {
        final base = args.substring(0, comma).trim();
        final val = args.substring(comma + 1).trim();
        replacement = '(ln($val)/ln($base))';
      }
      out = out.replaceRange(idx, close + 1, replacement);
      searchFrom = idx + replacement.length;
    }
    return out;
  }

  int _findTopLevelComma(String s) {
    int depth = 0;
    for (int i = 0; i < s.length; i++) {
      final c = s[i];
      if (c == '(') depth++;
      if (c == ')') depth--;
      if (c == ',' && depth == 0) return i;
    }
    return -1;
  }

  String _replaceCbrt(String s) {
    var out = s;
    int guard = 0;
    while (out.contains('cbrt(') && guard < 50) {
      guard++;
      final idx = out.indexOf('cbrt(');
      final open = idx + 4;
      final close = _findMatchingCloseParen(out, open);
      if (close == -1) break;
      final arg = out.substring(open + 1, close);
      out = out.replaceRange(idx, close + 1, 'nrt(3,($arg))');
    }
    return out;
  }
}
