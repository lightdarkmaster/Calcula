import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:calcula/app/app.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App renders calculator screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalculaApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('AC'), findsOneWidget);
    expect(find.text('='), findsOneWidget);
  });
}
