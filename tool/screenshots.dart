// Renders the app to PNG files in docs/screenshots/.
//
// This is a tool, not part of the test suite: it lives outside test/ so that
// `flutter test` never compares these images. Regenerate them with
//
//     flutter test tool/screenshots.dart --update-goldens
//
// Real fonts are loaded first (DejaVu Sans for Cyrillic/Latin, the bundled
// Amiri for Arabic), otherwise the test engine draws every glyph as a box.

// Analyzer does not treat files outside test/ as tests.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulubud_daria/app.dart';
import 'package:kulubud_daria/data/models/content_bundle.dart';
import 'package:kulubud_daria/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Size _phone = Size(1170, 2532); // logical 390 x 844
const double _pixelRatio = 3;

late final ContentBundle _bundle;

Future<void> _loadFont(String family, Map<String, FontWeight> files) async {
  final loader = FontLoader(family);
  files.forEach((String path, FontWeight weight) {
    loader.addFont(
      File(path)
          .readAsBytes()
          .then((Uint8List bytes) => ByteData.sublistView(bytes)),
    );
  });
  await loader.load();
}

Future<Widget> _app({Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(instance),
      contentProvider.overrideWith((Ref ref) => _bundle),
    ],
    child: const KulubudDariaApp(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // The same faces a real device uses: Roboto (covers Kyrgyz Cyrillic),
    // the Material icon font, and the Amiri face the app ships for Arabic.
    const String sdkFonts = '/opt/flutter/bin/cache/artifacts/material_fonts';
    await _loadFont('Roboto', <String, FontWeight>{
      '$sdkFonts/Roboto-Regular.ttf': FontWeight.w400,
      '$sdkFonts/Roboto-Medium.ttf': FontWeight.w500,
      '$sdkFonts/Roboto-Bold.ttf': FontWeight.w700,
    });
    await _loadFont('MaterialIcons', <String, FontWeight>{
      '$sdkFonts/MaterialIcons-Regular.otf': FontWeight.w400,
    });
    await _loadFont('Amiri', <String, FontWeight>{
      'assets/fonts/Amiri-Regular.ttf': FontWeight.w400,
      'assets/fonts/Amiri-Bold.ttf': FontWeight.w700,
    });

    final raw = await rootBundle.loadString('assets/data/duas.json');
    _bundle = ContentBundle.fromJson(json.decode(raw) as Map<String, dynamic>);
  });

  /// [locale] stands in for the phone's system language, which is what the
  /// app follows unless the reader picked one in the settings.
  Future<void> open(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    String locale = 'ky',
  }) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = _pixelRatio;
    tester.platformDispatcher.localesTestValue = <Locale>[Locale(locale)];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(await _app(prefs: prefs));
    await tester.pumpAndSettle();
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/$name.png'),
    );
  }

  testWidgets('01 home', (WidgetTester tester) async {
    await open(tester);
    await shoot(tester, '01-home-ky');
  });

  testWidgets('02 section list', (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Курандагы дубалар'));
    await tester.pumpAndSettle();
    await shoot(tester, '02-section-ky');
  });

  testWidgets('03 reader', (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Курандагы дубалар'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Үй-бүлө жана урпактар үчүн'));
    await tester.pumpAndSettle();
    await shoot(tester, '03-reader-ky');
  });

  testWidgets('04 reading settings sheet', (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Курандагы дубалар'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Үй-бүлө жана урпактар үчүн'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.format_size_rounded));
    await tester.pumpAndSettle();
    await shoot(tester, '04-reading-settings-ky');
  });

  testWidgets('05 reader in sepia', (WidgetTester tester) async {
    await open(tester, prefs: <String, Object>{'settings.theme': 'sepia'});
    await tester.tap(find.text('Пайгамбарыбыздын (с.а.в.) дубалары'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сейидул-истигфар'));
    await tester.pumpAndSettle();
    await shoot(tester, '05-reader-sepia-ky');
  });

  testWidgets('06 search', (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.search_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'рабб');
    await tester.pumpAndSettle();
    await shoot(tester, '06-search-ky');
  });

  testWidgets('07 settings', (WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await shoot(tester, '07-settings-ky');
  });

  testWidgets('08 home in Arabic, dark', (WidgetTester tester) async {
    await open(tester, prefs: <String, Object>{
      'settings.interfaceLanguage': 'ar',
      'settings.theme': 'dark',
    });
    await shoot(tester, '08-home-ar-dark');
  });

  testWidgets('09 reader in Arabic, dark', (WidgetTester tester) async {
    await open(tester, prefs: <String, Object>{
      'settings.interfaceLanguage': 'ar',
      'settings.translationLanguage': 'ar',
      'settings.theme': 'dark',
    });
    await tester.tap(find.text('أدعية من القرآن الكريم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دعاء خيري الدنيا والآخرة'));
    await tester.pumpAndSettle();
    await shoot(tester, '09-reader-ar-dark');
  });

  testWidgets('10 reader in Russian', (WidgetTester tester) async {
    await open(tester, prefs: <String, Object>{
      'settings.interfaceLanguage': 'ru',
      'settings.translationLanguage': 'ru',
    });
    await tester.tap(find.text('Дуа из Корана'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('О приумножении знаний'));
    await tester.pumpAndSettle();
    await shoot(tester, '10-reader-ru');
  });
}
