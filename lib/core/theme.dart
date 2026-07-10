import 'package:flutter/material.dart';

import '../domain/cards/faction.dart';

/// Cartoonist Hades-2-inspired palette (architecture §6.4).
class GameTheme {
  GameTheme._();

  static const Color background = Color(0xFF1A0E2E);
  static const Color voidColor = Color(0xFF0B0617);
  static const Color surface = Color(0xFF2A1F4A);
  static const Color surfaceDeep = Color(0xFF160B2C);
  static const Color accent = Color(0xFFE0B040); // gold
  static const Color accentBright = Color(0xFFFFD968);
  static const Color playerTint = Color(0xFFFFD089); // warm glow
  static const Color enemyTint = Color(0xFFB388FF); // cool purple glow

  static const Map<Faction, Color> factionColors = {
    Faction.olympian: Color(0xFFE0B040), // gold
    Faction.titan: Color(0xFF2A6B6B), // dark teal
    Faction.underworld: Color(0xFF6B2A8E), // deep purple
    Faction.monster: Color(0xFFB22A2A), // dark red
    Faction.hero: Color(0xFFD8DCE6), // silver-white
  };

  static Color colorFor(Faction f) => factionColors[f] ?? accent;

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      secondary: enemyTint,
      surface: surface,
    ),
    scaffoldBackgroundColor: background,
    splashFactory: NoSplash.splashFactory,
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontWeight: FontWeight.w900,
        letterSpacing: 2,
        color: Colors.white,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
      bodyMedium: TextStyle(color: Color(0xFFD9CFF0)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: accent,
    ),
  );
}
