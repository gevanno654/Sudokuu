import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/app_logo.dart';
import '../shell/main_shell.dart';

/// Brand moment shown while the app boots, then replaced by the main shell.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), _openShell);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _openShell() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => const MainShell(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 96, showNumbers: true),
            const SizedBox(height: 24),
            Text('Sudokuu', style: theme.textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(
              'Sudoku harian ala nusantara',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
