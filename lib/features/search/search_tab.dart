import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/dua.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../widgets/dua_list_tile.dart';
import '../../widgets/empty_state.dart';
import '../dua/dua_screen.dart';

/// Full-text search over the Arabic text, transliterations and translations.
class SearchTab extends ConsumerStatefulWidget {
  const SearchTab({super.key});

  @override
  ConsumerState<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends ConsumerState<SearchTab> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bundle = ref.watch(contentProvider).value;
    final trimmed = _query.trim();
    final List<Dua> results =
        trimmed.length < 2 ? const <Dua>[] : (bundle?.search(trimmed) ?? const <Dua>[]);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navSearch),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68),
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
      body: Builder(
        builder: (BuildContext context) {
          if (trimmed.length < 2) {
            return EmptyState(
              icon: Icons.search_rounded,
              title: l10n.searchPrompt,
            );
          }
          if (results.isEmpty) {
            return EmptyState(
              icon: Icons.search_off_rounded,
              title: l10n.searchEmpty(trimmed),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  l10n.searchResults(results.length),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const Divider(indent: 72),
                  itemBuilder: (BuildContext context, int index) => DuaListTile(
                    dua: results[index],
                    onTap: () => Navigator.of(context).push(
                      DuaScreen.route(
                        duas: results,
                        initialIndex: index,
                        title: l10n.navSearch,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
