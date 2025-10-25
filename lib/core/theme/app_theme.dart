import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// This class holds all the colors and theme data for our app.
// Using this makes it easy to change the app's look from one place.
class AppTheme {
  // --- Primary Colors ---
  static const Color primaryColor = Color(0xFF0A4D68); // Dark Blue
  static const Color secondaryColor = Color(0xFF088395); // Teal
  static const Color accentColor = Color(0xFF05BFDB); // Bright Cyan

  // --- App Background Colors ---
  static const Color backgroundColor = Color(0xFFF8F9FA); // Very light grey
  static const Color scaffoldBackgroundColor = Color(0xFFFFFFFF); // White

  // --- Semantic Colors ---
  static const Color importColor = Color(0xFF28a745); // Green
  static const Color exportColor = Color(0xFFdc3545); // Red
  static const Color alertColor = Color(0xFFffc107); // Yellow/Orange

  // --- Text Colors ---
  static const Color textDark = Color(0xFF212529);
  static const Color textLight = Color(0xFF6C757D);

  // --- Main App Theme ---
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      fontFamily: GoogleFonts.poppins().fontFamily,

      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
      ),

      // Theme for floating action buttons
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),

      // Theme for elevated buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),

      // Theme for text fields
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCED4DA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFCED4DA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryColor, width: 2.0),
        ),
        labelStyle: GoogleFonts.poppins(color: textLight),
      ),

      // Theme for cards
      cardTheme: CardTheme(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        color: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
