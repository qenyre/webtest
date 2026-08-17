/// Helpers for comparing and searching text that mixes Arabic script with
/// Cyrillic and Latin translations.
///
/// Arabic characters are written as escape sequences on purpose: literal
/// right-to-left characters inside a character class are easy to reorder by
/// accident when the file is edited.
library;

/// Harakat (U+064B–U+065F), superscript alef (U+0670), Quranic annotation
/// signs (U+06D6–U+06ED) and tatweel (U+0640).
final RegExp _diacriticsPattern =
    RegExp('[ً-ٰٟۖ-ۭـ]');

/// Alef with hamza/madda variants that should compare equal to a bare alef.
final RegExp _alefPattern = RegExp('[آأإٱٲٳ]');

final RegExp _punctuationPattern = RegExp(
  '['
  r'''.,;:!?'"«»„“”‘’()\[\]{}<>/\\|@#$%^&*_+=~`\-–—…'''
  '،؛؟۔]',
);

final RegExp _whitespacePattern = RegExp(r'\s+');

/// Strips harakat, tatweel and the usual orthographic variants so that a query
/// typed without vowel marks still matches fully vocalised source text.
String normalizeArabic(String input) {
  return input
      .replaceAll(_diacriticsPattern, '')
      .replaceAll(_alefPattern, 'ا') // -> ا
      .replaceAll('ى', 'ي') // ى -> ي
      .replaceAll('ة', 'ه') // ة -> ه
      .replaceAll('ؤ', 'و') // ؤ -> و
      .replaceAll('ئ', 'ي'); // ئ -> ي
}

/// Lowercases, removes diacritics and punctuation and collapses whitespace.
/// Used both when building the search index and when parsing a query.
String normalizeForSearch(String input) {
  return normalizeArabic(input.toLowerCase())
      .replaceAll('ё', 'е') // ё -> е
      .replaceAll(_punctuationPattern, ' ')
      .replaceAll(_whitespacePattern, ' ')
      .trim();
}

/// True when [haystack] (already normalized) contains every word of [words].
bool matchesAllWords(String haystack, List<String> words) {
  if (words.isEmpty) return false;
  for (final word in words) {
    if (!haystack.contains(word)) return false;
  }
  return true;
}

/// Splits a raw query into normalized words, dropping empty fragments.
List<String> queryWords(String rawQuery) {
  final normalized = normalizeForSearch(rawQuery);
  if (normalized.isEmpty) return const <String>[];
  return normalized.split(' ').where((String w) => w.isNotEmpty).toList();
}

/// Shortens [text] to [maxLength] characters, preferring a word boundary.
String truncate(String text, int maxLength) {
  final collapsed = text.replaceAll(_whitespacePattern, ' ').trim();
  if (collapsed.length <= maxLength) return collapsed;
  final cut = collapsed.substring(0, maxLength);
  final lastSpace = cut.lastIndexOf(' ');
  final body = lastSpace > maxLength ~/ 2 ? cut.substring(0, lastSpace) : cut;
  return '$body…';
}
