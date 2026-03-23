import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MYKYWA Brand Colors
class MykywaColors {
  static const Color primaryYellow = Color(0xFFF5C51B);
  static const Color lightYellow = Color(0xFFFFF8E1);
  static const Color accentYellow = Color(0xFFFFD700);
  static const Color accentGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color darkText = Color(0xFF333333);
  static const Color greyText = Color(0xFF888888);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color white = Colors.white;

  /// Gradient used on cards, overlays, and heroes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryYellow, Color(0xFFFFD54F)],
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [accentGreen, Color(0xFF66BB6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// MYKYWA Theme
ThemeData mykywaTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: MykywaColors.primaryYellow,
      primary: MykywaColors.primaryYellow,
      secondary: MykywaColors.accentYellow,
      tertiary: MykywaColors.accentGreen,
      surface: MykywaColors.white,
    ),
    scaffoldBackgroundColor: MykywaColors.white,

    // Page transitions – smooth slide + fade
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),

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
        elevation: 2,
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
    cardTheme: CardThemeData(
      color: MykywaColors.white,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    // Navigation Bar Theme
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: MykywaColors.white,
      indicatorColor: MykywaColors.lightYellow,
      elevation: 3,
      shadowColor: Colors.black26,
      labelTextStyle: WidgetStateProperty.all(
        GoogleFonts.inter(fontSize: 10),
      ),
    ),

    // FAB Theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: MykywaColors.primaryYellow,
      foregroundColor: MykywaColors.white,
      elevation: 4,
      shape: CircleBorder(),
    ),

    // Bottom Sheet Theme
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}
