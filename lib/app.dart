import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_language.dart';
import 'core/theme.dart';
import 'features/home/home_shell.dart';
import 'l10n/app_localizations.dart';
import 'state/app_settings.dart';
import 'state/providers.dart';

class KulubudDariaApp extends ConsumerWidget {
  const KulubudDariaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final isSepia = settings.themeChoice == AppThemeChoice.sepia;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: settings.interfaceLanguage?.locale,
      localeListResolutionCallback: _resolveLocale,
      theme: isSepia ? AppTheme.sepia : AppTheme.light,
      darkTheme: isSepia ? AppTheme.sepia : AppTheme.dark,
      themeMode: _themeMode(settings.themeChoice),
      home: const HomeShell(),
    );
  }

  /// Picks the first device language the app speaks. Unlike the framework
  /// default this falls back to Kyrgyz rather than to the first supported
  /// locale, so a phone set to Turkish or English still opens in Kyrgyz.
  Locale _resolveLocale(List<Locale>? deviceLocales, Iterable<Locale> supported) {
    for (final deviceLocale in deviceLocales ?? const <Locale>[]) {
      for (final locale in supported) {
        if (locale.languageCode == deviceLocale.languageCode) return locale;
      }
    }
    return AppLanguage.kyrgyz.locale;
  }

  ThemeMode _themeMode(AppThemeChoice choice) {
    switch (choice) {
      case AppThemeChoice.system:
        return ThemeMode.system;
      case AppThemeChoice.light:
      case AppThemeChoice.sepia:
        return ThemeMode.light;
      case AppThemeChoice.dark:
        return ThemeMode.dark;
    }
  }
}
