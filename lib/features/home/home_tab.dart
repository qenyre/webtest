import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_language.dart';
import '../../core/section_icons.dart';
import '../../core/text_utils.dart';
import '../../data/models/content_bundle.dart';
import '../../data/models/dua.dart';
import '../../data/models/dua_section.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../widgets/arabic_text.dart';
import '../../widgets/empty_state.dart';
import '../dua/dua_screen.dart';
import '../section/section_screen.dart';

/// Landing tab: sections plus shortcuts back into the text.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(settingsProvider).translationLanguage;
    final content = ref.watch(contentProvider);

    return content.when(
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
          return CustomScrollView(
            slivers: <Widget>[
              _HeaderBar(title: l10n.appTitle, subtitle: l10n.appSubtitle),
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.hourglass_empty_rounded,
                  title: l10n.emptyContentTitle,
                  message: l10n.emptyContentBody,
                ),
              ),
            ],
          );
        }

        final sections = bundle.visibleSections;
        final lastRead = ref.watch(lastReadDuaProvider);
        final daily = bundle.duaOfTheDay(DateTime.now());

        return CustomScrollView(
          slivers: <Widget>[
            _HeaderBar(title: l10n.appTitle, subtitle: l10n.appSubtitle),
            if (bundle.isSample)
              SliverToBoxAdapter(
                child: _Banner(text: l10n.sampleDataBanner),
              ),
            if (lastRead != null)
              SliverToBoxAdapter(
                child: _ShortcutCard(
                  icon: Icons.history_rounded,
                  label: l10n.continueReading,
                  dua: lastRead,
                  onTap: () =>
                      _openSingle(context, bundle, lastRead, language),
                ),
              ),
            if (daily != null)
              SliverToBoxAdapter(
                child: _ShortcutCard(
                  icon: Icons.wb_sunny_rounded,
                  label: l10n.duaOfTheDay,
                  dua: daily,
                  showArabic: true,
                  onTap: () =>
                      _openSingle(context, bundle, daily, language),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  l10n.sectionsTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            SliverList.separated(
              itemCount: sections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final DuaSection section = sections[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.onPrimaryContainer,
                        child: Icon(sectionIcon(section.icon)),
                      ),
                      title: Text(section.title(language)),
                      subtitle: Text(
                        section.subtitle(language) ??
                            l10n.duaCount(bundle.countOf(section.id)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .push(SectionScreen.route(section.id)),
                    ),
                  ),
                );
              },
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              sliver: SliverToBoxAdapter(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    DuaScreen.route(
                      duas: bundle.duas,
                      initialIndex: 0,
                      title: l10n.allDuas,
                    ),
                  ),
                  icon: const Icon(Icons.list_alt_rounded),
                  label: Text('${l10n.allDuas} · ${bundle.duas.length}'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Opens [dua] in the context of its own section so swiping still works.
  void _openSingle(
    BuildContext context,
    ContentBundle bundle,
    Dua dua,
    AppLanguage language,
  ) {
    final list = bundle.duasOf(dua.sectionId);
    final index = list.indexWhere((Dua item) => item.id == dua.id);
    Navigator.of(context).push(
      DuaScreen.route(
        duas: index >= 0 ? list : <Dua>[dua],
        initialIndex: index >= 0 ? index : 0,
        title: bundle.section(dua.sectionId)?.title(language),
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverAppBar(
      pinned: true,
      expandedHeight: 124,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: 14,
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        // Sits just above the title while the bar is expanded and fades out
        // as it collapses.
        background: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 20,
            end: 20,
            bottom: 54,
          ),
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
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
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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

class _ShortcutCard extends ConsumerWidget {
  const _ShortcutCard({
    required this.icon,
    required this.label,
    required this.dua,
    required this.onTap,
    this.showArabic = false,
  });

  final IconData icon;
  final String label;
  final Dua dua;
  final VoidCallback onTap;
  final bool showArabic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final language = ref.watch(settingsProvider).translationLanguage;
    final preview = dua.translation(language) ?? dua.transliteration(language);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        color: theme.colorScheme.secondaryContainer,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(icon,
                        size: 18,
                        color: theme.colorScheme.onSecondaryContainer),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (showArabic && dua.arabic.isNotEmpty)
                  ArabicText(
                    dua.arabic,
                    fontSize: 22,
                    maxLines: 2,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                if (preview != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    truncate(preview, 140),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textDirection: textDirectionOf(preview),
                    textAlign: TextAlign.start,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
