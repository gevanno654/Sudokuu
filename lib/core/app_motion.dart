import 'package:flutter/material.dart';

/// Shared motion tokens for Sudokuu's transitions and micro-interactions.
abstract final class AppMotion {
  /// State changes such as selections, presses, and toggles.
  static const Duration fast = Duration(milliseconds: 110);

  /// Content entering the screen, dialogs, and sheets.
  static const Duration enter = Duration(milliseconds: 220);

  /// Content leaving.
  static const Duration exit = Duration(milliseconds: 150);

  /// Bottom sheet rise and dismiss.
  static const Duration sheet = Duration(milliseconds: 320);

  /// Full page route transitions.
  static const Duration page = Duration(milliseconds: 280);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
}

/// Fade + gentle rise + soft depth when a page route enters or leaves.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.page;

  @override
  Duration get reverseTransitionDuration => AppMotion.enter;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final fade = animation.drive(CurveTween(curve: Curves.easeOut));
    final slide = animation.drive(
      Tween<Offset>(begin: const Offset(0, 0.035), end: Offset.zero)
          .chain(CurveTween(curve: AppMotion.emphasized)),
    );
    final depth = secondaryAnimation.drive(
      Tween<double>(begin: 1.0, end: 0.97)
          .chain(CurveTween(curve: AppMotion.emphasized)),
    );
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: ScaleTransition(scale: depth, child: child),
      ),
    );
  }
}
