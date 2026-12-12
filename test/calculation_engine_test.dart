import 'package:flutter_test/flutter_test.dart';
import 'package:calcula/services/calculation_engine.dart';
import 'package:calcula/shared/models/app_settings.dart';

void main() {
  const engine = CalculationEngine();

  group('Basic operations', () {
    test('addition', () {
      final r = engine.evaluate('2+3');
      expect(r.value, 5);
    });

    test('subtraction', () {
      final r = engine.evaluate('10-4');
      expect(r.value, 6);
    });

    test('multiplication', () {
      final r = engine.evaluate('6×7');
      expect(r.value, 42);
    });

    test('division', () {
      final r = engine.evaluate('15÷3');
      expect(r.value, 5);
    });

    test('operator precedence', () {
      final r = engine.evaluate('2+3×4');
      expect(r.value, 14);
    });

    test('nested parentheses', () {
      final r = engine.evaluate('(2+3)×(4+1)');
      expect(r.value, 25);
    });

    test('decimal', () {
      final r = engine.evaluate('0.1+0.2');
      expect(r.value, closeTo(0.3, 0.0000001));
    });

    test('percentage', () {
      final r = engine.evaluate('50%');
      expect(r.value, closeTo(0.5, 0.0000001));
    });
  });

  group('Scientific functions', () {
    test('sin in degrees', () {
      final r = engine.evaluate('sin(30)', angleMode: AngleMode.deg);
      expect(r.value, closeTo(0.5, 0.000001));
    });

    test('cos in degrees', () {
      final r = engine.evaluate('cos(60)', angleMode: AngleMode.deg);
      expect(r.value, closeTo(0.5, 0.000001));
    });

    test('tan in degrees', () {
      final r = engine.evaluate('tan(45)', angleMode: AngleMode.deg);
      expect(r.value, closeTo(1.0, 0.000001));
    });

    test('sin in radians', () {
      final r = engine.evaluate('sin(pi/2)', angleMode: AngleMode.rad);
      expect(r.value, closeTo(1.0, 0.000001));
    });

    test('asin in degrees', () {
      final r = engine.evaluate('asin(0.5)', angleMode: AngleMode.deg);
      expect(r.value, closeTo(30, 0.0001));
    });

    test('log base 10', () {
      final r = engine.evaluate('log(100)');
      expect(r.value, closeTo(2, 0.000001));
    });

    test('ln', () {
      final r = engine.evaluate('ln(e)');
      expect(r.value, closeTo(1, 0.000001));
    });

    test('sqrt', () {
      final r = engine.evaluate('sqrt(81)');
      expect(r.value, closeTo(9, 0.000001));
    });

    test('power', () {
      final r = engine.evaluate('2^8');
      expect(r.value, closeTo(256, 0.000001));
    });

    test('factorial', () {
      final r = engine.evaluate('5!');
      expect(r.value, 120);
    });

    test('constants pi and e', () {
      final r = engine.evaluate('pi');
      expect(r.value, closeTo(3.1415926535, 0.000001));
      final r2 = engine.evaluate('e');
      expect(r2.value, closeTo(2.7182818284, 0.000001));
    });

    test('nested expression', () {
      final r = engine.evaluate('sqrt((3^2)+(4^2))');
      expect(r.value, closeTo(5, 0.000001));
    });
  });

  group('Errors', () {
    test('division by zero', () {
      final r = engine.evaluate('5÷0');
      expect(r.isSuccess, false);
    });

    test('invalid expression', () {
      final r = engine.evaluate('2++3');
      expect(r.isSuccess, false);
    });

    test('empty expression', () {
      final r = engine.evaluate('');
      expect(r.isSuccess, false);
    });

    test('factorial domain', () {
      final r = engine.evaluate('(-1)!');
      expect(r.isSuccess, false);
    });
  });
}
