import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Variables for Dynamic Theme Switching ───────────────────
  static Color primary      = const Color(0xFF1E88E5); // Vivid Blue
  static Color primaryDark  = const Color(0xFF1565C0); // Deep Blue
  static Color primaryLight = const Color(0xFF90CAF9); // Light Blue
  static Color accent       = const Color(0xFF29B6F6); // Sky Blue
  static Color success      = const Color(0xFF26A69A); // Teal
  static Color warning      = const Color(0xFFFFA726); // Orange
  static Color danger       = const Color(0xFFEF5350); // Red
  static Color bgDark       = const Color(0xFFF0F7FF); // Very light blue background
  static Color bgCard       = const Color(0xFFFFFFFF); // White card
  static Color bgCard2      = const Color(0xFFE3F2FD); // Light blue card
  static Color textPrimary  = const Color(0xFF1A237E); // Dark Navy text
  static Color textSecondary= const Color(0xFF5C7FA3); // Medium blue-grey text
  static Color divider      = const Color(0xFFBBDEFB); // Light blue divider

  static void setLightMode() {
    primary      = const Color(0xFF1E88E5);
    primaryDark  = const Color(0xFF1565C0);
    primaryLight = const Color(0xFF90CAF9);
    accent       = const Color(0xFF29B6F6);
    success      = const Color(0xFF26A69A);
    warning      = const Color(0xFFFFA726);
    danger       = const Color(0xFFEF5350);
    bgDark       = const Color(0xFFF0F7FF);
    bgCard       = const Color(0xFFFFFFFF);
    bgCard2      = const Color(0xFFE3F2FD);
    textPrimary  = const Color(0xFF1A237E);
    textSecondary= const Color(0xFF5C7FA3);
    divider      = const Color(0xFFBBDEFB);
  }

  static void setDarkMode() {
    primary      = const Color(0xFF64B5F6); // Lighter blue for dark mode
    primaryDark  = const Color(0xFF1976D2);
    primaryLight = const Color(0xFFBBDEFB);
    accent       = const Color(0xFF4FC3F7);
    success      = const Color(0xFF4DB6AC);
    warning      = const Color(0xFFFFB74D);
    danger       = const Color(0xFFE57373);
    bgDark       = const Color(0xFF121212); // Deep dark background
    bgCard       = const Color(0xFF1E1E1E); // Dark surface
    bgCard2      = const Color(0xFF2C2C2C); // Slightly lighter surface
    textPrimary  = const Color(0xFFE3F2FD); // Light blue text
    textSecondary= const Color(0xFF90CAF9); // Medium light blue text
    divider      = const Color(0xFF333333); // Dark divider
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: bgDark,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: accent,
        surface: bgCard,
        error: danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.light().textTheme,
      ).apply(bodyColor: textPrimary, displayColor: textPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 2,
        shadowColor: Color(0x1A1E88E5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: divider, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgCard2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        labelStyle: TextStyle(color: textSecondary),
        hintStyle: TextStyle(color: textSecondary),
      ),
      dividerTheme: DividerThemeData(color: divider),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bgCard,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bgCard2,
        selectedColor: Color(0xFF90CAF9),
        labelStyle: GoogleFonts.poppins(fontSize: 12, color: textPrimary),
        side: BorderSide(color: divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(bgCard),
        ),
      ),
    );
  }
}
