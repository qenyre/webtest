import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/app_language.dart';
import '../../core/text_utils.dart';
import '../../data/models/dua.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_settings.dart';
import '../../state/providers.dart';
import '../../widgets/arabic_text.dart';
import '../../widgets/reading_settings_sheet.dart';
import 'audio_player_bar.dart';

/// Reader screen. Swiping left/right moves through the list the reader came
/// from (a section, the search results or the favorites).
class DuaScreen extends ConsumerStatefulWidget {
  const DuaScreen({
    super.key,
    required this.duas,
    required this.initialIndex,
    this.title,
  });

  final List<Dua> duas;
  final int initialIndex;
  final String? title;

  static Route<void> route({
    required List<Dua> duas,
    required int initialIndex,
    String? title,
  }) {
    return MaterialPageRoute<void>(
      builder: (_) => DuaScreen(
        duas: duas,
        initialIndex: initialIndex,
        title: title,
      ),
    );
  }

  @override
  ConsumerState<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends ConsumerState<DuaScreen> {
  late final PageController _controller;
  late int _index;
  bool _wakelockEnabled = false;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.duas.length - 1);
    _controller = PageController(initialPage: _index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rememberCurrent();
      _applyWakelock(ref.read(settingsProvider).keepScreenOn);
    });
  }

  @override
  void dispose() {
    if (_wakelockEnabled) {
      WakelockPlus.disable();
    }
    _controller.dispose();
    super.dispose();
  }

  void _applyWakelock(bool enabled) {
    if (enabled == _wakelockEnabled) return;
    _wakelockEnabled = enabled;
    if (enabled) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
  }

  void _rememberCurrent() {
    final dua = widget.duas[_index];
    ref.read(lastReadProvider.notifier).set(dua.id);
  }

  Future<void> _share(Dua dua, AppLanguage language, String appName) async {
    await SharePlus.instance.share(
      ShareParams(text: dua.toShareText(language, appName: appName)),
    );
  }

  Future<void> _copy(Dua dua, AppLanguage language, String copiedLabel) async {
    await Clipboard.setData(ClipboardData(text: dua.toShareText(language)));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copiedLabel)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    ref.listen<AppSettings>(settingsProvider, (AppSettings? previous, AppSettings next) {
      _applyWakelock(next.keepScreenOn);
    });

    final dua = widget.duas[_index];
    final isFavorite = ref.watch(favoritesProvider).contains(dua.id);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              widget.title ?? l10n.appTitle,
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${l10n.duaNumber(dua.number)} · ${_index + 1}/${widget.duas.length}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.readingSettings,
            icon: const Icon(Icons.format_size_rounded),
            onPressed: () => ReadingSettingsSheet.show(context),
          ),
          IconButton(
            tooltip: isFavorite ? l10n.actionUnfavorite : l10n.actionFavorite,
            icon: Icon(
              isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
            onPressed: () async {
              final added =
                  await ref.read(favoritesProvider.notifier).toggle(dua.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      added ? l10n.addedToFavorites : l10n.removedFromFavorites,
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (String value) {
              switch (value) {
                case 'share':
                  _share(dua, settings.translationLanguage, l10n.appTitle);
                case 'copy':
                  _copy(dua, settings.translationLanguage, l10n.actionCopied);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'share',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.share_outlined),
                  title: Text(l10n.actionShare),
                ),
              ),
              PopupMenuItem<String>(
                value: 'copy',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.copy_rounded),
                  title: Text(l10n.actionCopy),
                ),
              ),
            ],
          ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.duas.length,
        onPageChanged: (int index) {
          setState(() => _index = index);
          _rememberCurrent();
        },
        itemBuilder: (BuildContext context, int index) => _DuaPage(
          dua: widget.duas[index],
          settings: settings,
        ),
      ),
    );
  }
}

class _DuaPage extends StatelessWidget {
  const _DuaPage({required this.dua, required this.settings});

  final Dua dua;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final language = settings.translationLanguage;

    final title = dua.title(language);
    final transliteration = dua.transliteration(language);
    final translation = dua.translation(language);
    final source = dua.source(language);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
      children: <Widget>[
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              title,
              textDirection: textDirectionOf(title),
              textAlign: TextAlign.start,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (dua.arabic.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
              child: ArabicText(
                dua.arabic,
                fontSize: settings.arabicFontSize,
                selectable: true,
                // Not justified: Flutter cannot insert kashida, so justifying
                // Arabic just stretches the word spacing.
                textAlign: TextAlign.right,
              ),
            ),
          ),
        if (dua.hasAudio) ...<Widget>[
          const SizedBox(height: 16),
          AudioPlayerBar(url: dua.audioUrl!),
        ],
        if (settings.showTransliteration && transliteration != null) ...<Widget>[
          const SizedBox(height: 24),
          _SectionLabel(l10n.labelTransliteration),
          const SizedBox(height: 8),
          SelectableText(
            transliteration,
            textDirection: textDirectionOf(transliteration),
            textAlign: TextAlign.start,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: settings.translationFontSize,
              height: 1.6,
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 24),
        _SectionLabel(l10n.labelTranslation),
        const SizedBox(height: 8),
        if (translation != null)
          SelectableText(
            translation,
            textDirection: textDirectionOf(translation),
            textAlign: TextAlign.start,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: settings.translationFontSize,
              height: 1.7,
            ),
          )
        else
          Text(
            l10n.translationMissing,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        if (source != null) ...<Widget>[
          const SizedBox(height: 24),
          _SectionLabel(l10n.labelSource),
          const SizedBox(height: 6),
          Text(
            source,
            textDirection: textDirectionOf(source),
            textAlign: TextAlign.start,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (dua.tags.isNotEmpty) ...<Widget>[
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final tag in dua.tags)
                Chip(
                  label: Text(tag),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.primary,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
