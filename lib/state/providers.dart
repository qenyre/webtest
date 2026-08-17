import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_language.dart';
import '../data/content_repository.dart';
import '../data/models/content_bundle.dart';
import '../data/models/dua.dart';
import 'app_settings.dart';

/// Overridden in `main()` once SharedPreferences has been opened.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>(
  (Ref ref) => throw UnimplementedError('sharedPreferencesProvider'),
);

final Provider<ContentRepository> contentRepositoryProvider =
    Provider<ContentRepository>((Ref ref) => const ContentRepository());

final FutureProvider<ContentBundle> contentProvider =
    FutureProvider<ContentBundle>(
  (Ref ref) => ref.watch(contentRepositoryProvider).load(),
);

final NotifierProvider<SettingsNotifier, AppSettings> settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

final NotifierProvider<FavoritesNotifier, Set<String>> favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

final NotifierProvider<LastReadNotifier, String?> lastReadProvider =
    NotifierProvider<LastReadNotifier, String?>(LastReadNotifier.new);

/// The dua the reader opened most recently, if it still exists in the bundle.
final Provider<Dua?> lastReadDuaProvider = Provider<Dua?>((Ref ref) {
  final id = ref.watch(lastReadProvider);
  if (id == null) return null;
  return ref.watch(contentProvider).value?.dua(id);
});

/// Saved duas in reading order.
final Provider<List<Dua>> favoriteDuasProvider = Provider<List<Dua>>((Ref ref) {
  final ids = ref.watch(favoritesProvider);
  final bundle = ref.watch(contentProvider).value;
  if (bundle == null || ids.isEmpty) return const <Dua>[];
  return bundle.duas.where((Dua dua) => ids.contains(dua.id)).toList();
});

class _Keys {
  static const String interfaceLanguage = 'settings.interfaceLanguage';
  static const String translationLanguage = 'settings.translationLanguage';
  static const String theme = 'settings.theme';
  static const String arabicFontSize = 'settings.arabicFontSize';
  static const String translationFontSize = 'settings.translationFontSize';
  static const String showTransliteration = 'settings.showTransliteration';
  static const String keepScreenOn = 'settings.keepScreenOn';
  static const String favorites = 'favorites.ids';
  static const String lastRead = 'reading.lastDuaId';
}

class SettingsNotifier extends Notifier<AppSettings> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = _prefs;
    final themeName = prefs.getString(_Keys.theme);
    return AppSettings(
      interfaceLanguage:
          AppLanguage.fromCode(prefs.getString(_Keys.interfaceLanguage)),
      translationLanguage:
          AppLanguage.fromCode(prefs.getString(_Keys.translationLanguage)) ??
              AppLanguage.kyrgyz,
      themeChoice: AppThemeChoice.values.firstWhere(
        (AppThemeChoice choice) => choice.name == themeName,
        orElse: () => AppThemeChoice.system,
      ),
      arabicFontSize: prefs.getDouble(_Keys.arabicFontSize) ??
          AppSettings.defaultArabicFontSize,
      translationFontSize: prefs.getDouble(_Keys.translationFontSize) ??
          AppSettings.defaultTranslationFontSize,
      showTransliteration: prefs.getBool(_Keys.showTransliteration) ?? true,
      keepScreenOn: prefs.getBool(_Keys.keepScreenOn) ?? false,
    );
  }

  Future<void> setInterfaceLanguage(AppLanguage? language) async {
    state = state.copyWith(
      interfaceLanguage: language,
      clearInterfaceLanguage: language == null,
    );
    if (language == null) {
      await _prefs.remove(_Keys.interfaceLanguage);
    } else {
      await _prefs.setString(_Keys.interfaceLanguage, language.code);
    }
  }

  Future<void> setTranslationLanguage(AppLanguage language) async {
    state = state.copyWith(translationLanguage: language);
    await _prefs.setString(_Keys.translationLanguage, language.code);
  }

  Future<void> setThemeChoice(AppThemeChoice choice) async {
    state = state.copyWith(themeChoice: choice);
    await _prefs.setString(_Keys.theme, choice.name);
  }

  Future<void> setArabicFontSize(double size) async {
    final clamped = size.clamp(
      AppSettings.minArabicFontSize,
      AppSettings.maxArabicFontSize,
    );
    state = state.copyWith(arabicFontSize: clamped);
    await _prefs.setDouble(_Keys.arabicFontSize, clamped);
  }

  Future<void> setTranslationFontSize(double size) async {
    final clamped = size.clamp(
      AppSettings.minTranslationFontSize,
      AppSettings.maxTranslationFontSize,
    );
    state = state.copyWith(translationFontSize: clamped);
    await _prefs.setDouble(_Keys.translationFontSize, clamped);
  }

  Future<void> setShowTransliteration(bool value) async {
    state = state.copyWith(showTransliteration: value);
    await _prefs.setBool(_Keys.showTransliteration, value);
  }

  Future<void> setKeepScreenOn(bool value) async {
    state = state.copyWith(keepScreenOn: value);
    await _prefs.setBool(_Keys.keepScreenOn, value);
  }

  Future<void> resetReadingSettings() async {
    state = state.copyWith(
      arabicFontSize: AppSettings.defaultArabicFontSize,
      translationFontSize: AppSettings.defaultTranslationFontSize,
      showTransliteration: true,
    );
    await _prefs.setDouble(
      _Keys.arabicFontSize,
      AppSettings.defaultArabicFontSize,
    );
    await _prefs.setDouble(
      _Keys.translationFontSize,
      AppSettings.defaultTranslationFontSize,
    );
    await _prefs.setBool(_Keys.showTransliteration, true);
  }
}

class FavoritesNotifier extends Notifier<Set<String>> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  Set<String> build() =>
      (_prefs.getStringList(_Keys.favorites) ?? const <String>[]).toSet();

  bool contains(String id) => state.contains(id);

  /// Returns `true` when the dua ends up saved.
  Future<bool> toggle(String id) async {
    final next = state.toSet();
    final added = next.add(id);
    if (!added) next.remove(id);
    state = next;
    await _prefs.setStringList(_Keys.favorites, next.toList());
    return added;
  }

  Future<void> clear() async {
    state = <String>{};
    await _prefs.remove(_Keys.favorites);
  }
}

class LastReadNotifier extends Notifier<String?> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  String? build() => _prefs.getString(_Keys.lastRead);

  Future<void> set(String id) async {
    if (state == id) return;
    state = id;
    await _prefs.setString(_Keys.lastRead, id);
  }
}
