import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_language.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_settings.dart';
import '../../state/providers.dart';
import '../../widgets/reading_settings_sheet.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final bundle = ref.watch(contentProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          _GroupLabel(l10n.settingsLanguageGroup),
          ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(l10n.settingsAppLanguage),
            subtitle: Text(
              settings.interfaceLanguage == null
                  ? l10n.languageSystem
                  : languageLabel(l10n, settings.interfaceLanguage!),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickInterfaceLanguage(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_rounded),
            title: Text(l10n.settingsTranslationLanguage),
            subtitle: Text(languageLabel(l10n, settings.translationLanguage)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _pickTranslationLanguage(context, ref),
          ),
          const Divider(),
          _GroupLabel(l10n.settingsAppearanceGroup),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<AppThemeChoice>(
              segments: <ButtonSegment<AppThemeChoice>>[
                ButtonSegment<AppThemeChoice>(
                  value: AppThemeChoice.system,
                  icon: const Icon(Icons.brightness_auto_rounded),
                  tooltip: l10n.themeSystem,
                ),
                ButtonSegment<AppThemeChoice>(
                  value: AppThemeChoice.light,
                  icon: const Icon(Icons.light_mode_rounded),
                  tooltip: l10n.themeLight,
                ),
                ButtonSegment<AppThemeChoice>(
                  value: AppThemeChoice.sepia,
                  icon: const Icon(Icons.local_cafe_rounded),
                  tooltip: l10n.themeSepia,
                ),
                ButtonSegment<AppThemeChoice>(
                  value: AppThemeChoice.dark,
                  icon: const Icon(Icons.dark_mode_rounded),
                  tooltip: l10n.themeDark,
                ),
              ],
              selected: <AppThemeChoice>{settings.themeChoice},
              showSelectedIcon: false,
              onSelectionChanged: (Set<AppThemeChoice> selection) =>
                  notifier.setThemeChoice(selection.first),
            ),
          ),
          const Divider(),
          _GroupLabel(l10n.settingsReadingGroup),
          ListTile(
            leading: const Icon(Icons.format_size_rounded),
            title: Text(l10n.readingSettings),
            subtitle: Text(
              '${settings.arabicFontSize.round()} / '
              '${settings.translationFontSize.round()}',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => ReadingSettingsSheet.show(context),
          ),
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.abc_rounded),
            value: settings.showTransliteration,
            onChanged: notifier.setShowTransliteration,
            title: Text(l10n.showTransliteration),
          ),
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.screen_lock_portrait_rounded),
            value: settings.keepScreenOn,
            onChanged: notifier.setKeepScreenOn,
            title: Text(l10n.keepScreenOn),
          ),
          const Divider(),
          _GroupLabel(l10n.settingsAboutGroup),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l10n.aboutVersion),
            subtitle: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (
                BuildContext context,
                AsyncSnapshot<PackageInfo> snapshot,
              ) {
                final info = snapshot.data;
                return Text(
                  info == null ? '—' : '${info.version} (${info.buildNumber})',
                );
              },
            ),
          ),
          if (bundle?.contentSource != null)
            ListTile(
              leading: const Icon(Icons.source_outlined),
              title: Text(l10n.aboutContentSource),
              subtitle: Text(bundle!.contentSource!),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Text(
              '${l10n.appTitle} · ${l10n.appSubtitle}',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickInterfaceLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(settingsProvider).interfaceLanguage;
    final selected = await showModalBottomSheet<_LanguageChoice>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _ChoiceRow(
              label: l10n.languageSystem,
              selected: current == null,
              onTap: () =>
                  Navigator.of(context).pop(const _LanguageChoice(null)),
            ),
            for (final language in AppLanguage.values)
              _ChoiceRow(
                label: languageLabel(l10n, language),
                selected: current == language,
                onTap: () =>
                    Navigator.of(context).pop(_LanguageChoice(language)),
              ),
          ],
        ),
      ),
    );
    if (selected == null) return;
    await ref
        .read(settingsProvider.notifier)
        .setInterfaceLanguage(selected.language);
  }

  Future<void> _pickTranslationLanguage(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(settingsProvider).translationLanguage;
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final language in AppLanguage.translationOptions)
              _ChoiceRow(
                label: languageLabel(l10n, language),
                selected: current == language,
                onTap: () => Navigator.of(context).pop(language),
              ),
          ],
        ),
      ),
    );
    if (selected == null) return;
    await ref.read(settingsProvider.notifier).setTranslationLanguage(selected);
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(label),
      onTap: onTap,
      trailing: selected
          ? Icon(Icons.check_rounded, color: scheme.primary)
          : const SizedBox(width: 24),
    );
  }
}

/// Wraps a nullable language so "system default" can take part in a radio
/// group with value equality.
class _LanguageChoice {
  const _LanguageChoice(this.language);

  final AppLanguage? language;

  @override
  bool operator ==(Object other) =>
      other is _LanguageChoice && other.language == language;

  @override
  int get hashCode => language?.hashCode ?? 0;
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
