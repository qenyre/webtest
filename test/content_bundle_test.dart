import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:kulubud_daria/core/app_language.dart';
import 'package:kulubud_daria/data/models/content_bundle.dart';
import 'package:kulubud_daria/data/models/dua.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('bundled duas.json', () {
    late ContentBundle bundle;

    setUpAll(() async {
      final raw = await rootBundle.loadString('assets/data/duas.json');
      bundle = ContentBundle.fromJson(json.decode(raw) as Map<String, dynamic>);
    });

    test('parses sections and duas', () {
      expect(bundle.sections, isNotEmpty);
      expect(bundle.duas, isNotEmpty);
      expect(bundle.isEmpty, isFalse);
    });

    test('every dua belongs to a declared section', () {
      for (final dua in bundle.duas) {
        expect(
          bundle.section(dua.sectionId),
          isNotNull,
          reason: 'dua ${dua.id} points at unknown section "${dua.sectionId}"',
        );
      }
    });

    test('every dua carries Arabic text and a Kyrgyz translation', () {
      for (final dua in bundle.duas) {
        expect(dua.arabic, isNotEmpty, reason: 'dua ${dua.id}');
        expect(
          dua.translation(AppLanguage.kyrgyz),
          isNotNull,
          reason: 'dua ${dua.id} has no Kyrgyz translation',
        );
      }
    });

    test('duas are ordered by their number', () {
      final numbers = bundle.duas.map((Dua dua) => dua.number).toList();
      final sorted = <int>[...numbers]..sort();
      expect(numbers, sorted);
    });

    test('search finds an entry by undiacritized Arabic', () {
      final results = bundle.search('رب زدني علما');
      expect(results, isNotEmpty);
    });

    test('search finds an entry by its translation', () {
      final results = bundle.search('илимимди');
      expect(results.map((Dua dua) => dua.id), contains('4'));
    });

    test('dua of the day is stable within a day and moves on', () {
      final today = bundle.duaOfTheDay(DateTime(2026, 8, 17, 6));
      final laterToday = bundle.duaOfTheDay(DateTime(2026, 8, 17, 23));
      final tomorrow = bundle.duaOfTheDay(DateTime(2026, 8, 18, 6));
      expect(today?.id, laterToday?.id);
      expect(today?.id, isNot(tomorrow?.id));
    });
  });

  group('ContentBundle.fromJson', () {
    test('survives a missing or malformed entry', () {
      final bundle = ContentBundle.fromJson(<String, dynamic>{
        'sections': <dynamic>[
          <String, dynamic>{
            'id': 's1',
            'titles': <String, dynamic>{'ky': 'Бөлүм'},
          },
          'not a section',
        ],
        'duas': <dynamic>[
          <String, dynamic>{'id': '1', 'number': 1, 'arabic': 'دعاء'},
          <String, dynamic>{'id': '2'}, // no text at all -> dropped
        ],
      });

      expect(bundle.sections, hasLength(1));
      expect(bundle.duas, hasLength(1));
      // Falls back to the first section when sectionId is missing.
      expect(bundle.duas.single.sectionId, 's1');
    });

    test('an empty object yields an empty bundle', () {
      expect(ContentBundle.fromJson(<String, dynamic>{}).isEmpty, isTrue);
    });
  });

  group('Dua', () {
    test('translation does not fall back to another language', () {
      final dua = Dua.fromJson(<String, dynamic>{
        'id': '1',
        'number': 1,
        'arabic': 'دعاء',
        'translations': <String, dynamic>{'ky': 'Котормо'},
      });
      expect(dua.translation(AppLanguage.kyrgyz), 'Котормо');
      expect(dua.translation(AppLanguage.russian), isNull);
    });

    test('titles do fall back so lists never show a blank row', () {
      final dua = Dua.fromJson(<String, dynamic>{
        'id': '1',
        'number': 1,
        'arabic': 'دعاء',
        'titles': <String, dynamic>{'ky': 'Аталыш'},
      });
      expect(dua.title(AppLanguage.russian), 'Аталыш');
    });

    test('a bare string source applies to every language', () {
      final dua = Dua.fromJson(<String, dynamic>{
        'id': '1',
        'number': 1,
        'arabic': 'دعاء',
        'source': 'Бухари, 1',
      });
      expect(dua.source(AppLanguage.arabic), 'Бухари, 1');
      expect(dua.source(AppLanguage.kyrgyz), 'Бухари, 1');
    });

    test('share text contains the Arabic and the translation', () {
      final dua = Dua.fromJson(<String, dynamic>{
        'id': '1',
        'number': 1,
        'arabic': 'دعاء',
        'translations': <String, dynamic>{'ky': 'Котормо'},
      });
      final text = dua.toShareText(AppLanguage.kyrgyz, appName: 'App');
      expect(text, contains('دعاء'));
      expect(text, contains('Котормо'));
      expect(text, contains('App'));
    });
  });
}
