import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Traditional Bahi-Khata Colors
  static const Color primaryColor = Color(0xFF5D4037); // Brown Leather/Copy Cover
  static const Color accentColor = Color(0xFFD4AF37); // Metallic Gold/Yellow (Binding/Thread)
  static const Color backgroundColor = Color(0xFFFDF6E3); // Old Paper Sepia
  static const Color cardColor = Color(0xFFFFFBF0); // Slightly lighter paper for cards
  static const Color textDark = Color(0xFF3E2723); // Deep Brown Ink
  static const Color textLight = Color(0xFF795548); // Faded Brown Ink
  static const Color errorColor = Color(0xFFD32F2F); // Red
  static const Color successColor = Color(0xFF2E7D32); // Green

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: accentColor,
        error: errorColor,
        surface: cardColor,
      ),
      textTheme: GoogleFonts.loraTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: textDark, fontWeight: FontWeight.w700),
          titleLarge: TextStyle(color: textDark, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: textDark, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: textDark, fontSize: 16),
          bodyMedium: TextStyle(color: textDark, fontSize: 14),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: backgroundColor,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.5),
        centerTitle: true,
        titleTextStyle: GoogleFonts.lora(
          color: backgroundColor,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        iconTheme: const IconThemeData(color: backgroundColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: backgroundColor,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.lora(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Color(0xFFEADDD0), width: 1),
        ),
        elevation: 2,
        shadowColor: Colors.brown.withValues(alpha: 0.1),
        color: cardColor,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD7CCC8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD7CCC8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        hintStyle: const TextStyle(color: textLight),
      ),
    );
  }
}
