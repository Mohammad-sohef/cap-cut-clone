import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LuminaTheme {
  static const Color background = Color(0xFF0F0F0F);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceLight = Color(0xFF2A2A2A);
  static const Color surfaceHighlight = Color(0xFF3A3A3A);
  static const Color primary = Color(0xFF7C3AED); // Purple
  static const Color secondary = Color(0xFF3B82F6); // Blue
  static const Color accent = Color(0xFF10B981); // Emerald/Success
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color danger = Color(0xFFEF4444);

  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        error: danger,
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme.copyWith(
          displayLarge: const TextStyle(color: textLight, fontWeight: FontWeight.bold, fontSize: 32),
          displayMedium: const TextStyle(color: textLight, fontWeight: FontWeight.bold, fontSize: 28),
          bodyLarge: const TextStyle(color: textLight, fontSize: 16),
          bodyMedium: const TextStyle(color: textLight, fontSize: 14),
          labelLarge: const TextStyle(color: textLight, fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      useMaterial3: true,
    );
  }
}
