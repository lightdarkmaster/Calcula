import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:calcula/database/app_database.dart';
import 'package:calcula/shared/models/calculation_entry.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDown(() async {
    await AppDatabase.instance.clearHistory();
  });

  test('insert and read history', () async {
    await AppDatabase.instance.clearHistory();
    await AppDatabase.instance.insertHistory(
      CalculationEntry(
        expression: '2+2',
        result: '4',
        calculationMode: 'standard',
        angleMode: 'deg',
        createdAt: DateTime.now(),
      ),
    );

    final items = await AppDatabase.instance.getHistory();
    expect(items.length, 1);
    expect(items.first.expression, '2+2');
    expect(items.first.result, '4');
  });

  test('delete history entry', () async {
    await AppDatabase.instance.clearHistory();
    await AppDatabase.instance.insertHistory(
      CalculationEntry(
        expression: '1+1',
        result: '2',
        calculationMode: 'standard',
        angleMode: 'deg',
        createdAt: DateTime.now(),
      ),
    );
    final items = await AppDatabase.instance.getHistory();
    expect(items.isNotEmpty, true);
    await AppDatabase.instance.deleteHistory(items.first.id!);
    final after = await AppDatabase.instance.getHistory();
    expect(after.where((e) => e.expression == '1+1').isEmpty, true);
  });

  test('save and read settings', () async {
    await AppDatabase.instance.setSetting('theme_mode', 'light');
    final value = await AppDatabase.instance.getSetting('theme_mode');
    expect(value, 'light');
  });

  test('clear history', () async {
    await AppDatabase.instance.insertHistory(
      CalculationEntry(
        expression: '9*9',
        result: '81',
        calculationMode: 'standard',
        angleMode: 'deg',
        createdAt: DateTime.now(),
      ),
    );
    await AppDatabase.instance.clearHistory();
    final items = await AppDatabase.instance.getHistory();
    expect(items, isEmpty);
  });
}
