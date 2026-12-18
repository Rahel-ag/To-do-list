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
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
      surface: const Color(0xFF2A3B3E),
      surfaceContainerLow: const Color(0xFF364B4F),
    ),
    scaffoldBackgroundColor: const Color(0xFF2A3B3E),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0D7377),
      foregroundColor: Colors.white,
    ),
  );
}
