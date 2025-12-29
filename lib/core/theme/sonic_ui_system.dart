import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SonicUI {
  // 1. Color Palette (Derived from HSL specs)
  static const Color background = Color(0xFF0F1115); // Deep Matte Navy/Grey
  static const Color surface = Color(0xFF1A1D23);    // Card Surface
  
  static const Color primary = Color(0xFF00D1FF);    // Cyan 180°
  static const Color secondary = Color(0xFF8B5CF6);  // Purple 270° (Muted/Modern)
  static const Color accent = Color(0xFFF97316);     // Orange 25°
  
  static const Color success = Color(0xFF22C55E);    // Green 145°
  static const Color warning = Color(0xFFFBBF24);    // Amber 45°
  static const Color destructive = Color(0xFFEF4444); // Red 0°
  
  static const Color muted = Color(0xFF94A3B8);      // Gray 240° (Muted Text/Icons)
  
  // 2. Fretboard-Specific Colors
  static const Color bgFretWood = Color(0xFF1A1D23);
  static const Color borderFretLine = Color(0xFF334155);
  static const Color bgString = Color(0xFF64748B);
  
  static const Color bgNoteActive = primary;
  static const Color bgNoteCorrect = success;
  static const Color bgNoteWrong = destructive;

  // 3. Fretboard Constants (Inherited)
  static const double radius = 16.0;

  // 4. Typography (Outfit for Display/Body, Space Mono for Technical)
  static TextStyle get h1 => GoogleFonts.outfit(
    color: Colors.white,
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.2,
  );

  static TextStyle get body => GoogleFonts.outfit(
    color: Colors.white,
    fontSize: 16,
    height: 1.5,
  );

  static TextStyle get label => GoogleFonts.spaceMono(
    color: muted,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.1,
  );

  static TextStyle get mono => GoogleFonts.spaceMono(
    color: Colors.white,
    fontSize: 14,
  );

  // 5. Utility Styles (Gradients & Glows)
  static const Gradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.4),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static BoxDecoration get glass => BoxDecoration(
    color: Colors.white.withOpacity(0.05),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
  );

  // Backward Compatibility Tokens
  static const Color textMain = Colors.white;
  static const Color textMuted = muted;
  static const Color disabled = Color(0xFF334155);
  static const Color woodDark = bgFretWood;
  static const Color stringSilver = bgString;
  static const Color fretWire = borderFretLine;
}
