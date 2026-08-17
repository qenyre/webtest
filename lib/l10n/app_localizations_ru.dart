// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Кулюбу-д-Дария';

  @override
  String get appSubtitle => 'Сборник молитв-дуа';

  @override
  String get navHome => 'Главная';

  @override
  String get navSearch => 'Поиск';

  @override
  String get navFavorites => 'Избранное';

  @override
  String get navSettings => 'Настройки';

  @override
  String get sectionsTitle => 'Разделы';

  @override
  String get allDuas => 'Все дуа';

  @override
  String get duaOfTheDay => 'Дуа дня';

  @override
  String get continueReading => 'Продолжить чтение';

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дуа',
      many: '$count дуа',
      few: '$count дуа',
      one: '$count дуа',
      zero: 'Нет дуа',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Поиск по тексту и переводу';

  @override
  String get searchPrompt => 'Введите хотя бы два символа';

  @override
  String searchEmpty(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count результата',
      many: '$count результатов',
      few: '$count результата',
      one: '$count результат',
    );
    return '$_temp0';
  }

  @override
  String get favoritesTitle => 'Избранное';

  @override
  String get favoritesEmpty => 'Вы пока ничего не сохранили';

  @override
  String get favoritesEmptyHint =>
      'Нажмите на закладку у дуа, чтобы сохранить её здесь';

  @override
  String get addedToFavorites => 'Добавлено в избранное';

  @override
  String get removedFromFavorites => 'Удалено из избранного';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsLanguageGroup => 'Язык';

  @override
  String get settingsAppLanguage => 'Язык приложения';

  @override
  String get settingsTranslationLanguage => 'Язык перевода';

  @override
  String get settingsAppearanceGroup => 'Оформление';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSepia => 'Сепия';

  @override
  String get settingsReadingGroup => 'Чтение';

  @override
  String get arabicFontSize => 'Размер арабского текста';

  @override
  String get translationFontSize => 'Размер текста перевода';

  @override
  String get showTransliteration => 'Показывать транскрипцию';

  @override
  String get keepScreenOn => 'Не гасить экран при чтении';

  @override
  String get settingsAboutGroup => 'О приложении';

  @override
  String get aboutVersion => 'Версия';

  @override
  String get aboutContentSource => 'Источник текстов';

  @override
  String get resetToDefaults => 'Сбросить настройки';

  @override
  String get readingSettings => 'Настройки чтения';

  @override
  String get sampleDataBanner =>
      'Демонстрационные данные. Замените assets/data/duas.json финальными текстами.';

  @override
  String get actionShare => 'Поделиться';

  @override
  String get actionCopy => 'Копировать';

  @override
  String get actionCopied => 'Скопировано';

  @override
  String get actionFavorite => 'Сохранить';

  @override
  String get actionUnfavorite => 'Убрать из избранного';

  @override
  String get actionPlay => 'Воспроизвести';

  @override
  String get actionPause => 'Пауза';

  @override
  String get labelArabic => 'Арабский текст';

  @override
  String get labelTransliteration => 'Транскрипция';

  @override
  String get labelTranslation => 'Перевод';

  @override
  String get labelSource => 'Источник';

  @override
  String duaNumber(int number) {
    return '№ $number';
  }

  @override
  String get languageKyrgyz => 'Кыргызский';

  @override
  String get languageArabic => 'Арабский';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get languageSystem => 'Язык системы';

  @override
  String get emptyContentTitle => 'Текстов пока нет';

  @override
  String get emptyContentBody =>
      'Тексты ещё не добавлены в приложение. Как только файл assets/data/duas.json будет заполнен, всё появится здесь автоматически.';

  @override
  String get translationMissing => 'Перевода на этот язык пока нет';

  @override
  String get audioUnavailable => 'Не удалось воспроизвести аудио';

  @override
  String get errorTitle => 'Что-то пошло не так';

  @override
  String get retry => 'Повторить';
}
