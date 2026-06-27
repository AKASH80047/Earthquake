import 'package:flutter/material.dart';

class AppTheme {
  // Brand colors
  static const Color primaryColor = Color(0xFFFF5722); // Deep Orange for alerts
  static const Color secondaryColor = Color(0xFF1E88E5); // Blue for secondary actions
  static const Color accentColor = Color(0xFFFFB300); // Amber for warnings
  static const Color darkBg = Color(0xFF0F1216); // Very dark slate for Premium Dark Mode
  static const Color lightBg = Color(0xFFF5F7FA); // Soft grayish blue for Light Mode
  
  // Magnitude Colors
  static Color getMagnitudeColor(double magnitude) {
    if (magnitude < 3.0) return Colors.green;
    if (magnitude < 4.5) return Colors.amber;
    if (magnitude < 6.0) return Colors.orange;
    if (magnitude < 7.0) return Colors.red;
    return const Color(0xFFB71C1C); // Dark Red for extreme earthquakes
  }

  // Get Risk Level Label
  static String getRiskLevel(double magnitude) {
    if (magnitude < 3.0) return 'Minor';
    if (magnitude < 4.5) return 'Light';
    if (magnitude < 6.0) return 'Moderate';
    if (magnitude < 7.0) return 'Strong';
    return 'Extreme';
  }

  // Premium Dark Theme Config
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        error: Colors.redAccent,
        surface: Color(0xFF1A1F26),
        background: darkBg,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1E252D),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.white70),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.white60),
      ),
    );
  }

  // Premium Light Theme Config
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        error: Colors.red,
        surface: Colors.white,
        background: lightBg,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black87),
        titleTextStyle: TextStyle(
          color: Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.black87),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.black54),
      ),
    );
  }
}
