import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_motion.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/motion.dart';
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
        transitionDuration: AppMotion.page,
        reverseTransitionDuration: AppMotion.exit,
        pageBuilder: (_, _, _) => const MainShell(),
        transitionsBuilder: (_, animation, _, child) {
          final fade = animation.drive(CurveTween(curve: Curves.easeOut));
          final scale = animation.drive(
            Tween<double>(begin: 0.97, end: 1.0)
                .chain(CurveTween(curve: AppMotion.emphasized)),
          );
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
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
            FadeSlideIn(
              duration: const Duration(milliseconds: 460),
              slide: 0,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 560),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 0.8 + 0.2 * value,
                    child: child,
                  );
                },
                child: const AppLogo(size: 96, showNumbers: true),
              ),
            ),
            const SizedBox(height: 24),
            FadeSlideIn(
              delay: const Duration(milliseconds: 120),
              child: Text('Sudokuu', style: theme.textTheme.displayMedium),
            ),
            const SizedBox(height: 8),
            FadeSlideIn(
              delay: const Duration(milliseconds: 220),
              child: Text(
                'Sudoku harian ala nusantara',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
