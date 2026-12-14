import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/core/formatters.dart';
import 'package:sudokuu/features/settings/settings_screen.dart';

import '../helpers/test_app.dart';

void main() {
  test('formatters match Indonesian conventions', () {
    expect(formatNumber(1450), '1.450');
    expect(formatDuration(402), '06:42');
    expect(formatDuration(3723), '1:02:03');
    expect(monthLabel(DateTime(2026, 12, 10)), 'Desember 2026');
  });

  testWidgets('toggling dark mode updates settings and theme', (tester) async {
    final app = await testApp();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    expect(app.settings.darkMode, isFalse);
    await tester.tap(find.text('Mode Gelap'));
    await tester.pumpAndSettle();
    expect(app.settings.darkMode, isTrue);
  });

  testWidgets('settings no longer offer auto-clear or how-to-play', (tester) async {
    final app = await testApp();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    expect(find.text('Hapus Catatan Otomatis'), findsNothing);
    expect(find.text('Cara Bermain Sudoku'), findsNothing);
    expect(find.text('Sorot Angka Sama'), findsOneWidget);
    expect(find.text('Versi Aplikasi'), findsOneWidget);
  });
}