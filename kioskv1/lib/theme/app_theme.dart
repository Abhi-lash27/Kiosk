import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// DrivePass design tokens & MaterialTheme
abstract class AppTheme {
  // ── Palette ──────────────────────────────────────────
  static const Color bgVoid     = Color(0xFF050810);
  static const Color bgDeep     = Color(0xFF080D1A);
  static const Color bgCard     = Color(0xFF0D1428);
  static const Color bgElevated = Color(0xFF111C38);

  static const Color accentPrime   = Color(0xFF00D4FF);
  static const Color accentGlow    = Color(0xFF0090FF);
  static const Color accentGold    = Color(0xFFFFC44D);
  static const Color accentSuccess = Color(0xFF00FFA3);
  static const Color accentDanger  = Color(0xFFFF4D6D);

  static const Color textBright = Color(0xFFF0F6FF);
  static const Color textMid    = Color(0xFF8BA4CC);
  static const Color textDim    = Color(0xFF3D5278);

  static const Color borderSubtle = Color(0x1F00D4FF); // 12% opacity
  static const Color borderMid    = Color(0x4000D4FF); // 25% opacity

  // ── Gradients ─────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentGlow, accentPrime],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C98A), accentSuccess],
  );

  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgDeep, bgVoid],
  );

  // ── Shadows / Glows ───────────────────────────────────
  static List<BoxShadow> glowPrime = [
    BoxShadow(color: accentPrime.withOpacity(0.3), blurRadius: 40, spreadRadius: 0),
    BoxShadow(color: accentGlow.withOpacity(0.15), blurRadius: 80, spreadRadius: 0),
  ];

  static List<BoxShadow> glowGold = [
    BoxShadow(color: accentGold.withOpacity(0.4), blurRadius: 30, spreadRadius: 0),
  ];

  static List<BoxShadow> glowSuccess = [
    BoxShadow(color: accentSuccess.withOpacity(0.4), blurRadius: 30, spreadRadius: 0),
  ];

  // ── Card Decoration ───────────────────────────────────
  static BoxDecoration glassCard({Color? borderColor}) => BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xE60D1428), Color(0xF2080D1A)],
    ),
    border: Border.all(color: borderColor ?? borderSubtle, width: 1),
    borderRadius: BorderRadius.circular(16),
  );

  // ── Text Styles ───────────────────────────────────────
  static TextStyle get displayLarge => const TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 64, fontWeight: FontWeight.w700,
    letterSpacing: 8, color: textBright,
  );

  static TextStyle get displayMedium => const TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 36, fontWeight: FontWeight.w600,
    letterSpacing: 4, color: textBright,
  );

  static TextStyle get headingLarge => const TextStyle(
    fontFamily: 'Rajdhani',
    fontSize: 24, fontWeight: FontWeight.w600,
    letterSpacing: 2, color: textBright,
  );

  static TextStyle get labelCaps => const TextStyle(
    fontSize: 11, fontWeight: FontWeight.w600,
    letterSpacing: 3, color: textDim,
  );

  static TextStyle get labelAccent => TextStyle(
    fontSize: 11, fontWeight: FontWeight.w600,
    letterSpacing: 3, color: accentPrime,
  );

  static TextStyle get mono => GoogleFonts.spaceMono(
    fontSize: 14, color: textBright, letterSpacing: 1,
  );

  // ── Material Theme ────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgVoid,
      colorScheme: const ColorScheme.dark(
        primary: accentPrime,
        secondary: accentGold,
        surface: bgCard,
        error: accentDanger,
      ),
      fontFamily: 'Outfit',
      useMaterial3: true,
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyLarge: const TextStyle(color: textBright),
        bodyMedium: const TextStyle(color: textMid),
        bodySmall: const TextStyle(color: textDim),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentGlow,
          foregroundColor: Colors.black,
          minimumSize: const Size(160, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentPrime,
          side: const BorderSide(color: borderMid),
          minimumSize: const Size(140, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(
            fontFamily: 'Rajdhani',
            fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: accentPrime, width: 1.5),
        ),
        labelStyle: const TextStyle(color: textDim),
        hintStyle: const TextStyle(color: textDim),
      ),
      dividerColor: borderSubtle,
      cardColor: bgCard,
    );
  }
}
