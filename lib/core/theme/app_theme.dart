import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color espresso = Color(0xFF2D1B14);
  static const Color brown = Color(0xFF432818);
  static const Color caramel = Color(0xFF99582A);
  static const Color beige = Color(0xFFBB9457);
  static const Color cream = Color(0xFFFBF8F3);
  static const Color latte = Color(0xFFE6DED1);
  static const Color foam = Color(0xFFF1EDE6);
  static const Color red = Color(0xFF9B2226);
  static const Color green = Color(0xFF1B4332);
  static const Color muted = Color(0xFF8D8D8D);
  static const Color border = Color(0xFFE5E1DA);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,
      primaryColor: AppColors.espresso,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.caramel,
        primary: AppColors.espresso,
        secondary: AppColors.caramel,
        surface: Colors.white,
        background: AppColors.cream,
      ),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.espresso,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.espresso,
        ),
        titleLarge: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.espresso,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: AppColors.espresso,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.muted,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.espresso,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          elevation: 4,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.caramel, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.muted),
      ),
    );
  }
}
