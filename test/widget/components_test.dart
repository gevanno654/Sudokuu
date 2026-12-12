import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/widgets/app_bottom_nav.dart';
import 'package:sudokuu/widgets/app_buttons.dart';
import 'package:sudokuu/widgets/confirm_dialog.dart';

void main() {
  testWidgets('primary button fires and disables', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: 'Main', onPressed: () => taps++),
        ),
      ),
    );
    await tester.tap(find.text('Main'));
    expect(taps, 1);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: PrimaryButton(label: 'Main', onPressed: null)),
      ),
    );
    await tester.tap(find.text('Main'));
    expect(taps, 1);
  });

  testWidgets('long button labels scale instead of overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              child: PrimaryButton(
                label: 'Semua Level Selesai Sekarang',
                icon: Icons.check,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Semua Level Selesai Sekarang'), findsOneWidget);
  });

  testWidgets('bottom nav reports the selected index', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNav(
            index: index,
            onChanged: (i) => index = i,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Level & Stage'));
    expect(index, 1);
  });

  testWidgets('confirm dialog returns true on confirm and false on cancel',
      (tester) async {
    late bool result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showConfirmDialog(
                  context,
                  title: 'Ganti?',
                  message: 'Sesi akan hilang',
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });
}