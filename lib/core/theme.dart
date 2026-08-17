import 'package:flutter/material.dart';

/// Font family bundled in `assets/fonts` and used for every Arabic passage.
const String arabicFontFamily = 'Amiri';

class AppTheme {
  const AppTheme._();

  static const Color _seed = Color(0xFF0F6B57);
  static const Color _sepiaSurface = Color(0xFFF6EEDF);
  static const Color _sepiaSurfaceContainer = Color(0xFFEFE3CD);
  static const Color _sepiaOnSurface = Color(0xFF3B3125);

  static ThemeData get light => _build(
        ColorScheme.fromSeed(seedColor: _seed),
      );

  static ThemeData get dark => _build(
        ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      );

  static ThemeData get sepia => _build(
        ColorScheme.fromSeed(seedColor: const Color(0xFF7A5A2E)).copyWith(
          surface: _sepiaSurface,
          surfaceContainerLowest: _sepiaSurface,
          surfaceContainerLow: const Color(0xFFF2E7D3),
          surfaceContainer: _sepiaSurfaceContainer,
          surfaceContainerHigh: const Color(0xFFE8DAC0),
          onSurface: _sepiaOnSurface,
          onSurfaceVariant: const Color(0xFF5C503E),
        ),
      );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    // Interface strings can be Arabic; not every device ships an Arabic face,
    // so fall back to the one bundled with the app.
    final textTheme = base.textTheme.apply(
      fontFamilyFallback: const <String>[arabicFontFamily],
    );
    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: base.primaryTextTheme.apply(
        fontFamilyFallback: const <String>[arabicFontFamily],
      ),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: base.cardTheme.copyWith(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        space: 1,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
