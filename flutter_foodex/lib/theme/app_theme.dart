import 'package:flutter/material.dart';

class AppTheme {
  // Brand Colors matching Zomato red aesthetic
  static const Color primaryRed = Color(0xFFE23744);
  static const Color redLight = Color(0xFFFFECEE);
  static const Color ratingGreen = Color(0xFF24963F);
  static const Color ratingGreenLight = Color(0xFFE8F7EC);
  static const Color vegGreen = Color(0xFF2E7D32);
  static const Color nonVegRed = Color(0xFFC62828);
  static const Color goldYellow = Color(0xFFFFB300);

  // Neutrals
  static const Color scaffoldBg = Color(0xFFF8F8F8);
  static const Color cardBg = Colors.white;
  static const Color textDark = Color(0xFF1C1C1C);
  static const Color textMuted = Color(0xFF686B78);
  static const Color textSubtle = Color(0xFF93959F);
  static const Color dividerColor = Color(0xFFEEEEEE);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryRed,
        primary: primaryRed,
        surface: scaffoldBg,
      ),
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: textDark,
        elevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardTheme(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: dividerColor),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }
}
