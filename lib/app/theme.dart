import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
}

class AppTheme {
  static const Color _seed = Color(0xFF0D7377);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
    appBarTheme: const AppBarTheme(
      backgroundColor: _seed,
      foregroundColor: Colors.white,
    ),
  );

  static final dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF1E2B2F),
    appBarTheme: const AppBarTheme(
      backgroundColor: _seed,
      foregroundColor: Colors.white,
    ),
  );
}
