import '../core/app_language.dart';

enum AppThemeChoice { system, light, dark, sepia }

/// Everything the reader can configure. Persisted in SharedPreferences.
class AppSettings {
  const AppSettings({
    this.interfaceLanguage,
    this.translationLanguage = AppLanguage.kyrgyz,
    this.themeChoice = AppThemeChoice.system,
    this.arabicFontSize = defaultArabicFontSize,
    this.translationFontSize = defaultTranslationFontSize,
    this.showTransliteration = true,
    this.keepScreenOn = false,
  });

  /// `null` means "follow the device language".
  final AppLanguage? interfaceLanguage;
  final AppLanguage translationLanguage;
  final AppThemeChoice themeChoice;
  final double arabicFontSize;
  final double translationFontSize;
  final bool showTransliteration;
  final bool keepScreenOn;

  static const double minArabicFontSize = 20;
  static const double maxArabicFontSize = 48;
  static const double defaultArabicFontSize = 30;

  static const double minTranslationFontSize = 13;
  static const double maxTranslationFontSize = 28;
  static const double defaultTranslationFontSize = 17;

  static const AppSettings defaults = AppSettings();

  AppSettings copyWith({
    AppLanguage? interfaceLanguage,
    bool clearInterfaceLanguage = false,
    AppLanguage? translationLanguage,
    AppThemeChoice? themeChoice,
    double? arabicFontSize,
    double? translationFontSize,
    bool? showTransliteration,
    bool? keepScreenOn,
  }) {
    return AppSettings(
      interfaceLanguage: clearInterfaceLanguage
          ? null
          : (interfaceLanguage ?? this.interfaceLanguage),
      translationLanguage: translationLanguage ?? this.translationLanguage,
      themeChoice: themeChoice ?? this.themeChoice,
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      translationFontSize: translationFontSize ?? this.translationFontSize,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.interfaceLanguage == interfaceLanguage &&
      other.translationLanguage == translationLanguage &&
      other.themeChoice == themeChoice &&
      other.arabicFontSize == arabicFontSize &&
      other.translationFontSize == translationFontSize &&
      other.showTransliteration == showTransliteration &&
      other.keepScreenOn == keepScreenOn;

  @override
  int get hashCode => Object.hash(
        interfaceLanguage,
        translationLanguage,
        themeChoice,
        arabicFontSize,
        translationFontSize,
        showTransliteration,
        keepScreenOn,
      );
}
