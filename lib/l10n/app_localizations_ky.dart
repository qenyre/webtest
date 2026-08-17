// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kirghiz Kyrgyz (`ky`).
class AppLocalizationsKy extends AppLocalizations {
  AppLocalizationsKy([String locale = 'ky']) : super(locale);

  @override
  String get appTitle => 'Кулубуд-Дария';

  @override
  String get appSubtitle => 'Дубалар жыйнагы';

  @override
  String get navHome => 'Башкы';

  @override
  String get navSearch => 'Издөө';

  @override
  String get navFavorites => 'Тандалмалар';

  @override
  String get navSettings => 'Жөндөөлөр';

  @override
  String get sectionsTitle => 'Бөлүмдөр';

  @override
  String get allDuas => 'Бардык дубалар';

  @override
  String get duaOfTheDay => 'Күндүн дубасы';

  @override
  String get continueReading => 'Окууну улантуу';

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дуба',
      one: '1 дуба',
      zero: 'Дуба жок',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Текст жана котормодон издөө';

  @override
  String get searchPrompt => 'Кеминде эки белги жазыңыз';

  @override
  String searchEmpty(String query) {
    return '«$query» боюнча эч нерсе табылган жок';
  }

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count натыйжа',
      one: '1 натыйжа',
    );
    return '$_temp0';
  }

  @override
  String get favoritesTitle => 'Тандалмалар';

  @override
  String get favoritesEmpty => 'Азырынча сакталган дуба жок';

  @override
  String get favoritesEmptyHint =>
      'Дубанын жанындагы кыстарма белгисин басып, ушул жерге сактап коюңуз';

  @override
  String get addedToFavorites => 'Тандалмаларга сакталды';

  @override
  String get removedFromFavorites => 'Тандалмалардан алынды';

  @override
  String get settingsTitle => 'Жөндөөлөр';

  @override
  String get settingsLanguageGroup => 'Тил';

  @override
  String get settingsAppLanguage => 'Колдонмонун тили';

  @override
  String get settingsTranslationLanguage => 'Котормонун тили';

  @override
  String get settingsAppearanceGroup => 'Көрүнүшү';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeSystem => 'Тутум боюнча';

  @override
  String get themeLight => 'Жарык';

  @override
  String get themeDark => 'Караңгы';

  @override
  String get themeSepia => 'Сепия';

  @override
  String get settingsReadingGroup => 'Окуу';

  @override
  String get arabicFontSize => 'Араб текстинин өлчөмү';

  @override
  String get translationFontSize => 'Котормонун тамга өлчөмү';

  @override
  String get showTransliteration => 'Транскрипцияны көрсөтүү';

  @override
  String get keepScreenOn => 'Окуп жатканда экран өчпөсүн';

  @override
  String get settingsAboutGroup => 'Колдонмо жөнүндө';

  @override
  String get aboutVersion => 'Версия';

  @override
  String get aboutContentSource => 'Тексттердин булагы';

  @override
  String get resetToDefaults => 'Демейки абалга кайтаруу';

  @override
  String get readingSettings => 'Окуу жөндөөлөрү';

  @override
  String get sampleDataBanner =>
      'Үлгү маалымат. assets/data/duas.json файлын түпнуска тексттер менен алмаштырыңыз.';

  @override
  String get actionShare => 'Бөлүшүү';

  @override
  String get actionCopy => 'Көчүрүү';

  @override
  String get actionCopied => 'Көчүрүлдү';

  @override
  String get actionFavorite => 'Сактоо';

  @override
  String get actionUnfavorite => 'Тандалмалардан алуу';

  @override
  String get actionPlay => 'Ойнотуу';

  @override
  String get actionPause => 'Токтотуу';

  @override
  String get labelArabic => 'Арабча тексти';

  @override
  String get labelTransliteration => 'Транскрипциясы';

  @override
  String get labelTranslation => 'Котормосу';

  @override
  String get labelSource => 'Булагы';

  @override
  String duaNumber(int number) {
    return '№ $number';
  }

  @override
  String get languageKyrgyz => 'Кыргызча';

  @override
  String get languageArabic => 'Арабча';

  @override
  String get languageRussian => 'Орусча';

  @override
  String get languageEnglish => 'Англисче';

  @override
  String get languageSystem => 'Тутумдун тили';

  @override
  String get emptyContentTitle => 'Азырынча текст жок';

  @override
  String get emptyContentBody =>
      'Тексттер колдонмого дагы кошула элек. assets/data/duas.json толтурулгандан кийин баары бул жерде автоматтык түрдө чыгат.';

  @override
  String get translationMissing => 'Бул тилге котормо азырынча жок';

  @override
  String get audioUnavailable => 'Аудиону ойнотуу мүмкүн болбоду';

  @override
  String get errorTitle => 'Ката кетти';

  @override
  String get retry => 'Кайра аракет кылуу';
}
