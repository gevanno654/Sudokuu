import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// Pill showing points or another gold-accented value.
class PointsBadge extends StatelessWidget {
  const PointsBadge({
    super.key,
    required this.label,
    this.icon = Icons.stars,
    this.gold = true,
  });

  final String label;
  final IconData icon;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = theme.extension<AppColors>();
    final goldBackground = colors?.goldContainer ?? scheme.secondaryContainer;
    final goldForeground = colors?.onGoldContainer ?? scheme.onSecondaryContainer;
    final background = gold ? goldBackground : scheme.secondaryContainer;
    final foreground = gold ? goldForeground : scheme.onSecondaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}