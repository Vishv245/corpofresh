import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand Colors (Coffee Palette)
  static const Color primary = Color(0xFF5D4037); // Rich Brown
  static const Color primaryDark = Color(0xFF3E2723);
  static const Color primaryLight = Color(0xFFD7CCC8);
  static const Color accent = Color(0xFFD18742); // Warm Orange
  
  // Neutral Colors
  static const Color background = Color(0xFFF5EFE6); // Soft Beige
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE9ECEF);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF5D4037);
  static const Color textSecondary = Color(0xFF8D6E63);
  static const Color textHint = Color(0xFFA1887F);
  
  // Functional Colors
  static const Color success = Color(0xFF2DCE89);
  static const Color error = Color(0xFFF5365C);
  static const Color warning = Color(0xFFFB6340);
  static const Color info = Color(0xFF11CDEF);
  static const Color star = Color(0xFFFFD700);
}

class AppDim {
  static const double page = 20.0;
  static const double section = 32.0;
  static const double cardRadius = 20.0; // Slightly more rounded as per screenshot
  static const double buttonRadius = 15.0;
  static const double inputRadius = 15.0;
}

class AppText {
  static TextStyle get displayLarge => GoogleFonts.inter(
    fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textPrimary, letterSpacing: -1.0);
  
  static TextStyle get headlineMedium => GoogleFonts.inter(
    fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  
  static TextStyle get titleLarge => GoogleFonts.inter(
    fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary);
  
  static TextStyle get titleMedium => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.normal, color: AppColors.textPrimary);
  
  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textSecondary);
  
  static TextStyle get labelLarge => GoogleFonts.inter(
    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  
  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary);

  static TextStyle get price => GoogleFonts.inter(
    fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent);
    
  static TextStyle get priceLarge => GoogleFonts.inter(
    fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.accent);
}

final List<BoxShadow> appCardShadow = [
  BoxShadow(
    color: Colors.black.withOpacity(0.03), // Subtle shadow as per screenshot
    blurRadius: 10,
    offset: const Offset(0, 4),
  ),
];

class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: false, // Left aligned titles as per screenshot
      titleTextStyle: AppText.headlineMedium,
      iconTheme: const IconThemeData(color: AppColors.primary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDim.buttonRadius)),
        elevation: 0,
        textStyle: AppText.labelLarge.copyWith(color: Colors.white),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDim.inputRadius),
        borderSide: BorderSide(color: AppColors.primary.withOpacity(0.1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDim.inputRadius),
        borderSide: BorderSide(color: AppColors.primary.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDim.inputRadius),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDim.inputRadius),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: AppText.labelSmall.copyWith(color: AppColors.textHint),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary,
      labelStyle: AppText.labelSmall,
      secondaryLabelStyle: AppText.labelSmall.copyWith(color: Colors.white),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: StadiumBorder(side: BorderSide(color: AppColors.primary.withOpacity(0.1))),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDim.cardRadius)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      extendedTextStyle: TextStyle(fontWeight: FontWeight.bold),
    ),
  );
}
