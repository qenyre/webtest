// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kulubu\'d-Daria';

  @override
  String get appSubtitle => 'Collection of supplications';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navSettings => 'Settings';

  @override
  String get sectionsTitle => 'Sections';

  @override
  String get allDuas => 'All supplications';

  @override
  String get duaOfTheDay => 'Supplication of the day';

  @override
  String get continueReading => 'Continue reading';

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count supplications',
      one: '1 supplication',
      zero: 'No supplications',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Search in text and translation';

  @override
  String get searchPrompt => 'Type at least two characters';

  @override
  String searchEmpty(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmpty => 'You have not saved any supplication yet';

  @override
  String get favoritesEmptyHint =>
      'Tap the bookmark icon on a supplication to save it here';

  @override
  String get addedToFavorites => 'Saved to favorites';

  @override
  String get removedFromFavorites => 'Removed from favorites';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageGroup => 'Language';

  @override
  String get settingsAppLanguage => 'App language';

  @override
  String get settingsTranslationLanguage => 'Translation language';

  @override
  String get settingsAppearanceGroup => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get settingsReadingGroup => 'Reading';

  @override
  String get arabicFontSize => 'Arabic text size';

  @override
  String get translationFontSize => 'Translation text size';

  @override
  String get showTransliteration => 'Show transliteration';

  @override
  String get keepScreenOn => 'Keep screen awake while reading';

  @override
  String get settingsAboutGroup => 'About';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutContentSource => 'Content source';

  @override
  String get resetToDefaults => 'Reset to defaults';

  @override
  String get readingSettings => 'Reading settings';

  @override
  String get sampleDataBanner =>
      'Sample content. Replace assets/data/duas.json with the final texts.';

  @override
  String get actionShare => 'Share';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCopied => 'Copied';

  @override
  String get actionFavorite => 'Save';

  @override
  String get actionUnfavorite => 'Remove from favorites';

  @override
  String get actionPlay => 'Play';

  @override
  String get actionPause => 'Pause';

  @override
  String get labelArabic => 'Arabic text';

  @override
  String get labelTransliteration => 'Transliteration';

  @override
  String get labelTranslation => 'Translation';

  @override
  String get labelSource => 'Source';

  @override
  String duaNumber(int number) {
    return 'No. $number';
  }

  @override
  String get languageKyrgyz => 'Kyrgyz';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'System language';

  @override
  String get emptyContentTitle => 'No content yet';

  @override
  String get emptyContentBody =>
      'The texts have not been added to the app yet. As soon as assets/data/duas.json is filled in, everything appears here automatically.';

  @override
  String get translationMissing =>
      'There is no translation into this language yet';

  @override
  String get audioUnavailable => 'Audio could not be played';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get retry => 'Retry';
}
