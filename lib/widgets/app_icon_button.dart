import 'package:flutter/material.dart';

import '../core/app_motion.dart';

/// 40x40 circular icon action with a soft press scale.
class AppIconButton extends StatefulWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool filled;

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background =
        widget.filled ? scheme.primary : scheme.surfaceContainerLowest;
    final foreground = widget.filled ? scheme.onPrimary : scheme.onSurface;

    final button = AnimatedScale(
      scale: _pressed ? 0.95 : 1,
      duration: AppMotion.fast,
      curve: AppMotion.emphasized,
      child: Material(
        color: background,
        shape: CircleBorder(
          side: BorderSide(
            color: widget.filled ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onPressed,
          onTapDown:
              widget.onPressed == null ? null : (_) => _setPressed(true),
          onTapUp: widget.onPressed == null ? null : (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(widget.icon, size: 20, color: foreground),
          ),
        ),
      ),
    );

    if (widget.tooltip == null) return button;
    return Tooltip(message: widget.tooltip!, child: button);
  }
}