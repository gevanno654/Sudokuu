import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../widgets/app_icon_button.dart';
import '../../../widgets/points_badge.dart';

/// Settings, monthly points pill, and pause.
class GameTopBar extends StatelessWidget {
  const GameTopBar({
    super.key,
    required this.onPause,
    required this.onSettings,
    required this.monthlyPoints,
  });

  final VoidCallback onPause;
  final VoidCallback onSettings;
  final int monthlyPoints;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          AppIconButton(
            icon: Icons.settings,
            tooltip: 'Pengaturan',
            onPressed: onSettings,
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: PointsBadge(
                  label: '${formatNumber(monthlyPoints)} Poin Bulan Ini',
                ),
              ),
            ),
          ),
          AppIconButton(
            icon: Icons.pause,
            tooltip: 'Jeda Permainan',
            onPressed: onPause,
          ),
        ],
      ),
    );
  }
}