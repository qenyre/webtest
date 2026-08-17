import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/dua.dart';
import '../../data/models/dua_section.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../widgets/dua_list_tile.dart';
import '../../widgets/empty_state.dart';
import '../dua/dua_screen.dart';

/// All duas of a single section.
class SectionScreen extends ConsumerWidget {
  const SectionScreen({super.key, required this.sectionId});

  final String sectionId;

  static Route<void> route(String sectionId) => MaterialPageRoute<void>(
        builder: (_) => SectionScreen(sectionId: sectionId),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(settingsProvider).translationLanguage;
    final bundle = ref.watch(contentProvider).value;

    final DuaSection? section = bundle?.section(sectionId);
    final List<Dua> duas = bundle?.duasOf(sectionId) ?? const <Dua>[];
    final String title = section?.title(language) ?? l10n.allDuas;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, bottom: 10),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l10n.duaCount(duas.length),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          ),
        ),
      ),
      body: duas.isEmpty
          ? EmptyState(
              icon: Icons.menu_book_outlined,
              title: l10n.emptyContentTitle,
              message: l10n.emptyContentBody,
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: duas.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (BuildContext context, int index) => DuaListTile(
                dua: duas[index],
                onTap: () => Navigator.of(context).push(
                  DuaScreen.route(
                    duas: duas,
                    initialIndex: index,
                    title: title,
                  ),
                ),
              ),
            ),
    );
  }
}
