import '../../core/app_language.dart';

/// A chapter of the collection ("Morning supplications", "Ramadan"...).
class DuaSection {
  const DuaSection({
    required this.id,
    required this.order,
    required this.titles,
    required this.subtitles,
    this.icon,
  });

  final String id;
  final int order;
  final Map<String, String> titles;
  final Map<String, String> subtitles;

  /// Optional icon key, resolved by `sectionIcon()` in the UI layer.
  final String? icon;

  String title(AppLanguage language) =>
      _resolve(titles, language) ?? id;

  String? subtitle(AppLanguage language) => _resolve(subtitles, language);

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
    return null;
  }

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

  factory DuaSection.fromJson(Map<String, dynamic> json, {int fallbackOrder = 0}) {
    final rawOrder = json['order'];
    return DuaSection(
      id: '${json['id'] ?? fallbackOrder}',
      order: rawOrder is int
          ? rawOrder
          : int.tryParse('${rawOrder ?? ''}') ?? fallbackOrder,
      titles: _stringMap(json['titles']),
      subtitles: _stringMap(json['subtitles']),
      icon: (json['icon'] as String?)?.trim(),
    );
  }
}
