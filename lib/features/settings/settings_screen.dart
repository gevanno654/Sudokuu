import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon_button.dart';
import 'how_to_play_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final settings = app.settings;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Row(
              children: [
                AppIconButton(
                  icon: Icons.arrow_back,
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 12),
                Text('Pengaturan', style: theme.textTheme.headlineMedium),
              ],
            ),
            const SizedBox(height: 24),
            _Group(
              title: 'Suara & Tampilan',
              children: [
                _SwitchRow(
                  icon: Icons.volume_up,
                  title: 'Efek Suara',
                  value: settings.sound,
                  onChanged: (value) => app.updateSettings(
                    settings.copyWith(sound: value),
                  ),
                ),
                _SwitchRow(
                  icon: Icons.vibration,
                  title: 'Getar Sentuhan',
                  value: settings.haptics,
                  onChanged: (value) => app.updateSettings(
                    settings.copyWith(haptics: value),
                  ),
                ),
                _SwitchRow(
                  icon: Icons.dark_mode,
                  title: 'Mode Gelap',
                  value: settings.darkMode,
                  onChanged: (value) => app.updateSettings(
                    settings.copyWith(darkMode: value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Group(
              title: 'Bantuan Permainan',
              children: [
                _SwitchRow(
                  title: 'Sorot Angka Sama',
                  description: 'Tandai semua angka yang sama di papan',
                  value: settings.highlightSame,
                  onChanged: (value) => app.updateSettings(
                    settings.copyWith(highlightSame: value),
                  ),
                ),
                _SwitchRow(
                  title: 'Hapus Catatan Otomatis',
                  description: 'Bersihkan catatan saat angka terisi',
                  value: settings.autoClearNotes,
                  onChanged: (value) => app.updateSettings(
                    settings.copyWith(autoClearNotes: value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Group(
              title: 'Tentang Sudokuu',
              children: [
                _LinkRow(
                  title: 'Cara Bermain Sudoku',
                  onTap: () => showHowToPlaySheet(context),
                ),
                _InfoRow(title: 'Versi Aplikasi', value: 'v$kAppVersion'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.description,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  if (description != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
          Text(
            value,
            style: theme.textTheme.labelMedium?.copyWith(
              fontFamily: 'SourceCodePro',
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}