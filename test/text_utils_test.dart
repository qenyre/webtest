import 'package:flutter_test/flutter_test.dart';
import 'package:kulubud_daria/core/text_utils.dart';

void main() {
  group('normalizeForSearch', () {
    test('drops Arabic vowel marks so undiacritized queries match', () {
      const vocalised = 'رَبِّ زِدْنِي عِلْمًا';
      expect(normalizeForSearch(vocalised), 'رب زدني علما');
    });

    test('unifies alef variants', () {
      expect(normalizeForSearch('آتِنَا'), normalizeForSearch('اتنا'));
    });

    test('lowercases Cyrillic and folds ё', () {
      expect(normalizeForSearch('Раббибиз, Ёлку!'), 'раббибиз елку');
    });

    test('collapses punctuation and whitespace', () {
      expect(normalizeForSearch('  Оо,   Раббим!  '), 'оо раббим');
    });
  });

  group('matchesAllWords', () {
    test('requires every word', () {
      expect(matchesAllWords('оо раббим илимимди арттыр', <String>['раббим', 'илим']), isTrue);
      expect(matchesAllWords('оо раббим', <String>['раббим', 'жок']), isFalse);
    });

    test('an empty query matches nothing', () {
      expect(matchesAllWords('оо раббим', const <String>[]), isFalse);
    });
  });

  test('truncate keeps whole words and appends an ellipsis', () {
    expect(truncate('бир эки үч төрт беш', 10), 'бир эки…');
    expect(truncate('кыска', 10), 'кыска');
  });
}
