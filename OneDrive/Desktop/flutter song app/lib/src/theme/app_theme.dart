import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1DB954),
        brightness: Brightness.dark,
        primary: const Color(0xFF1DB954),
        secondary: const Color(0xFF1DB954),
      ),
      scaffoldBackgroundColor: const Color(0xFF0F1115),
      useMaterial3: true,
    );

    final textTheme = GoogleFonts.urbanistTextTheme(base.textTheme).apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black.withOpacity(0.75),
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF10131A),
        selectedItemColor: Color(0xFF1DB954),
        unselectedItemColor: Colors.white70,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: Colors.white.withOpacity(0.075),
        selectedColor: const Color(0xFF1DB954),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        labelStyle: textTheme.labelLarge,
      ),
      cardTheme: CardTheme(
        color: Colors.white.withOpacity(0.04),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: const Color(0xFF1DB954),
        inactiveTrackColor: Colors.white24,
        thumbColor: const Color(0xFF1DB954),
      ),
    );
  }
}

