import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class AppTheme {
  AppTheme._();

  // --- Light Theme ---
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppConstants.primaryGreen,
      secondary: AppConstants.goldAccent,
      surface: Colors.white,
      error: Color(0xFFBA1A1A),
      onPrimary: Colors.white,
      onSecondary: Colors.black,
      onSurface: Color(0xFF1C1B1F),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppConstants.creamLight,
      fontFamily: 'Tajawal',
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppConstants.midnightBlue,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: Colors.white,
        indicatorColor: AppConstants.primaryGreen.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppConstants.primaryGreen,
            );
          }
          return const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 12,
            color: Color(0xFF666666),
          );
        }),
        iconTheme: NavigationBarIconThemeData(
          color: const Color(0xFF666666),
          size: 24,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'ScheherazadeNew',
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: AppConstants.midnightBlue,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'ScheherazadeNew',
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppConstants.midnightBlue,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppConstants.midnightBlue,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppConstants.midnightBlue,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 16,
          color: AppConstants.midnightBlue,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          color: Color(0xFF4A4A4A),
        ),
        labelLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppConstants.primaryGreen,
        ),
      ),
    );
  }

  // --- Dark Theme ---
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: Color(0xFF81C784),
      secondary: AppConstants.goldAccent,
      surface: AppConstants.darkSurface,
      error: Color(0xFFEF9A9A),
      onPrimary: Color(0xFF003300),
      onSecondary: Color(0xFF1A1200),
      onSurface: Color(0xFFE6E1E5),
      onError: Color(0xFF601410),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppConstants.darkBackground,
      fontFamily: 'Tajawal',
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFFE6E1E5),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: AppConstants.darkCard,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: AppConstants.darkSurface,
        indicatorColor: const Color(0xFF81C784).withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF81C784),
            );
          }
          return const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 12,
            color: Color(0xFF999999),
          );
        }),
        iconTheme: NavigationBarIconThemeData(
          color: const Color(0xFF999999),
          selectedColor: const Color(0xFF81C784),
          size: 24,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF81C784),
          foregroundColor: const Color(0xFF003300),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'ScheherazadeNew',
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE6E1E5),
        ),
        headlineLarge: TextStyle(
          fontFamily: 'ScheherazadeNew',
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE6E1E5),
        ),
        headlineMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Color(0xFFE6E1E5),
        ),
        titleLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFFE6E1E5),
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 16,
          color: Color(0xFFE6E1E5),
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          color: Color(0xFFC0C0C0),
        ),
        labelLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF81C784),
        ),
      ),
    );
  }
}
