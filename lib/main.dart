import 'package:flutter/material.dart';

import 'app.dart';
import 'widgets/app_logo.dart';

void main() {
  runApp(
    const SudokuuApp(
      home: Scaffold(
        body: Center(child: AppLogo(size: 96, showNumbers: true)),
      ),
    ),
  );
}