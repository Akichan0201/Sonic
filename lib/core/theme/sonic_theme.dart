import 'package:flutter/material.dart';
import 'package:sonic/core/theme/sonic_ui_system.dart';

class SonicTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SonicUI.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SonicUI.primary,
        brightness: Brightness.dark,
        surface: SonicUI.surface,
        background: SonicUI.background,
      ),
      textTheme: TextTheme(
        displayLarge: SonicUI.h1,
        bodyLarge: SonicUI.body,
        bodyMedium: SonicUI.body.copyWith(fontSize: 14, color: SonicUI.muted),
        labelSmall: SonicUI.label,
      ),
      cardTheme: CardThemeData(
        color: SonicUI.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SonicUI.radius)),
        elevation: 0,
      ),
    );
  }
}
