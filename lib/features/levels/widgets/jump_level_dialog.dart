import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_constants.dart';
import '../../../widgets/app_buttons.dart';
import '../../../widgets/motion.dart';

/// Asks for a level number and returns it, or null when dismissed.
///
/// Invalid input keeps the dialog open with an inline error.
Future<int?> showJumpLevelDialog(
  BuildContext context, {
  required int initialLevel,
}) {
  return showAppDialog<int>(
    context: context,
    builder: (dialogContext) => _JumpLevelDialog(initialLevel: initialLevel),
  );
}

class _JumpLevelDialog extends StatefulWidget {
  const _JumpLevelDialog({required this.initialLevel});

  final int initialLevel;

  @override
  State<_JumpLevelDialog> createState() => _JumpLevelDialogState();
}

class _JumpLevelDialogState extends State<_JumpLevelDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.initialLevel}',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value < 1 || value > kLevelCount) {
      setState(() => _error = 'Masukkan level 1 sampai $kLevelCount');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Lompat ke Level', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                'Pilih level yang ingin dimainkan. Level terkunci tetap bisa '
                'dilihat, tetapi belum bisa dimainkan.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('jump-input'),
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Nomor level',
                  errorText: _error,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kRadiusMd),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Batal',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(label: 'Buka', onPressed: _submit),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
