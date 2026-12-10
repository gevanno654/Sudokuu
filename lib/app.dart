import 'package:flutter/material.dart';

import 'core/app_theme.dart';

class SudokuuApp extends StatelessWidget {
  const SudokuuApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sudokuu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: home,
    );
  }
}