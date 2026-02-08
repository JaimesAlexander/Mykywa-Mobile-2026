import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MYKYWA Brand Colors
class MykywaColors {
  static const Color primaryYellow = Color(0xFFF5C51B);
  static const Color lightYellow = Color(0xFFFFF8E1);
  static const Color accentYellow = Color(0xFFFFD700);
  static const Color darkText = Color(0xFF333333);
  static const Color greyText = Color(0xFF888888);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color white = Colors.white;
}

/// MYKYWA Theme
ThemeData mykywaTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: MykywaColors.primaryYellow,
      primary: MykywaColors.primaryYellow,
      secondary: MykywaColors.accentYellow,
      surface: MykywaColors.white,
      background: MykywaColors.white,
    ),
    scaffoldBackgroundColor: MykywaColors.white,
    
    // AppBar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: MykywaColors.primaryYellow,
      foregroundColor: MykywaColors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: MykywaColors.white,
      ),
      iconTheme: const IconThemeData(color: MykywaColors.white),
    ),
    
    // Text Theme
    textTheme: TextTheme(
      headlineLarge: GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: MykywaColors.darkText,
      ),
      headlineMedium: GoogleFonts.poppins(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: MykywaColors.darkText,
      ),
      titleLarge: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: MykywaColors.darkText,
      ),
      titleMedium: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: MykywaColors.darkText,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        color: MykywaColors.darkText,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        color: MykywaColors.darkText,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        color: MykywaColors.greyText,
      ),
    ),
    
    // Elevated Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: MykywaColors.primaryYellow,
        foregroundColor: MykywaColors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
      ),
    ),
    
    // Chip Theme
    chipTheme: ChipThemeData(
      backgroundColor: MykywaColors.primaryYellow,
      labelStyle: GoogleFonts.inter(color: MykywaColors.white, fontWeight: FontWeight.w500),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    
    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      border: const UnderlineInputBorder(),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: MykywaColors.primaryYellow, width: 2),
      ),
      labelStyle: GoogleFonts.inter(color: MykywaColors.greyText),
      prefixIconColor: MykywaColors.greyText,
    ),
    
    // Card Theme
    cardTheme: CardTheme(
      color: MykywaColors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    
    // Navigation Bar Theme
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: MykywaColors.white,
      indicatorColor: MykywaColors.lightYellow,
      labelTextStyle: MaterialStateProperty.all(
        GoogleFonts.inter(fontSize: 10),
      ),
    ),
  );
}
