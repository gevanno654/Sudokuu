import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sudokuu/core/app_colors.dart';
import 'package:sudokuu/core/app_theme.dart';

void main() {
  testWidgets('light theme exposes design tokens and display style', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: const SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    final theme = Theme.of(context);
    expect(theme.colorScheme.primary, const Color(0xFF004AC6));
    expect(theme.colorScheme.surface, const Color(0xFFFAF8FF));
    expect(theme.colorScheme.error, const Color(0xFFBA1A1A));
    expect(AppColors.of(context).gold, const Color(0xFFD97706));
    expect(AppColors.of(context).playerDigit, const Color(0xFF2563EB));
    expect(AppColors.of(context).flashContainer, const Color(0xFF345DAF));
    expect(theme.textTheme.displayMedium!.fontSize, 32);
    expect(theme.textTheme.displayMedium!.fontWeight, FontWeight.w800);
  });

  testWidgets('dark theme uses the dark palette', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.dark, home: const SizedBox()));
    final context = tester.element(find.byType(SizedBox));
    final theme = Theme.of(context);
    expect(theme.colorScheme.surface, const Color(0xFF11131B));
    expect(theme.colorScheme.primary, const Color(0xFFB4C5FF));
    expect(AppColors.of(context).playerDigit, const Color(0xFF8AB4F8));
    expect(AppColors.of(context).flashContainer, const Color(0xFF345DAF));
  });
}
