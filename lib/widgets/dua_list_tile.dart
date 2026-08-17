import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/text_utils.dart';
import '../core/theme.dart';
import '../data/models/dua.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';

/// One row of the table of contents, a search result or a favorite.
class DuaListTile extends ConsumerWidget {
  const DuaListTile({
    super.key,
    required this.dua,
    required this.onTap,
    this.compact = false,
  });

  final Dua dua;
  final VoidCallback onTap;

  /// Table-of-contents mode: number and title only, no translation preview.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(settingsProvider).translationLanguage;
    final isFavorite = ref.watch(favoritesProvider).contains(dua.id);

    final title = dua.title(language);
    final subtitle = compact ? null : dua.translation(language);

    return ListTile(
      onTap: onTap,
      leading: _NumberBadge(number: dua.number),
      title: title != null
          ? Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: textDirectionOf(title),
              textAlign: TextAlign.start,
              style: theme.textTheme.titleSmall,
            )
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: ArabicPreview(text: dua.arabic),
            ),
      subtitle: subtitle == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                truncate(subtitle, 110),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: textDirectionOf(subtitle),
                textAlign: TextAlign.start,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
      trailing: IconButton(
        icon: Icon(
          isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: isFavorite ? theme.colorScheme.primary : null,
        ),
        tooltip: isFavorite ? l10n.actionUnfavorite : l10n.actionFavorite,
        onPressed: () => ref.read(favoritesProvider.notifier).toggle(dua.id),
      ),
      isThreeLine: subtitle != null,
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
          fontSize: number > 999 ? 12 : 14,
        ),
      ),
    );
  }
}

/// Single-line Arabic snippet used when an entry has no title yet.
class ArabicPreview extends StatelessWidget {
  const ArabicPreview({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontFamily: arabicFontFamily,
          fontSize: 19,
          height: 1.8,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
