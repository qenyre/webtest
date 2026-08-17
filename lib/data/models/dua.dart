import '../../core/app_language.dart';
import '../../core/text_utils.dart';

/// One supplication: the Arabic original plus per-language transliterations,
/// translations and source notes.
class Dua {
  Dua({
    required this.id,
    required this.number,
    required this.sectionId,
    required this.arabic,
    required this.titles,
    required this.transliterations,
    required this.translations,
    required this.sources,
    required this.tags,
    this.audioUrl,
  }) : _searchIndex = normalizeForSearch(
          <String>[
            arabic,
            ...titles.values,
            ...transliterations.values,
            ...translations.values,
          ].join(' '),
        );

  final String id;

  /// Position shown to the reader (the "195" in the original numbering).
  final int number;
  final String sectionId;
  final String arabic;

  /// Language code -> short title.
  final Map<String, String> titles;

  /// Language code -> Latin/Cyrillic transliteration of the Arabic text.
  final Map<String, String> transliterations;

  /// Language code -> translation.
  final Map<String, String> translations;

  /// Language code -> reference ("Bukhari, Daawat 15" and so on).
  final Map<String, String> sources;

  final List<String> tags;
  final String? audioUrl;

  final String _searchIndex;

  bool get hasAudio => (audioUrl ?? '').isNotEmpty;

  /// The best available value from a language-keyed map: the requested
  /// language first, then Kyrgyz, Russian, English, Arabic, then anything.
  static String? _resolve(Map<String, String> values, AppLanguage language) {
    final fallbacks = <String>[
      language.code,
      AppLanguage.kyrgyz.code,
      AppLanguage.russian.code,
      AppLanguage.english.code,
      AppLanguage.arabic.code,
    ];
    for (final code in fallbacks) {
      final value = values[code];
      if (value != null && value.trim().isNotEmpty) return value;
    }
    for (final value in values.values) {
      if (value.trim().isNotEmpty) return value;
    }
    return null;
  }

  String? title(AppLanguage language) => _resolve(titles, language);

  /// Translation in [language] only — no fallback, so the UI can tell the
  /// reader that this particular language is still missing.
  String? translation(AppLanguage language) {
    final value = translations[language.code];
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }

  String? transliteration(AppLanguage language) =>
      _resolve(transliterations, language);

  String? source(AppLanguage language) => _resolve(sources, language);

  /// Display title, falling back to the numbering when no title was supplied.
  String displayTitle(AppLanguage language, String Function(int) numberLabel) =>
      title(language) ?? numberLabel(number);

  bool matches(List<String> words) => matchesAllWords(_searchIndex, words);

  static Map<String, String> _stringMap(Object? raw) {
    if (raw is! Map) return const <String, String>{};
    final result = <String, String>{};
    raw.forEach((Object? key, Object? value) {
      if (key is String && value is String && value.trim().isNotEmpty) {
        result[key] = value.trim();
      }
    });
    return result;
  }

  /// Accepts either a language-keyed map or a bare string (treated as the
  /// value for every language) so hand-written content files stay forgiving.
  static Map<String, String> _flexibleMap(Object? raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return <String, String>{
        for (final language in AppLanguage.values) language.code: raw.trim(),
      };
    }
    return _stringMap(raw);
  }

  factory Dua.fromJson(Map<String, dynamic> json, {String? fallbackSectionId}) {
    final rawNumber = json['number'];
    final number = rawNumber is int
        ? rawNumber
        : int.tryParse('${rawNumber ?? ''}') ?? 0;
    final id = '${json['id'] ?? number}';
    return Dua(
      id: id,
      number: number,
      sectionId: '${json['sectionId'] ?? fallbackSectionId ?? ''}',
      arabic: '${json['arabic'] ?? ''}'.trim(),
      titles: _stringMap(json['titles']),
      transliterations: _stringMap(json['transliterations']),
      translations: _stringMap(json['translations']),
      sources: _flexibleMap(json['source'] ?? json['sources']),
      tags: (json['tags'] as List<dynamic>? ?? const <dynamic>[])
          .map((Object? tag) => '$tag')
          .where((String tag) => tag.isNotEmpty)
          .toList(growable: false),
      audioUrl: (json['audioUrl'] as String?)?.trim(),
    );
  }

  /// Plain-text rendering used by the share and copy actions.
  String toShareText(AppLanguage language, {String? appName}) {
    final buffer = StringBuffer();
    final heading = title(language);
    if (heading != null) buffer.writeln(heading);
    if (arabic.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln(arabic);
    }
    final translit = transliteration(language);
    if (translit != null) {
      buffer
        ..writeln()
        ..writeln(translit);
    }
    final translated = translation(language);
    if (translated != null) {
      buffer
        ..writeln()
        ..writeln(translated);
    }
    final reference = source(language);
    if (reference != null) {
      buffer
        ..writeln()
        ..writeln('($reference)');
    }
    if (appName != null) {
      buffer
        ..writeln()
        ..writeln('— $appName');
    }
    return buffer.toString().trim();
  }
}
