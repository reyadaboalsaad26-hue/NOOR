import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Sajdah';
  static const String appVersion = '1.0.0';

  // Hive Box Names
  static const String boxPrayerSettings = 'prayer_settings';
  static const String boxQuranPages = 'quran_pages';
  static const String boxBookmarks = 'bookmarks';
  static const String boxAthkar = 'athkar';
  static const String boxUserPreferences = 'user_preferences';

  // Location defaults (Makka)
  static const double defaultLatitude = 21.4225;
  static const double defaultLongitude = 39.8262;

  // Silent mode
  static const int silentModeDurationMinutes = 20;
  static const double mosqueProximityKm = 0.3;

  // Notification channel IDs
  static const String notificationChannelPrayer = 'prayer_times';
  static const String notificationChannelSilentMode = 'silent_mode';

  // Prayer calculation method IDs
  static const Map<String, int> calcMethods = {
    'Muslim World League': 3,
    'Egyptian General Authority': 5,
    'Umm Al-Qura (Makka)': 4,
    'University of Islamic Sciences, Karachi': 1,
    'Islamic Society of North America': 2,
    'Gulf Region': 9,
    'Dubai': 10,
  };

  // App theme colors
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color deepOliveGreen = Color(0xFF1E352F); // User-specified primary
  static const Color midnightBlue = Color(0xFF0D1B2A);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color deepOlive = Color(0xFF2E4A2E);
  static const Color creamLight = Color(0xFFF5F0E8);
  static const Color darkBackground = Color(0xFF0A0E17);
  static const Color darkSurface = Color(0xFF141B2D);
  static const Color darkCard = Color(0xFF1A2332);
  static const Color ivoryWhite = Color(0xFFF8F6F0);

  // Prayer name mappings
  static const Map<String, String> prayerArabic = {
    'Fajr': 'الفجر',
    'Sunrise': 'الشروق',
    'Dhuhr': 'الظهر',
    'Asr': 'العصر',
    'Maghrib': 'المغرب',
    'Isha': 'العشاء',
  };

  static const Map<String, IconData> prayerIcons = {
    'Fajr': Icons.nightlight_round,
    'Sunrise': Icons.wb_sunny_outlined,
    'Dhuhr': Icons.sunny,
    'Asr': Icons.light_mode,
    'Maghrib': Icons.wb_sunny,
    'Isha': Icons.nights_stay,
  };
}
