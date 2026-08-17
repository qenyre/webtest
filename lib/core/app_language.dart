import 'dart:ui';

/// Languages the app can display its interface and its translations in.
///
/// [code] is the key used both for [Locale] resolution and for the
/// language-keyed maps inside `assets/data/duas.json`.
enum AppLanguage {
  kyrgyz('ky'),
  arabic('ar'),
  russian('ru'),
  english('en');

  const AppLanguage(this.code);

  final String code;

  Locale get locale => Locale(code);

  bool get isRtl => this == AppLanguage.arabic;

  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  static AppLanguage? fromCode(String? code) {
    if (code == null) return null;
    for (final language in AppLanguage.values) {
      if (language.code == code) return language;
    }
    return null;
  }

  /// Languages offered as a translation language. English is interface-only
  /// until English texts are supplied.
  static const List<AppLanguage> translationOptions = <AppLanguage>[
    AppLanguage.kyrgyz,
    AppLanguage.arabic,
    AppLanguage.russian,
  ];
}
