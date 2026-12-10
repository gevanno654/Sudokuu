import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/widgets/app_logo.dart';

void main() {
  testWidgets('logo renders the 3x3 mark', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AppLogo(size: 96, showNumbers: true))),
    );
    expect(find.text('9'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
  });
}
