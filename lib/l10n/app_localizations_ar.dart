// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'القلوب الضارعة';

  @override
  String get appSubtitle => 'مجموعة من الأدعية';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'البحث';

  @override
  String get navFavorites => 'المفضلة';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get sectionsTitle => 'الأقسام';

  @override
  String get allDuas => 'جميع الأدعية';

  @override
  String get duaOfTheDay => 'دعاء اليوم';

  @override
  String get continueReading => 'متابعة القراءة';

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعاء',
      many: '$count دعاءً',
      few: '$count أدعية',
      two: 'دعاءان',
      one: 'دعاء واحد',
      zero: 'لا توجد أدعية',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'ابحث في النص والترجمة';

  @override
  String get searchPrompt => 'اكتب حرفين على الأقل';

  @override
  String searchEmpty(String query) {
    return 'لا توجد نتائج لـ «$query»';
  }

  @override
  String searchResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get favoritesTitle => 'المفضلة';

  @override
  String get favoritesEmpty => 'لم تحفظ أي دعاء بعد';

  @override
  String get favoritesEmptyHint => 'اضغط على أيقونة الحفظ في الدعاء ليظهر هنا';

  @override
  String get addedToFavorites => 'تمت الإضافة إلى المفضلة';

  @override
  String get removedFromFavorites => 'تمت الإزالة من المفضلة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguageGroup => 'اللغة';

  @override
  String get settingsAppLanguage => 'لغة التطبيق';

  @override
  String get settingsTranslationLanguage => 'لغة الترجمة';

  @override
  String get settingsAppearanceGroup => 'المظهر';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSepia => 'بنّي فاتح';

  @override
  String get settingsReadingGroup => 'القراءة';

  @override
  String get arabicFontSize => 'حجم النص العربي';

  @override
  String get translationFontSize => 'حجم نص الترجمة';

  @override
  String get showTransliteration => 'إظهار النقحرة';

  @override
  String get keepScreenOn => 'إبقاء الشاشة مضاءة أثناء القراءة';

  @override
  String get settingsAboutGroup => 'حول التطبيق';

  @override
  String get aboutVersion => 'الإصدار';

  @override
  String get aboutContentSource => 'مصدر النصوص';

  @override
  String get resetToDefaults => 'استعادة الإعدادات الافتراضية';

  @override
  String get readingSettings => 'إعدادات القراءة';

  @override
  String get sampleDataBanner =>
      'محتوى تجريبي. استبدل الملف assets/data/duas.json بالنصوص النهائية.';

  @override
  String get actionShare => 'مشاركة';

  @override
  String get actionCopy => 'نسخ';

  @override
  String get actionCopied => 'تم النسخ';

  @override
  String get actionFavorite => 'حفظ';

  @override
  String get actionUnfavorite => 'إزالة من المفضلة';

  @override
  String get actionPlay => 'تشغيل';

  @override
  String get actionPause => 'إيقاف مؤقت';

  @override
  String get labelArabic => 'النص العربي';

  @override
  String get labelTransliteration => 'النقحرة';

  @override
  String get labelTranslation => 'الترجمة';

  @override
  String get labelSource => 'المصدر';

  @override
  String duaNumber(int number) {
    return 'رقم $number';
  }

  @override
  String get languageKyrgyz => 'القيرغيزية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageRussian => 'الروسية';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get emptyContentTitle => 'لا يوجد محتوى بعد';

  @override
  String get emptyContentBody =>
      'لم تُضَف النصوص إلى التطبيق بعد. بمجرد تعبئة الملف assets/data/duas.json سيظهر كل شيء هنا تلقائيًا.';

  @override
  String get translationMissing => 'لا توجد ترجمة إلى هذه اللغة بعد';

  @override
  String get audioUnavailable => 'تعذّر تشغيل الملف الصوتي';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get retry => 'إعادة المحاولة';
}
