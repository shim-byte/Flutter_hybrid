import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF3B82F6), // Accent color from RN
    scaffoldBackgroundColor: const Color(0xFF000000),
    cardColor: const Color(0xFF0A0A0A),
    dividerColor: const Color(0xFF27272A),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFFFFFFFF)),
      bodyMedium: TextStyle(color: Color(0xFFA1A1AA)), // For placeholder/details text
      titleLarge: TextStyle(color: Color(0xFFFFFFFF), fontWeight: FontWeight.bold),
      titleMedium: TextStyle(color: Color(0xFFFFFFFF), fontWeight: FontWeight.w600),
      labelLarge: TextStyle(color: Color(0xFFFFFFFF), fontWeight: FontWeight.w600), // For button text
    ),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF3B82F6), // RN accent
      onPrimary: Color(0xFFFFFFFF), // Text on primary buttons
      secondary: Color(0xFFFFFFFF), // Can be RN primary
      onSecondary: Color(0xFF000000), // Text on secondary buttons
      error: Color(0xFFEF4444),
      onError: Color(0xFFFFFFFF),
      surface: Color(0xFF0A0A0A), // Card, TextField background
      onSurface: Color(0xFFFFFFFF), // Text on surface
      surfaceContainerHighest: Color(0xFF18181B), // For nested card-like elements
      onSurfaceVariant: Color(0xFFA1A1AA),
      outline: Color(0xFF27272A), // Text on background
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF0A0A0A),
      hintStyle: const TextStyle(color: Color(0xFF71717A)),
      labelStyle: const TextStyle(color: Color(0xFF71717A)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: Color(0xFF27272A)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: Color(0xFF27272A)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: Color(0xFF3B82F6)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        side: const BorderSide(color: Color(0xFFEF4444)),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
    ),
    cardTheme: CardTheme(
      color: const Color(0xFF0A0A0A),
      elevation: 0, // RN uses shadow, Flutter elevation can be 0 if using borders
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        // side: BorderSide(color: Color(0xFF27272A), width: 1), // Optional: if elevation 0
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF000000),
      foregroundColor: Color(0xFFFFFFFF),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: const Color(0xFF0A0A0A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: const BorderSide(color: Color(0xFF27272A)),
      ),
      titleTextStyle: const TextStyle(
        color: Color(0xFFFFFFFF),
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: const TextStyle(
        color: Color(0xFFA1A1AA),
        fontSize: 16,
      ),
    ),
  );
}