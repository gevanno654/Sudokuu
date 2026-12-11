import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/app.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('framework strings follow the Indonesian locale', (tester) async {
    final app = await testApp();
    await tester.pumpWidget(
      SudokuuApp(
        appState: app,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) =>
                        Scaffold(appBar: AppBar(title: const Text('Halaman'))),
                  ),
                ),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Kembali'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
  });
}
