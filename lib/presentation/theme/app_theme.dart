import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color backgroundTop = Color(0xFF4F2C8C);
  static const Color backgroundBottom = Color(0xFF213A8F);
  static const Color cardBase = Color(0xFF3C4CA6);
  static const Color cardBaseDark = Color(0xFF2C3B8E);
  static const Color accentPurple = Color(0xFFA067FF);
  static const Color accentBlue = Color(0xFF3D7BFF);
  static const Color accentGreen = Color(0xFF2BD97D);
  static const Color accentYellow = Color(0xFFFFC857);

  static ThemeData buildTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      textTheme: GoogleFonts.soraTextTheme(base.textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      scaffoldBackgroundColor: Colors.transparent,
      colorScheme: base.colorScheme.copyWith(
        primary: accentPurple,
        secondary: accentBlue,
        surface: cardBase,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: accentPurple, width: 2),
        ),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
      ),
    );
  }
}
