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
import '../../widgets/ornament.dart';
import '../../widgets/reading_settings_sheet.dart';
import 'audio_player_bar.dart';

/// Reader screen, laid out like the printed collection: the Arabic original
/// and the translation are two tabs rather than two stacked blocks, and the
/// bottom bar walks through the list the reader came from.
class DuaScreen extends ConsumerStatefulWidget {
  const DuaScreen({
    super.key,
    required this.duas,
    required this.initialIndex,
    this.title,
  });

  final List<Dua> duas;
  final int initialIndex;

  /// Shown under the entry title — the section the list came from.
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
  int _tab = 0;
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
    ref.read(lastReadProvider.notifier).set(widget.duas[_index].id);
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.duas.length) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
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
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    ref.listen<AppSettings>(settingsProvider,
        (AppSettings? previous, AppSettings next) {
      _applyWakelock(next.keepScreenOn);
    });

    final language = settings.translationLanguage;
    final dua = widget.duas[_index];
    final isFavorite = ref.watch(favoritesProvider).contains(dua.id);
    final heading = dua.title(language) ?? l10n.duaNumber(dua.number);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        titleSpacing: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              heading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (widget.title != null)
              Text(
                widget.title!.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: 0.8,
                ),
              ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: isFavorite ? l10n.actionUnfavorite : l10n.actionFavorite,
            icon: Icon(
              isFavorite
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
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
          IconButton(
            tooltip: l10n.readingSettings,
            icon: const Text(
              'Aa',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            onPressed: () => ReadingSettingsSheet.show(context),
          ),
          PopupMenuButton<String>(
            onSelected: (String value) {
              switch (value) {
                case 'share':
                  _share(dua, language, l10n.appTitle);
                case 'copy':
                  _copy(dua, language, l10n.actionCopied);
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
      body: Column(
        children: <Widget>[
          _LanguageTabs(
            index: _tab,
            arabicLabel: l10n.tabArabic,
            translationLabel: languageLabel(l10n, language),
            onChanged: (int value) => setState(() => _tab = value),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.duas.length,
              onPageChanged: (int index) {
                setState(() => _index = index);
                _rememberCurrent();
              },
              itemBuilder: (BuildContext context, int index) => _DuaPage(
                dua: widget.duas[index],
                sectionTitle: widget.title,
                settings: settings,
                showArabic: _tab == 0,
              ),
            ),
          ),
          _ReaderBar(
            position: _index + 1,
            total: widget.duas.length,
            onPrevious: _index > 0 ? () => _goTo(_index - 1) : null,
            onNext:
                _index < widget.duas.length - 1 ? () => _goTo(_index + 1) : null,
          ),
        ],
      ),
    );
  }
}

/// Arabic / translation switch sitting directly under the app bar.
class _LanguageTabs extends StatelessWidget {
  const _LanguageTabs({
    required this.index,
    required this.arabicLabel,
    required this.translationLabel,
    required this.onChanged,
  });

  final int index;
  final String arabicLabel;
  final String translationLabel;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Row(
        children: <Widget>[
          for (final (int i, String label) in <(int, String)>[
            (0, arabicLabel),
            (1, translationLabel),
          ])
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: index == i ? scheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: index == i ? scheme.onPrimary : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Previous / next with the position inside the current list, mirroring the
/// pager at the bottom of the web version.
class _ReaderBar extends StatelessWidget {
  const _ReaderBar({
    required this.position,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final int position;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: <Widget>[
              _PagerButton(
                label: l10n.readerPrevious,
                icon: rtl
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                iconFirst: true,
                onPressed: onPrevious,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      l10n.readerPosition(position, total),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : position / total,
                        minHeight: 4,
                        backgroundColor: theme.colorScheme.surfaceContainerHigh,
                      ),
                    ),
                  ],
                ),
              ),
              _PagerButton(
                label: l10n.readerNext,
                icon: rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                iconFirst: false,
                onPressed: onNext,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PagerButton extends StatelessWidget {
  const _PagerButton({
    required this.label,
    required this.icon,
    required this.iconFirst,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool iconFirst;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      Icon(icon, size: 20),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    ];
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(0, 44),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: iconFirst ? children : children.reversed.toList(),
      ),
    );
  }
}

class _DuaPage extends ConsumerWidget {
  const _DuaPage({
    required this.dua,
    required this.sectionTitle,
    required this.settings,
    required this.showArabic,
  });

  final Dua dua;
  final String? sectionTitle;
  final AppSettings settings;
  final bool showArabic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: <Widget>[
        if (showArabic)
          ..._arabic(context, ref)
        else
          ..._translation(context),
        if (dua.hasAudio) ...<Widget>[
          const SizedBox(height: 20),
          AudioPlayerBar(url: dua.audioUrl!),
        ],
      ],
    );
  }

  /// Headings above the body reproduce the printed page: the section name
  /// and the entry name, both in Arabic, in the accent colour.
  List<Widget> _arabic(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final bundle = ref.watch(contentProvider).value;
    final headings = <String>[
      ?bundle?.section(dua.sectionId)?.titles[AppLanguage.arabic.code],
      ?dua.titles[AppLanguage.arabic.code],
    ];

    return <Widget>[
      OrnamentalFrame(
        child: Column(
          children: <Widget>[
            for (final heading in headings)
              ArabicText(
                heading,
                fontSize: settings.arabicFontSize * 0.74,
                color: scheme.primary,
                textAlign: TextAlign.center,
                height: 1.7,
              ),
            if (headings.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              const Center(child: OrnamentalDivider()),
              const SizedBox(height: 18),
            ],
            ArabicText(
              dua.arabic,
              fontSize: settings.arabicFontSize,
              selectable: true,
              // Justified only when there is enough text for it to look even:
              // Flutter cannot insert kashida, so a short passage would just
              // get stretched word spacing.
              textAlign: dua.arabic.length >= 200
                  ? TextAlign.justify
                  : TextAlign.right,
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _translation(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final language = settings.translationLanguage;

    final title = dua.title(language);
    final translation = dua.translation(language);
    final source = dua.source(language);

    return <Widget>[
      if (title != null) ...<Widget>[
        Text(
          title,
          textDirection: textDirectionOf(title),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 10),
        const Center(child: OrnamentalDivider()),
        const SizedBox(height: 18),
      ],
      if (translation != null)
        SelectableText(
          translation,
          textDirection: textDirectionOf(translation),
          textAlign: TextAlign.start,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: settings.translationFontSize,
            height: 1.75,
          ),
        )
      else
        Text(
          l10n.translationMissing,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      if (source != null) ...<Widget>[
        const SizedBox(height: 24),
        Text(
          '${l10n.labelSource}: $source',
          textDirection: textDirectionOf(source),
          textAlign: TextAlign.start,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ];
  }
}
