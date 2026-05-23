import 'package:flutter/material.dart';

class AppTheme {
  // Brand colors
  static const Color darkBgColor = Color(0xff090d16);
  static const Color darkSurfaceColor = Color(0xff121826);
  static const Color darkCardColor = Color(0xff1b2336);
  static const Color lightBgColor = Color(0xfff8fafc);
  static const Color lightSurfaceColor = Color(0xffffffff);
  static const Color lightCardColor = Color(0xfff1f5f9);

  // Accent primary colors
  static const Color primaryBlue = Color(0xff0ea5e9);   // Sky Blue
  static const Color primaryPurple = Color(0xffa855f7); // Neon Purple
  static const Color primaryGreen = Color(0xff10b981);  // Emerald Green
  static const Color primaryOrange = Color(0xfff97316); // Safety Orange
  static const Color textMutedDark = Color(0xff94a3b8); // Slate 400
  static const Color textMutedLight = Color(0xff64748b); // Slate 500

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: lightBgColor,
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: primaryPurple,
        tertiary: primaryGreen,
        surface: lightSurfaceColor,
        error: Colors.redAccent,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xff0f172a),
      ),
      cardTheme: CardThemeData(
        color: lightSurfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xffe2e8f0), width: 1),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontFamily: 'Outfit', fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xff0f172a)),
        headlineMedium: TextStyle(fontFamily: 'Outfit', fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xff0f172a)),
        titleLarge: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xff0f172a)),
        titleMedium: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xff0f172a)),
        bodyLarge: TextStyle(fontSize: 15, color: Color(0xff334155)),
        bodyMedium: TextStyle(fontSize: 13, color: Color(0xff475569)),
        labelSmall: TextStyle(fontSize: 11, color: textMutedLight, letterSpacing: 0.5),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xff0f172a)),
        titleTextStyle: TextStyle(fontFamily: 'Outfit', fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xff0f172a)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfff1f5f9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xffe2e8f0), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        labelStyle: const TextStyle(fontSize: 14, color: textMutedLight),
        hintStyle: const TextStyle(fontSize: 14, color: textMutedLight),
      ),
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: darkBgColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryBlue,
        secondary: primaryPurple,
        tertiary: primaryGreen,
        surface: darkSurfaceColor,
        error: Colors.redAccent,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xfff1f5f9),
      ),
      cardTheme: CardThemeData(
        color: darkCardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xff222e47), width: 1),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontFamily: 'Outfit', fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xfff1f5f9)),
        headlineMedium: TextStyle(fontFamily: 'Outfit', fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xfff1f5f9)),
        titleLarge: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xfff1f5f9)),
        titleMedium: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xffe2e8f0)),
        bodyLarge: TextStyle(fontSize: 15, color: Color(0xffcbd5e1)),
        bodyMedium: TextStyle(fontSize: 13, color: Color(0xff94a3b8)),
        labelSmall: TextStyle(fontSize: 11, color: textMutedDark, letterSpacing: 0.5),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBgColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xfff1f5f9)),
        titleTextStyle: TextStyle(fontFamily: 'Outfit', fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xfff1f5f9)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xff121826),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xff222e47), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        labelStyle: const TextStyle(fontSize: 14, color: textMutedDark),
        hintStyle: const TextStyle(fontSize: 14, color: textMutedDark),
      ),
    );
  }
}
