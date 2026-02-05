import 'package:flutter/material.dart';

class AppTheme {
  static const _green = Color(0xFF16A34A);

  static ThemeData light() {
    final cs =
        ColorScheme.fromSeed(seedColor: _green, brightness: Brightness.light);
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      appBarTheme: const AppBarTheme(
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }

  static ThemeData dark() {
    final cs =
        ColorScheme.fromSeed(seedColor: _green, brightness: Brightness.dark);
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: const Color(0xFF0E0F10),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF141516),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Color(0xFF121314),
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
