import 'package:flutter/material.dart';

import '../../../core/app_constants.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../state/game_controller.dart';
import '../../../widgets/app_buttons.dart';
import '../../../widgets/confirm_dialog.dart';
import '../../../widgets/motion.dart';

/// Centered pause card with a session summary and resume/exit actions.
///
/// The dialog cannot be dismissed by tapping outside or pressing back; the
/// player must resume or confirm leaving.
Future<void> showPauseSheet(
  BuildContext context, {
  required GameController controller,
  required VoidCallback onExit,
}) async {
  await showAppDialog<Object?>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      return PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadiusXl),
          ),
          insetPadding: const EdgeInsets.all(kPageMargin),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: PopIn(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.pause,
                          size: 28,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Permainan Dijeda',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Waktu dihentikan sementara',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(kRadiusLg),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _Summary(
                            label: 'Kesulitan',
                            value: controller.difficulty.label,
                          ),
                        ),
                        _Divider(color: scheme.outlineVariant),
                        Expanded(
                          child: _Summary(
                            label: 'Waktu',
                            value: formatDuration(controller.elapsedSeconds),
                            mono: true,
                          ),
                        ),
                        _Divider(color: scheme.outlineVariant),
                        Expanded(
                          child: _Summary(
                            label: 'Kesalahan',
                            value: '${controller.mistakes} / $kMaxMistakes',
                            mono: true,
                            color: scheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Lanjutkan Permainan',
                    icon: Icons.play_arrow,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                  const SizedBox(height: 8),
                  DangerOutlineButton(
                    label: 'Keluar ke Main Menu',
                    icon: Icons.home,
                    onPressed: () async {
                      final confirmed = await showConfirmDialog(
                        dialogContext,
                        title: 'Keluar ke Main Menu?',
                        message:
                            'Progres permainan ini tersimpan dan bisa dilanjutkan '
                            'dari menu utama.',
                        confirmLabel: 'Keluar',
                      );
                      if (!confirmed || !dialogContext.mounted) return;
                      Navigator.of(dialogContext).pop();
                      onExit();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.label,
    required this.value,
    this.mono = false,
    this.color,
  });

  final String label;
  final String value;
  final bool mono;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = mono
        ? AppTextStyles.mono.copyWith(
            color: color ?? theme.colorScheme.onSurface,
          )
        : theme.textTheme.labelLarge;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: valueStyle),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 36,
      color: color,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
