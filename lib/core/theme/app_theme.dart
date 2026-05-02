import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF6366F1); // Modern Indigo
  static const Color secondaryColor = Color(0xFF10B981); // Emerald
  static const Color accentColor = Color(0xFFF43F5E); // Rose

  // Legacy constants for compatibility
  static const Color backgroundColor = Color(0xFF0F172A);
  static const Color surfaceColor = Color(0xFF1E293B);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData darkTheme = _buildTheme(Brightness.dark);
  static ThemeData lightTheme = _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color bg = isDark ? const Color(0xFF0F172A) : Colors.white;
    final Color surface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final Color txtPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final Color txtSecondary = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: bg,
      colorScheme: isDark 
        ? ColorScheme.dark(primary: primaryColor, secondary: secondaryColor, surface: surface, tertiary: accentColor)
        : ColorScheme.light(primary: primaryColor, secondary: secondaryColor, surface: Colors.white, tertiary: accentColor),
      textTheme: GoogleFonts.outfitTextTheme(isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme).copyWith(
        headlineLarge: GoogleFonts.outfit(fontSize: 34, fontWeight: FontWeight.w900, color: txtPrimary, letterSpacing: -1.0),
        headlineMedium: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: txtPrimary, letterSpacing: -0.8),
        bodyLarge: GoogleFonts.outfit(fontSize: 16, color: txtPrimary, fontWeight: FontWeight.w500),
        bodyMedium: GoogleFonts.outfit(fontSize: 14, color: txtSecondary, fontWeight: FontWeight.w400),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: isDark ? BorderSide.none : BorderSide(color: Colors.grey.withValues(alpha: 0.1), width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: txtPrimary, size: 22),
        titleTextStyle: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: txtPrimary, letterSpacing: -0.5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24), 
          borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.withValues(alpha: 0.1), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24), 
          borderSide: isDark ? BorderSide.none : BorderSide(color: Colors.grey.withValues(alpha: 0.1), width: 1),
        ),
        hintStyle: GoogleFonts.outfit(color: txtSecondary, fontWeight: FontWeight.w300),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: primaryColor.withValues(alpha: 0.3),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          textStyle: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
