import 'package:flutter/material.dart';

/// Maps the optional `"icon"` key of a section in `duas.json` to a Material
/// icon. Unknown or missing keys fall back to a neutral book icon.
IconData sectionIcon(String? key) {
  switch (key) {
    case 'morning':
      return Icons.wb_twilight_rounded;
    case 'evening':
      return Icons.nightlight_round;
    case 'night':
      return Icons.bedtime_rounded;
    case 'quran':
      return Icons.menu_book_rounded;
    case 'prophet':
      return Icons.auto_stories_rounded;
    case 'protection':
      return Icons.shield_moon_rounded;
    case 'ramadan':
      return Icons.brightness_3_rounded;
    case 'hajj':
      return Icons.mosque_rounded;
    case 'travel':
      return Icons.flight_takeoff_rounded;
    case 'health':
      return Icons.healing_rounded;
    case 'family':
      return Icons.family_restroom_rounded;
    case 'rizq':
      return Icons.spa_rounded;
    case 'forgiveness':
      return Icons.volunteer_activism_rounded;
    case 'gratitude':
      return Icons.favorite_rounded;
    default:
      return Icons.bookmark_rounded;
  }
}
