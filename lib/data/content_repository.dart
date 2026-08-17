import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'models/content_bundle.dart';

/// Loads the bundled content file. The app is offline-first: everything lives
/// in `assets/data/duas.json`, so no network call is needed to read a dua.
class ContentRepository {
  const ContentRepository();

  static const String assetPath = 'assets/data/duas.json';

  Future<ContentBundle> load() async {
    final String raw;
    try {
      raw = await rootBundle.loadString(assetPath);
    } on FlutterError {
      // Asset missing entirely — treat it as "texts not delivered yet".
      return ContentBundle.empty;
    }
    if (raw.trim().isEmpty) return ContentBundle.empty;

    final decoded = json.decode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'duas.json must contain a JSON object with "sections" and "duas".',
      );
    }
    return ContentBundle.fromJson(decoded);
  }
}
