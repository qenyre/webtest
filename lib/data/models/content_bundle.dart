import '../../core/app_language.dart';
import '../../core/text_utils.dart';
import 'dua.dart';
import 'dua_section.dart';

/// Everything loaded from `assets/data/duas.json`, indexed for lookup.
class ContentBundle {
  ContentBundle({
    required this.version,
    required this.isSample,
    required this.sections,
    required this.duas,
    this.contentSource,
  })  : _sectionsById = <String, DuaSection>{
          for (final section in sections) section.id: section,
        },
        _duasById = <String, Dua>{for (final dua in duas) dua.id: dua};

  final int version;

  /// Set in the JSON while the placeholder texts are still in place; drives
  /// the "sample content" banner.
  final bool isSample;

  /// Attribution line shown on the settings screen.
  final String? contentSource;

  final List<DuaSection> sections;
  final List<Dua> duas;

  final Map<String, DuaSection> _sectionsById;
  final Map<String, Dua> _duasById;

  static final ContentBundle empty = ContentBundle(
    version: 0,
    isSample: false,
    sections: const <DuaSection>[],
    duas: const <Dua>[],
  );

  bool get isEmpty => duas.isEmpty;

  DuaSection? section(String id) => _sectionsById[id];

  Dua? dua(String id) => _duasById[id];

  List<Dua> duasOf(String sectionId) =>
      duas.where((Dua dua) => dua.sectionId == sectionId).toList(growable: false);

  int countOf(String sectionId) =>
      duas.where((Dua dua) => dua.sectionId == sectionId).length;

  /// Sections that actually contain something, in display order.
  List<DuaSection> get visibleSections {
    final result = sections
        .where((DuaSection section) => countOf(section.id) > 0)
        .toList();
    result.sort((DuaSection a, DuaSection b) => a.order.compareTo(b.order));
    return result;
  }

  List<Dua> search(String rawQuery) {
    final words = queryWords(rawQuery);
    if (words.isEmpty) return const <Dua>[];
    return duas.where((Dua dua) => dua.matches(words)).toList(growable: false);
  }

  /// Stable "supplication of the day": same entry for everyone on a given day,
  /// a different one tomorrow.
  Dua? duaOfTheDay(DateTime date) {
    if (duas.isEmpty) return null;
    final dayNumber =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;
    return duas[dayNumber.abs() % duas.length];
  }

  /// True when at least one entry carries a translation into [language].
  bool hasTranslationsFor(AppLanguage language) =>
      duas.any((Dua dua) => dua.translation(language) != null);

  factory ContentBundle.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'] as List<dynamic>? ?? const <dynamic>[];
    final sections = <DuaSection>[];
    for (var i = 0; i < rawSections.length; i++) {
      final raw = rawSections[i];
      if (raw is Map<String, dynamic>) {
        sections.add(DuaSection.fromJson(raw, fallbackOrder: i + 1));
      }
    }

    final rawDuas = json['duas'] as List<dynamic>? ?? const <dynamic>[];
    final duas = <Dua>[];
    for (final raw in rawDuas) {
      if (raw is Map<String, dynamic>) {
        final dua = Dua.fromJson(
          raw,
          fallbackSectionId: sections.isNotEmpty ? sections.first.id : null,
        );
        if (dua.arabic.isNotEmpty || dua.translations.isNotEmpty) {
          duas.add(dua);
        }
      }
    }
    duas.sort((Dua a, Dua b) => a.number.compareTo(b.number));

    final rawVersion = json['version'];
    return ContentBundle(
      version:
          rawVersion is int ? rawVersion : int.tryParse('${rawVersion ?? ''}') ?? 1,
      isSample: json['isSample'] == true,
      contentSource: (json['contentSource'] as String?)?.trim(),
      sections: sections,
      duas: duas,
    );
  }
}
