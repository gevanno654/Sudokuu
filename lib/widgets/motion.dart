import 'package:flutter/material.dart';

import '../core/app_motion.dart';

/// Shows a dialog with a soft fade, scale, and rise transition.
Future<T?> showAppDialog<T extends Object?>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final barrierLabel =
      MaterialLocalizations.of(context).modalBarrierDismissLabel;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: Colors.black54,
    transitionDuration: AppMotion.enter,
    pageBuilder: (dialogContext, _, _) =>
        SafeArea(child: builder(dialogContext)),
    transitionBuilder: (_, animation, _, child) {
      final fade = animation.drive(CurveTween(curve: Curves.easeOut));
      final scale = animation.drive(
        Tween<double>(begin: 0.9, end: 1.0)
            .chain(CurveTween(curve: AppMotion.emphasized)),
      );
      final rise = animation.drive(
        Tween<Offset>(begin: const Offset(0, 0.045), end: Offset.zero)
            .chain(CurveTween(curve: AppMotion.emphasized)),
      );
      return FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: rise,
          child: ScaleTransition(scale: scale, child: child),
        ),
      );
    },
  );
}

/// Fades and slides its child in, optionally after a short [delay].
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 280),
    this.slide = 14,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double slide;

  @override
  Widget build(BuildContext context) {
    final total = delay + duration;
    final totalMicros = total.inMicroseconds;
    final start = totalMicros == 0 ? 0.0 : delay.inMicroseconds / totalMicros;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: AppMotion.emphasized),
      builder: (context, value, child) {
        final t = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * slide),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Scales its child in with a small, springy pop.
class PopIn extends StatelessWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = const Duration(milliseconds: 90),
    this.duration = const Duration(milliseconds: 460),
    this.scaleFrom = 0.55,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    final total = delay + duration;
    final totalMicros = total.inMicroseconds;
    final start = totalMicros == 0 ? 0.0 : delay.inMicroseconds / totalMicros;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutBack),
      builder: (context, value, child) {
        return Transform.scale(
          scale: scaleFrom + (1 - scaleFrom) * value,
          child: child,
        );
      },
      child: child,
    );
  }
}

/// Adds a soft press-down scale to its child without competing for gestures.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.97,
    this.duration = AppMotion.fast,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;
  final Duration duration;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (value && !widget.enabled) return;
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed && widget.enabled ? widget.pressedScale : 1.0,
        duration: widget.duration,
        curve: AppMotion.emphasized,
        child: widget.child,
      ),
    );
  }
}
