import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      theme: isSepia ? AppTheme.sepia : AppTheme.light,
      darkTheme: isSepia ? AppTheme.sepia : AppTheme.dark,
      themeMode: _themeMode(settings.themeChoice),
      home: const HomeShell(),
    );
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
