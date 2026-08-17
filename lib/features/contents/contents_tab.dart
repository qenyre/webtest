import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_language.dart';
import '../../core/section_icons.dart';
import '../../data/models/content_bundle.dart';
import '../../data/models/dua.dart';
import '../../data/models/dua_section.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../widgets/dua_list_tile.dart';
import '../../widgets/empty_state.dart';
import '../dua/dua_screen.dart';

/// Table of contents with the search field on top — the entry point of the
/// app, mirroring the index page of the collection.
class ContentsTab extends ConsumerStatefulWidget {
  const ContentsTab({super.key});

  @override
  ConsumerState<ContentsTab> createState() => _ContentsTabState();
}

class _ContentsTabState extends ConsumerState<ContentsTab> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(BuildContext context, List<Dua> list, int index, String? title) {
    Navigator.of(context).push(
      DuaScreen.route(duas: list, initialIndex: index, title: title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(settingsProvider).translationLanguage;
    final content = ref.watch(contentProvider);
    final trimmed = _query.trim();
    final searching = trimmed.length >= 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(66),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: (String value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => EmptyState(
          icon: Icons.error_outline_rounded,
          title: l10n.errorTitle,
          message: '$error',
          action: FilledButton.tonal(
            onPressed: () => ref.invalidate(contentProvider),
            child: Text(l10n.retry),
          ),
        ),
        data: (ContentBundle bundle) {
          if (bundle.isEmpty) {
            return EmptyState(
              icon: Icons.hourglass_empty_rounded,
              title: l10n.emptyContentTitle,
              message: l10n.emptyContentBody,
            );
          }

          if (searching) {
            final results = bundle.search(trimmed);
            if (results.isEmpty) {
              return EmptyState(
                icon: Icons.search_off_rounded,
                title: l10n.searchEmpty(trimmed),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: results.length + 1,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                    child: Text(
                      l10n.searchResults(results.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                final position = index - 1;
                return DuaListTile(
                  dua: results[position],
                  onTap: () => _open(context, results, position, trimmed),
                );
              },
            );
          }

          final sections = bundle.visibleSections;
          final lastRead = ref.watch(lastReadDuaProvider);

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: <Widget>[
              if (bundle.isSample) _Banner(text: l10n.sampleDataBanner),
              if (lastRead != null)
                _ContinueCard(
                  dua: lastRead,
                  label: l10n.continueReading,
                  onTap: () {
                    final list = bundle.duasOf(lastRead.sectionId);
                    final index =
                        list.indexWhere((Dua item) => item.id == lastRead.id);
                    _open(
                      context,
                      index >= 0 ? list : <Dua>[lastRead],
                      index >= 0 ? index : 0,
                      bundle.section(lastRead.sectionId)?.title(language),
                    );
                  },
                ),
              for (final DuaSection section in sections)
                _SectionGroup(
                  section: section,
                  duas: bundle.duasOf(section.id),
                  language: language,
                  initiallyExpanded: sections.length == 1,
                  onSelect: (List<Dua> list, int index) =>
                      _open(context, list, index, section.title(language)),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// One chapter of the table of contents: a header row that folds open to
/// reveal its entries.
class _SectionGroup extends StatelessWidget {
  const _SectionGroup({
    required this.section,
    required this.duas,
    required this.language,
    required this.initiallyExpanded,
    required this.onSelect,
  });

  final DuaSection section;
  final List<Dua> duas;
  final AppLanguage language;
  final bool initiallyExpanded;
  final void Function(List<Dua>, int) onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        child: Icon(sectionIcon(section.icon)),
      ),
      title: Text(
        section.title(language),
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        section.subtitle(language) ?? l10n.duaCount(duas.length),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      children: <Widget>[
        for (int i = 0; i < duas.length; i++)
          DuaListTile(
            dua: duas[i],
            compact: true,
            onTap: () => onSelect(duas, i),
          ),
      ],
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.dua,
    required this.label,
    required this.onTap,
  });

  final Dua dua;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Material(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$label · №${dua.number}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: theme.colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
