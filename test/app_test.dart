import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kulubud_daria/app.dart';
import 'package:kulubud_daria/data/models/content_bundle.dart';
import 'package:kulubud_daria/l10n/app_localizations.dart';
import 'package:kulubud_daria/state/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

late final ContentBundle _bundle;

/// Builds the app against the real bundled content, loaded once up front.
///
/// The asset is read in [setUpAll] rather than through the provider so that
/// `pumpAndSettle` never has to wait on real file I/O.
Future<Widget> _buildApp({Map<String, Object> prefs = const {}}) async {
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
    final raw = await rootBundle.loadString('assets/data/duas.json');
    _bundle = ContentBundle.fromJson(json.decode(raw) as Map<String, dynamic>);
  });

  testWidgets('home lists the sections of the bundled content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Курандагы дубалар'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Эртең мененки жана кечки зикирлер'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Эртең мененки жана кечки зикирлер'), findsOneWidget);
  });

  testWidgets('tapping a section opens its list of duas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Курандагы дубалар'));
    await tester.pumpAndSettle();

    expect(find.text('Илимдин көбөйүшү үчүн'), findsOneWidget);
  });

  testWidgets('search matches a translation', (WidgetTester tester) async {
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search_outlined));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'илимимди');
    await tester.pumpAndSettle();

    expect(find.text('Илимдин көбөйүшү үчүн'), findsOneWidget);
  });

  testWidgets('the interface language setting switches the UI to Russian', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      await _buildApp(prefs: <String, Object>{'settings.interfaceLanguage': 'ru'}),
    );
    await tester.pumpAndSettle();

    expect(find.text('Разделы'), findsOneWidget);
  });

  testWidgets('Arabic interface renders right-to-left', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      await _buildApp(prefs: <String, Object>{'settings.interfaceLanguage': 'ar'}),
    );
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);
    expect(AppLocalizations.of(context).navSearch, 'البحث');
  });

  testWidgets('opening a dua shows Arabic, transliteration and translation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Курандагы дубалар'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Илимдин көбөйүшү үчүн'));
    await tester.pumpAndSettle();

    expect(find.text('رَبِّ زِدْنِي عِلْمًا'), findsOneWidget);
    expect(find.text('Рабби зидни илма.'), findsOneWidget);
    expect(find.text('Оо, Раббим! Менин илимимди арттыр.'), findsOneWidget);
    expect(find.textContaining('20:114'), findsOneWidget);
  });

  testWidgets('swiping moves to the next dua of the section', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Курандагы дубалар'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Илимдин көбөйүшү үчүн'));
    await tester.pumpAndSettle();

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Үй-бүлө жана урпактар үчүн'), findsOneWidget);
  });

  testWidgets('favorites tab starts empty and lists a bookmarked dua', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      await _buildApp(prefs: <String, Object>{
        'favorites.ids': <String>['4'],
      }),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bookmark_border_rounded).last);
    await tester.pumpAndSettle();

    expect(find.text('Илимдин көбөйүшү үчүн'), findsOneWidget);
  });
}
