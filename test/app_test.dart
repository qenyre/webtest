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

/// Pumps the app against the real bundled content, loaded once up front.
///
/// The asset is read in [setUpAll] rather than through the provider so that
/// `pumpAndSettle` never has to wait on real file I/O. [locale] stands in for
/// the phone's system language; the interface follows it unless a language was
/// picked in the settings.
Future<void> _pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  String locale = 'ky',
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  tester.platformDispatcher.localesTestValue = <Locale>[Locale(locale)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(instance),
        contentProvider.overrideWith((Ref ref) => _bundle),
      ],
      child: const KulubudDariaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final raw = await rootBundle.loadString('assets/data/duas.json');
    _bundle = ContentBundle.fromJson(json.decode(raw) as Map<String, dynamic>);
  });

  /// Contents -> first section -> its first-listed entry.
  Future<void> openFirstDua(WidgetTester tester, String section, String entry) async {
    await tester.tap(find.text(section));
    await tester.pumpAndSettle();
    await tester.tap(find.text(entry));
    await tester.pumpAndSettle();
  }

  testWidgets('the contents screen lists the sections', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Курандагы дубалар'), findsOneWidget);
    expect(find.text('Эртең мененки жана кечки зикирлер'), findsOneWidget);
  });

  testWidgets('a section folds open to reveal its entries', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Илимдин көбөйүшү үчүн'), findsNothing);

    await tester.tap(find.text('Курандагы дубалар'));
    await tester.pumpAndSettle();

    expect(find.text('Илимдин көбөйүшү үчүн'), findsOneWidget);
  });

  testWidgets('search from the contents screen matches a translation', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);

    await tester.enterText(find.byType(TextField), 'илимимди');
    await tester.pumpAndSettle();

    expect(find.text('Илимдин көбөйүшү үчүн'), findsOneWidget);
    // The rest of the contents is replaced by the results.
    expect(find.text('Эртең мененки жана кечки зикирлер'), findsNothing);
  });

  testWidgets('the reader opens on the Arabic tab and switches to the translation', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await openFirstDua(tester, 'Курандагы дубалар', 'Илимдин көбөйүшү үчүн');

    expect(find.text('رَبِّ زِدْنِي عِلْمًا'), findsOneWidget);
    expect(find.text('Оо, Раббим! Менин илимимди арттыр.'), findsNothing);

    await tester.tap(find.text('Кыргызча'));
    await tester.pumpAndSettle();

    expect(find.text('Оо, Раббим! Менин илимимди арттыр.'), findsOneWidget);
    expect(find.textContaining('20:114'), findsOneWidget);
  });

  testWidgets('the pager walks to the next entry of the section', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await openFirstDua(tester, 'Курандагы дубалар', 'Илимдин көбөйүшү үчүн');

    expect(find.text('4 / 6'), findsOneWidget);

    await tester.tap(find.text('Кийинки'));
    await tester.pumpAndSettle();

    expect(find.text('5 / 6'), findsOneWidget);
    expect(find.text('Үй-бүлө жана урпактар үчүн'), findsOneWidget);
  });

  testWidgets('the pager stops at both ends of the list', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    await openFirstDua(
      tester,
      'Эртең мененки жана кечки зикирлер',
      'Таң атканда окула турган зикир',
    );

    expect(find.text('1 / 1'), findsOneWidget);
    expect(
      tester.widget<TextButton>(
        find.ancestor(
          of: find.text('Кийинки'),
          matching: find.byType(TextButton),
        ),
      ).onPressed,
      isNull,
    );
  });

  testWidgets('the interface language setting switches the UI to Russian', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, prefs: <String, Object>{'settings.interfaceLanguage': 'ru'});

    expect(find.text('Содержание'), findsWidgets);
  });

  testWidgets('Arabic interface renders right-to-left', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester, prefs: <String, Object>{'settings.interfaceLanguage': 'ar'});

    final BuildContext context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);
    expect(AppLocalizations.of(context).navContents, 'المحتويات');
  });

  testWidgets('favorites lists a bookmarked entry', (WidgetTester tester) async {
    await _pumpApp(tester, prefs: <String, Object>{
        'favorites.ids': <String>['4'],
      });

    await tester.tap(find.byIcon(Icons.bookmark_border_rounded).last);
    await tester.pumpAndSettle();

    expect(find.text('Илимдин көбөйүшү үчүн'), findsOneWidget);
  });
}
