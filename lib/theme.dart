// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/theme.dart - dark store theme with the gold accent.
import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color gold = Color(0xFFE3B341);
  static const Color background = Color(0xFF12121C);
  static const Color surface = Color(0xFF1B1B2A);

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: gold,
        brightness: Brightness.dark,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        centerTitle: true,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
