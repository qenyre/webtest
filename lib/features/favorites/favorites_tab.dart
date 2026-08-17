import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/dua.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../widgets/dua_list_tile.dart';
import '../../widgets/empty_state.dart';
import '../dua/dua_screen.dart';

/// Duas the reader bookmarked.
class FavoritesTab extends ConsumerWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final List<Dua> favorites = ref.watch(favoriteDuasProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTitle)),
      body: favorites.isEmpty
          ? EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: l10n.favoritesEmpty,
              message: l10n.favoritesEmptyHint,
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (BuildContext context, int index) => DuaListTile(
                dua: favorites[index],
                onTap: () => Navigator.of(context).push(
                  DuaScreen.route(
                    duas: favorites,
                    initialIndex: index,
                    title: l10n.favoritesTitle,
                  ),
                ),
              ),
            ),
    );
  }
}
