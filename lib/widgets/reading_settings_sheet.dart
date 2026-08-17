import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_language.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import '../state/providers.dart';
import 'arabic_text.dart';

/// Quick reading controls reachable from the dua screen: text sizes,
/// transliteration toggle and translation language.
class ReadingSettingsSheet extends ConsumerWidget {
  const ReadingSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) => const ReadingSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.readingSettings,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: notifier.resetReadingSettings,
                  child: Text(l10n.resetToDefaults),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ArabicText(
                // Bismillah, shown as a live preview of the chosen text size.
                'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ',
                fontSize: settings.arabicFontSize,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
            const SizedBox(height: 12),
            _SliderRow(
              icon: Icons.format_size_rounded,
              label: l10n.arabicFontSize,
              value: settings.arabicFontSize,
              min: AppSettings.minArabicFontSize,
              max: AppSettings.maxArabicFontSize,
              onChanged: notifier.setArabicFontSize,
            ),
            _SliderRow(
              icon: Icons.text_fields_rounded,
              label: l10n.translationFontSize,
              value: settings.translationFontSize,
              min: AppSettings.minTranslationFontSize,
              max: AppSettings.maxTranslationFontSize,
              onChanged: notifier.setTranslationFontSize,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: settings.showTransliteration,
              onChanged: notifier.setShowTransliteration,
              title: Text(l10n.showTransliteration),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.settingsTranslationLanguage,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: <Widget>[
                for (final language in AppLanguage.translationOptions)
                  ChoiceChip(
                    label: Text(languageLabel(l10n, language)),
                    selected: settings.translationLanguage == language,
                    onSelected: (_) => notifier.setTranslationLanguage(language),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
            Text('${value.round()}'),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: (max - min).round(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Localized name of a language, used by chips and settings rows.
String languageLabel(AppLocalizations l10n, AppLanguage language) {
  switch (language) {
    case AppLanguage.kyrgyz:
      return l10n.languageKyrgyz;
    case AppLanguage.arabic:
      return l10n.languageArabic;
    case AppLanguage.russian:
      return l10n.languageRussian;
    case AppLanguage.english:
      return l10n.languageEnglish;
  }
}
