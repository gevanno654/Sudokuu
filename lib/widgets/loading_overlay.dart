import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_motion.dart';
import 'app_logo.dart';

/// Full-screen scrim with a pulsing logo while a puzzle is prepared.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, this.message = 'Menyiapkan puzzle…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _PulsingLogo(),
              const SizedBox(height: 20),
              Text(
                message,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingLogo extends StatefulWidget {
  const _PulsingLogo();

  @override
  State<_PulsingLogo> createState() => _PulsingLogoState();
}

class _PulsingLogoState extends State<_PulsingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: const AppLogo(size: 72, showNumbers: true),
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Opacity(
          opacity: 0.45 + 0.55 * t,
          child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
        );
      },
    );
  }
}

/// Shows the loading scrim while [work] runs and always removes it afterwards.
///
/// The scrim blocks back navigation, and it is removed by route identity so a
/// stray pop can never dismiss the screen underneath it.
Future<T> withLoadingOverlay<T>(
  BuildContext context,
  Future<T> Function() work,
) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = PageRouteBuilder<void>(
    opaque: false,
    barrierDismissible: false,
    transitionDuration: AppMotion.enter,
    reverseTransitionDuration: AppMotion.exit,
    pageBuilder: (_, _, _) => const LoadingOverlay(),
    transitionsBuilder: (_, animation, _, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
  unawaited(navigator.push<void>(route));
  try {
    return await work();
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}
