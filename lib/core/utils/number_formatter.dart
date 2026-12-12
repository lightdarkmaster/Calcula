import 'package:intl/intl.dart';

class NumberFormatter {
  static String formatResult(
    double value, {
    int precision = 10,
    bool useThousandsSeparator = true,
    bool scientificNotation = false,
  }) {
    if (value.isNaN) return 'Error';
    if (value.isInfinite) return '∞';

    // Clean -0
    if (value == 0) value = 0;

    final abs = value.abs();
    final useSci =
        scientificNotation || (abs != 0 && (abs >= 1e12 || abs < 1e-6));

    if (useSci) {
      return _formatScientific(value, precision);
    }

    // Round to precision
    final rounded = _roundToPrecision(value, precision);
    // Avoid floating artifacts
    String text;
    if (rounded == rounded.roundToDouble() && abs < 1e15) {
      text = rounded.toInt().toString();
    } else {
      text = rounded.toStringAsFixed(precision);
      text = _trimTrailingZeros(text);
    }

    if (!useThousandsSeparator) return text;
    return _applyThousandsSeparator(text);
  }

  static double _roundToPrecision(double value, int precision) {
    if (value.isInfinite || value.isNaN) return value;
    final factor = _pow10(precision.clamp(0, 15));
    return (value * factor).roundToDouble() / factor;
  }

  static double _pow10(int n) {
    double r = 1;
    for (int i = 0; i < n; i++) {
      r *= 10;
    }
    return r;
  }

  static String _trimTrailingZeros(String s) {
    if (!s.contains('.')) return s;
    var out = s;
    while (out.endsWith('0')) {
      out = out.substring(0, out.length - 1);
    }
    if (out.endsWith('.')) {
      out = out.substring(0, out.length - 1);
    }
    return out;
  }

  static String _applyThousandsSeparator(String s) {
    final negative = s.startsWith('-');
    var raw = negative ? s.substring(1) : s;
    String decimalPart = '';
    if (raw.contains('.')) {
      final parts = raw.split('.');
      raw = parts[0];
      decimalPart = '.${parts[1]}';
    }
    final formatter = NumberFormat('#,###', 'en_US');
    final intVal = int.tryParse(raw);
    final formattedInt = intVal == null ? raw : formatter.format(intVal);
    return '${negative ? '-' : ''}$formattedInt$decimalPart';
  }

  static String _formatScientific(double value, int precision) {
    final expStr = value.toStringAsExponential(precision.clamp(1, 12));
    // normalize e+0
    final parts = expStr.split('e');
    if (parts.length != 2) return expStr;
    final mantissa = _trimTrailingZeros(parts[0]);
    final exp = int.tryParse(parts[1]) ?? 0;
    return '$mantissa×10^$exp';
  }
}
