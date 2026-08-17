// Renders the launcher artwork into docs/branding/.
//
//     flutter test tool/app_icon.dart --update-goldens
//     dart run flutter_launcher_icons
//     dart run flutter_native_splash:create
//
// Drawing the icon with Flutter rather than an image editor keeps the Arabic
// shaping correct and the palette identical to the app's own theme.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:kulubud_daria/core/theme.dart';
import 'package:kulubud_daria/widgets/ornament.dart';

const Color _green = Color(0xFF0F6B57);
const Color _cream = Color(0xFFF3E9D2);

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(
      File(path)
          .readAsBytes()
          .then((Uint8List bytes) => ByteData.sublistView(bytes)),
    );
  }
  await loader.load();
}

/// The mark itself: a framed page with the word "duaa" set in Amiri.
class _Mark extends StatelessWidget {
  const _Mark({required this.size, required this.background});

  final double size;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Theme(
        // OrnamentalFrame paints with the primary colour; make that the cream.
        data: ThemeData(
          colorScheme: const ColorScheme.dark(primary: _cream),
        ),
        child: Container(
          width: size,
          height: size,
          color: background,
          alignment: Alignment.center,
          child: SizedBox(
            width: size * 0.74,
            height: size * 0.74,
            child: OrnamentalFrame(
              padding: EdgeInsets.all(size * 0.05),
              strokeScale: size / 190,
              child: Center(
                // Amiri hangs the word slightly high once the diacritics are
                // taken out of the line box; nudge it back to optical centre.
                child: Transform.translate(
                  offset: Offset(0, size * 0.03),
                  child: Text(
                  'دُعَاء',
                  textAlign: TextAlign.center,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                  style: TextStyle(
                    fontFamily: arabicFontFamily,
                    fontSize: size * 0.30,
                    height: 1.0,
                    color: _cream,
                  ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Amiri', <String>[
      'assets/fonts/Amiri-Regular.ttf',
      'assets/fonts/Amiri-Bold.ttf',
    ]);
  });

  Future<void> render(
    WidgetTester tester,
    Widget child,
    Size size,
    String name,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(child);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(SizedBox).first,
      matchesGoldenFile('../docs/branding/$name.png'),
    );
  }

  testWidgets('icon', (WidgetTester tester) async {
    await render(
      tester,
      const SizedBox(
        width: 1024,
        height: 1024,
        child: _Mark(size: 1024, background: _green),
      ),
      const Size(1024, 1024),
      'icon',
    );
  });

  testWidgets('adaptive foreground', (WidgetTester tester) async {
    // Android keeps only the middle ~66% of an adaptive foreground, so the
    // mark is drawn at 0.62 of the canvas with the rest left transparent.
    await render(
      tester,
      const SizedBox(
        width: 1024,
        height: 1024,
        child: Center(
          child: SizedBox(
            width: 660,
            height: 660,
            child: _Mark(size: 660, background: null),
          ),
        ),
      ),
      const Size(1024, 1024),
      'icon_foreground',
    );
  });

  testWidgets('splash', (WidgetTester tester) async {
    await render(
      tester,
      const SizedBox(
        width: 640,
        height: 640,
        child: _Mark(size: 640, background: null),
      ),
      const Size(640, 640),
      'splash',
    );
  });
}
