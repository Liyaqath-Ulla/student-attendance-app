import 'package:flutter/material.dart';

class AppTheme {
  static const violet = Color(0xFF7C5CFF);
  static const blue = Color(0xFF4C8DFF);
  static const good = Color(0xFF3DDC97);
  static const warn = Color(0xFFFFB84D);
  static const bad = Color(0xFFFF5C7A);

  /// Red below the minimum, amber within 5% above it, green otherwise.
  static Color statusColor(double pct, int min) =>
      pct < min ? bad : (pct < min + 5 ? warn : good);

  /// Gradient shown behind every screen.
  static BoxDecoration backdrop(Brightness b) => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: b == Brightness.dark
              ? const [Color(0xFF17134A), Color(0xFF0A0B1E), Color(0xFF070816)]
              : const [Color(0xFFE6E0FF), Color(0xFFF6F5FF)],
        ),
      );

  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData get light => _build(Brightness.light);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: violet, brightness: b),
      scaffoldBackgroundColor: Colors.transparent,
      cardTheme: CardThemeData(
        color: dark ? const Color(0xFF16173A).withValues(alpha: .85) : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: dark ? Colors.white10 : Colors.black12),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      chipTheme: ChipThemeData(shape: const StadiumBorder()),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor:
            dark ? const Color(0xFF0F1026).withValues(alpha: .95) : Colors.white,
        indicatorColor: violet.withValues(alpha: .28),
      ),
    );
  }
}