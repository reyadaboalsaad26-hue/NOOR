import 'dart:math';
import 'package:flutter/foundation.dart';

/// Provides deterministic mock data for web preview.
/// When running natively, real device APIs take over.
class WebData {
  WebData._();

  static bool get useMock => kIsWeb;

  /// Prayer times for Makka on any given day (approximate).
  static Map<String, DateTime> prayerTimesForDate(DateTime date) {
    final base = DateTime(date.year, date.month, date.day);
    return {
      'Fajr': base.add(const Duration(hours: 4, minutes: 30)),
      'Sunrise': base.add(const Duration(hours: 5, minutes: 45)),
      'Dhuhr': base.add(const Duration(hours: 12, minutes: 15)),
      'Asr': base.add(const Duration(hours: 15, minutes: 30)),
      'Maghrib': base.add(const Duration(hours: 18, minutes: 20)),
      'Isha': base.add(const Duration(hours: 19, minutes: 45)),
    };
  }

  static String nextPrayerName(Map<String, DateTime> times) {
    final now = DateTime.now();
    final prayerOrder = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    for (final name in prayerOrder) {
      if (times[name]!.isAfter(now)) return name;
    }
    return 'Fajr';
  }

  static Duration timeUntilNext(Map<String, DateTime> times) {
    final now = DateTime.now();
    final prayerOrder = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
    for (final name in prayerOrder) {
      if (times[name]!.isAfter(now)) return times[name]!.difference(now);
    }
    final tomorrow = times['Fajr']!.add(const Duration(days: 1));
    return tomorrow.difference(now);
  }

  /// Qibla direction from Makka: 0° (North) — self-referential on web.
  static double get qiblaDirection => 0.0;

  /// User location defaults to Makka on web.
  static ({double lat, double lng}) get location =>
      (lat: 21.4225, lng: 39.8262);

  /// Athkar mock data.
  static List<Map<String, dynamic>> get athkarCategories => [
        {
          'name': 'أذكار الصباح',
          'icon': 0xe189,
          'items': [
            {'text': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ', 'count': 1},
            {'text': 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا', 'count': 1},
            {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'count': 3},
            {'text': 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ', 'count': 10},
          ],
        },
        {
          'name': 'أذكار المساء',
          'icon': 0xe1a4,
          'items': [
            {'text': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ', 'count': 1},
            {'text': 'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ نَحْيَا', 'count': 1},
            {'text': 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'count': 3},
            {'text': 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', 'count': 3},
          ],
        },
        {
          'name': 'أذكار بعد الصلاة',
          'icon': 0xe2bd,
          'items': [
            {'text': 'أَسْتَغْفِرُ اللَّهَ (ثَلاثاً)', 'count': 3},
            {'text': 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ', 'count': 1},
            {'text': 'سُبْحَانَ اللَّهِ', 'count': 33},
            {'text': 'الْحَمْدُ لِلَّهِ', 'count': 33},
            {'text': 'اللَّهُ أَكْبَرُ', 'count': 33},
            {'text': 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', 'count': 1},
          ],
        },
        {
          'name': 'أذكار النوم',
          'icon': 0xe202,
          'items': [
            {'text': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 'count': 1},
            {'text': 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ', 'count': 1},
            {'text': 'سُبْحَانَ اللَّهِ (ثَلاثاً وَثَلاثِينَ)', 'count': 33},
            {'text': 'الْحَمْدُ لِلَّهِ (ثَلاثاً وَثَلاثِينَ)', 'count': 33},
            {'text': 'اللَّهُ أَكْبَرُ (أَرْبَعاً وَثَلاثِينَ)', 'count': 34},
          ],
        },
      ];

  /// Quran surah list (114 names).
  static List<Map<String, dynamic>> get surahList =>
      List.generate(114, (i) {
        const names = [
          'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة',
          'الأنعام', 'الأعراف', 'الأنفال', 'التوبة', 'يونس',
          'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر',
          'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه',
          'الأنبياء', 'الحج', 'المؤمنون', 'النور', 'الفرقان',
          'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
          'لقمان', 'السجدة', 'الأحزاب', 'سبإ', 'فاطر',
          'يس', 'الصافات', 'ص', 'الزمر', 'غافر',
          'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية',
          'الأحقاف', 'محمد', 'الفتح', 'الحجرات', 'ق',
          'الذاريات', 'الطور', 'النجم', 'القمر', 'الرحمن',
          'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة',
          'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق',
          'التحريم', 'الملك', 'القلم', 'الحاقة', 'المعارج',
          'نوح', 'الجن', 'المزمل', 'المدثر', 'القيامة',
          'الإنسان', 'المرسلات', 'النبإ', 'النازعات', 'عبس',
          'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج',
          'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد',
          'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين',
          'العلق', 'القدر', 'البينة', 'الزلزلة', 'العاديات',
          'القارعة', 'التكاثر', 'العصر', 'الهمزة', 'الفيل',
          'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر',
          'المسد', 'الإخلاص', 'الفلق', 'الناس',
        ];
        final ayahCount = [7, 286, 200, 176, 120, 165, 206, 75, 129, 109,
          123, 111, 43, 52, 99, 128, 111, 110, 98, 135, 112, 78, 118, 64,
          77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75,
          85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78,
          96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28,
          28, 20, 56, 40, 31, 50, 40, 36, 42, 29, 19, 36, 25, 22, 17, 19,
          26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5,
          4, 7, 3, 6, 3, 5, 4, 5, 6];
        return {
          'id': i + 1,
          'name': names[i],
          'englishName': _englishNames[i],
          'ayahCount': ayahCount[i],
          'revelationType': i < 87 ? 'Meccan' : 'Medinan',
        };
      });

  static const _englishNames = [
    'Al-Fatiha', 'Al-Baqarah', 'Aal-e-Imran', 'An-Nisa', 'Al-Maidah',
    'Al-Anam', 'Al-Araf', 'Al-Anfal', 'At-Tawbah', 'Yunus',
    'Hud', 'Yusuf', 'Ar-Rad', 'Ibrahim', 'Al-Hijr',
    'An-Nahl', 'Al-Isra', 'Al-Kahf', 'Maryam', 'Ta-Ha',
    'Al-Anbiya', 'Al-Hajj', 'Al-Muminun', 'An-Nur', 'Al-Furqan',
    'Ash-Shuara', 'An-Naml', 'Al-Qasas', 'Al-Ankabut', 'Ar-Rum',
    'Luqman', 'As-Sajdah', 'Al-Ahzab', 'Saba', 'Fatir',
    'Ya-Sin', 'As-Saffat', 'Sad', 'Az-Zumar', 'Ghafir',
    'Fussilat', 'Ash-Shura', 'Az-Zukhruf', 'Ad-Dukhan', 'Al-Jathiyah',
    'Al-Ahqaf', 'Muhammad', 'Al-Fath', 'Al-Hujurat', 'Qaf',
    'Adh-Dhariyat', 'At-Tur', 'An-Najm', 'Al-Qamar', 'Ar-Rahman',
    'Al-Waqiah', 'Al-Hadid', 'Al-Mujadilah', 'Al-Hashr', 'Al-Mumtahanah',
    'As-Saff', 'Al-Jumuah', 'Al-Munafiqun', 'At-Taghabun', 'At-Talaq',
    'At-Tahrim', 'Al-Mulk', 'Al-Qalam', 'Al-Haqqah', 'Al-Maarij',
    'Nuh', 'Al-Jinn', 'Al-Muzzammil', 'Al-Muddaththir', 'Al-Qiyamah',
    'Al-Insan', 'Al-Mursalat', 'An-Naba', 'An-Naziat', 'Abasa',
    'At-Takwir', 'Al-Infitar', 'Al-Mutaffifin', 'Al-Inshiqaq', 'Al-Buruj',
    'At-Tariq', 'Al-Ala', 'Al-Ghashiyah', 'Al-Fajr', 'Al-Balad',
    'Ash-Shams', 'Al-Layl', 'Ad-Duhaa', 'Ash-Sharh', 'At-Tin',
    'Al-Alaq', 'Al-Qadr', 'Al-Bayyinah', 'Az-Zalzalah', 'Al-Adiyat',
    'Al-Qariah', 'At-Takathur', 'Al-Asr', 'Al-Humazah', 'Al-Fil',
    'Quraysh', 'Al-Maun', 'Al-Kawthar', 'Al-Kafirun', 'An-Nasr',
    'Al-Masad', 'Al-Ikhlas', 'Al-Falaq', 'An-Nas',
  ];
}
