import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/widgets/loading_overlay.dart';

void main() {
  testWidgets('overlay blocks back and is removed when work finishes', (
    tester,
  ) async {
    late Future<int> work;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () {
                work = withLoadingOverlay(context, () async {
                  await Future<void>.delayed(
                    const Duration(milliseconds: 1000),
                  );
                  return 7;
                });
              },
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(LoadingOverlay), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.byType(LoadingOverlay),
      findsOneWidget,
      reason: 'back must not dismiss the loading scrim',
    );

    await tester.pump(const Duration(milliseconds: 600));
    expect(await work, 7);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(LoadingOverlay), findsNothing);
  });
}
