import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sudokuu/app.dart';
import 'package:sudokuu/features/shell/main_shell.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('splash advances to the main shell', (tester) async {
    final app = await testApp();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: app,
        child: SudokuuApp(appState: app),
      ),
    );
    expect(find.text('Sudokuu'), findsOneWidget);
    expect(find.byType(MainShell), findsNothing);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('Poin Bulan Ini'), findsOneWidget);
    expect(find.byType(MainShell), findsOneWidget);
  });
}
