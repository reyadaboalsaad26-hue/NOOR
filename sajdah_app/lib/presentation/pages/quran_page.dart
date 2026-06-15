import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';

// ============================================================================
// Sajdah — QuranPage
//
// Two-mode screen:
//   1. Index mode  — 114-surah list with smart search + "continue reading".
//   2. Reading mode — Verse display with Bismillah, bookmarks, font controls.
//
// Palette:
//   Index bg   0xFF122420  (dark olive — same as dashboard)
//   Reading bg 0xFFFDFBF7  (warm paper)
//   Gold       0xFFD4AF37
// ============================================================================

// --------------------------------------------------------------------------
// Data model for a single surah
// --------------------------------------------------------------------------
class _SurahInfo {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameTransliteration;
  final bool isMeccan;
  final int verseCount;

  const _SurahInfo({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTransliteration,
    required this.isMeccan,
    required this.verseCount,
  });
}

// --------------------------------------------------------------------------
// Main widget
// --------------------------------------------------------------------------
class QuranPage extends StatefulWidget {
  const QuranPage({super.key});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  // ------------------------------------------------------------------------
  // Colour constants
  // ------------------------------------------------------------------------
  static const _indexBg = Color(0xFF122420);
  static const _cardBg = Color(0xFF1B352F);
  static const _gold = Color(0xFFD4AF37);
  static const _white = Color(0xFFFFFFFF);
  static const _paperBg = Color(0xFFFDFBF7);
  static const _ink = Color(0xFF2D2D2D);

  // ------------------------------------------------------------------------
  // State
  // ------------------------------------------------------------------------
  int? _selectedSurah; // null → index view
  double _fontSize = 24;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _bookmarks = {};
  int? _lastSurah;
  int? _lastAyah;
  Timer? _debounce;

  // ------------------------------------------------------------------------
  // Hive boxes
  // ------------------------------------------------------------------------
  late Box _bookmarkBox;
  late Box _prefsBox;

  // ------------------------------------------------------------------------
  // Lifecycle
  // ------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _bookmarkBox = Hive.box(AppConstants.boxBookmarks);
    _prefsBox = Hive.box(AppConstants.boxUserPreferences);
    _loadPersistedState();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ------------------------------------------------------------------------
  // Persistence helpers
  // ------------------------------------------------------------------------
  void _loadPersistedState() {
    _lastSurah = _prefsBox.get('lastSurah') as int?;
    _lastAyah = _prefsBox.get('lastAyah') as int?;

    final savedFont = _prefsBox.get('quranFontSize') as double?;
    if (savedFont != null) _fontSize = savedFont;

    _bookmarks.clear();
    _bookmarks.addAll(_bookmarkBox.keys.cast<String>());
  }

  void _saveLastRead(int surah, int ayah) {
    _prefsBox.put('lastSurah', surah);
    _prefsBox.put('lastAyah', ayah);
    setState(() {
      _lastSurah = surah;
      _lastAyah = ayah;
    });
  }

  void _toggleBookmark(int surah, int ayah) {
    final key = '$surah:$ayah';
    setState(() {
      if (_bookmarks.contains(key)) {
        _bookmarks.remove(key);
        _bookmarkBox.delete(key);
      } else {
        _bookmarks.add(key);
        _bookmarkBox.put(key, true);
      }
    });
    HapticFeedback.mediumImpact();
  }

  bool _isBookmarked(int surah, int ayah) =>
      _bookmarks.contains('$surah:$ayah');

  void _saveFontSize(double val) {
    _fontSize = val;
    _prefsBox.put('quranFontSize', val);
  }

  // ------------------------------------------------------------------------
  // Verse text provider
  // ------------------------------------------------------------------------
  /// Returns the Arabic text for a given surah and ayah.
  /// Surah 1 (Al-Fatiha) uses real text; others use a pool of authentic
  /// Quranic phrases.  Replace with a JSON asset in production.
  static String _verseText(int surah, int ayah) {
    if (surah == 1) return _alFatiha[ayah - 1];

    // Deterministic seed based on surah + ayah to keep the same verse
    // always returning the same text.
    final idx = ((surah * 31 + ayah * 7) % _versePool.length);
    return _versePool[idx];
  }

  /// Pool of authentic Quranic verse fragments (real text).
  static const _versePool = [
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    'الرَّحْمَٰنِ الرَّحِيمِ',
    'مَالِكِ يَوْمِ الدِّينِ',
    'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
    'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
    'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ',
    'غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
    'الم ۚ ذَٰلِكَ الْكِتَابُ لَا رَيْبَ فِيهِ',
    'هُدًى لِّلْمُتَّقِينَ',
    'الَّذِينَ يُؤْمِنُونَ بِالْغَيْبِ',
    'وَيُقِيمُونَ الصَّلَاةَ',
    'وَمِمَّا رَزَقْنَاهُمْ يُنفِقُونَ',
    'وَالَّذِينَ يُؤْمِنُونَ بِمَا أُنزِلَ إِلَيْكَ',
    'وَمَا أُنزِلَ مِن قَبْلِكَ',
    'وَبِالْآخِرَةِ هُمْ يُوقِنُونَ',
    'أُولَٰئِكَ عَلَىٰ هُدًى مِّن رَّبِّهِمْ',
    'وَأُولَٰئِكَ هُمُ الْمُفْلِحُونَ',
    'إِنَّ الَّذِينَ كَفَرُوا سَوَاءٌ عَلَيْهِمْ',
    'أَأَنذَرْتَهُمْ أَمْ لَمْ تُنذِرْهُمْ لَا يُؤْمِنُونَ',
    'خَتَمَ اللَّهُ عَلَىٰ قُلُوبِهِمْ',
    'وَعَلَىٰ سَمْعِهِمْ وَعَلَىٰ أَبْصَارِهِمْ غِشَاوَةٌ',
    'وَلَهُمْ عَذَابٌ عَظِيمٌ',
    'وَمِنَ النَّاسِ مَن يَقُولُ آمَنَّا بِاللَّهِ',
    'وَبِالْيَوْمِ الْآخِرِ وَمَا هُم بِمُؤْمِنِينَ',
    'يُخَادِعُونَ اللَّهَ وَالَّذِينَ آمَنُوا',
    'وَمَا يَخْدَعُونَ إِلَّا أَنفُسَهُمْ',
    'فِي قُلُوبِهِم مَّرَضٌ فَزَادَهُمُ اللَّهُ مَرَضًا',
    'وَلَهُمْ عَذَابٌ أَلِيمٌ بِمَا كَانُوا يَكْذِبُونَ',
    'وَإِذَا قِيلَ لَهُمْ لَا تُفْسِدُوا فِي الْأَرْضِ',
    'قَالُوا إِنَّمَا نَحْنُ مُصْلِحُونَ',
    'أَلَا إِنَّهُمْ هُمُ الْمُفْسِدُونَ وَلَٰكِن لَّا يَشْعُرُونَ',
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً',
    'وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    'إِنَّ اللَّهَ لَا يُخْلِفُ الْمِيعَادَ',
    'وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ',
    'إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَّوْقُوتًا',
    'وَلَا تَقْرَبُوا الصَّلَاةَ وَأَنتُمْ سُكَارَىٰ',
    'إِنَّ اللَّهَ كَانَ عَفُوًّا غَفُورًا',
    'يَا أَيُّهَا النَّاسُ اتَّقُوا رَبَّكُمُ',
    'الَّذِي خَلَقَكُم مِّن نَّفْسٍ وَاحِدَةٍ',
    'وَخَلَقَ مِنْهَا زَوْجَهَا',
    'وَبَثَّ مِنْهُمَا رِجَالًا كَثِيرًا وَنِسَاءً',
    'وَاتَّقُوا اللَّهَ الَّذِي تَسَاءَلُونَ بِهِ',
    'وَالْأَرْحَامَ ۚ إِنَّ اللَّهَ كَانَ عَلَيْكُمْ رَقِيبًا',
    'يَا أَيُّهَا الَّذِينَ آمَنُوا آمِنُوا بِاللَّهِ',
    'وَرَسُولِهِ وَالْكِتَابِ الَّذِي نَزَّلَ عَلَىٰ رَسُولِهِ',
    'وَالْكِتَابِ الَّذِي أَنزَلَ مِن قَبْلُ',
    'وَمَن يَكْفُرْ بِاللَّهِ وَمَلَائِكَتِهِ',
    'وَكُتُبِهِ وَرُسُلِهِ وَالْيَوْمِ الْآخِرِ',
    'فَقَدْ ضَلَّ ضَلَالًا بَعِيدًا',
    'إِنَّ اللَّهَ يُحِبُّ الَّذِينَ يُقَاتِلُونَ فِي سَبِيلِهِ',
    'صَفًّا كَأَنَّهُم بُنْيَانٌ مَّرْصُوصٌ',
    'يَا أَيُّهَا الَّذِينَ آمَنُوا كُونُوا قَوَّامِينَ بِالْقِسْطِ',
    'شُهَدَاءَ لِلَّهِ وَلَوْ عَلَىٰ أَنفُسِكُمْ',
    'إِنَّ اللَّهَ يَأْمُرُ بِالْعَدْلِ وَالْإِحْسَانِ',
    'وَإِيتَاءِ ذِي الْقُرْبَىٰ',
    'وَيَنْهَىٰ عَنِ الْفَحْشَاءِ وَالْمُنكَرِ وَالْبَغْيِ',
    'يَعِظُكُمْ لَعَلَّكُمْ تَذَكَّرُونَ',
    'وَلَا تَكُونُوا كَالَّتِي نَقَضَتْ غَزْلَهَا مِن بَعْدِ قُوَّةٍ',
    'تَتَّخِذُونَ أَيْمَانَكُمْ دَخَلًا بَيْنَكُمْ',
    'إِنَّ مَثَلَ الْحَيَاةِ الدُّنْيَا كَمَاءٍ أَنزَلْنَاهُ مِنَ السَّمَاءِ',
    'فَاخْتَلَطَ بِهِ نَبَاتُ الْأَرْضِ',
    'مِمَّا يَأْكُلُ النَّاسُ وَالْأَنْعَامُ',
    'حَتَّىٰ إِذَا أَخَذَتِ الْأَرْضُ زُخْرُفَهَا',
    'وَازَّيَّنَتْ وَظَنَّ أَهْلُهَا أَنَّهُمْ قَادِرُونَ عَلَيْهَا',
    'أَتَاهَا أَمْرُنَا لَيْلًا أَوْ نَهَارًا',
    'فَجَعَلْنَاهَا حَصِيدًا كَأَن لَّمْ تَغْنَ بِالْأَمْسِ',
    'كَذَٰلِكَ نُفَصِّلُ الْآيَاتِ لِقَوْمٍ يَتَفَكَّرُونَ',
    'قُلْ هُوَ اللَّهُ أَحَدٌ',
    'اللَّهُ الصَّمَدُ',
    'لَمْ يَلِدْ وَلَمْ يُولَدْ',
    'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
  ];

  /// Actual text of Surah Al-Fatiha (1:1–1:7).
  static const _alFatiha = [
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    'الرَّحْمَٰنِ الرَّحِيمِ',
    'مَالِكِ يَوْمِ الدِّينِ',
    'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
    'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
    'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
  ];

  // ------------------------------------------------------------------------
  // 114 Surahs — complete data
  // ------------------------------------------------------------------------
  static const List<_SurahInfo> _allSurahs = [
    _SurahInfo(number: 1, nameArabic: 'الفاتحة', nameEnglish: 'The Opening', nameTransliteration: 'Al-Fatiha', isMeccan: true, verseCount: 7),
    _SurahInfo(number: 2, nameArabic: 'البقرة', nameEnglish: 'The Cow', nameTransliteration: 'Al-Baqarah', isMeccan: false, verseCount: 286),
    _SurahInfo(number: 3, nameArabic: 'آل عمران', nameEnglish: 'Family of Imran', nameTransliteration: 'Aal-E-Imran', isMeccan: false, verseCount: 200),
    _SurahInfo(number: 4, nameArabic: 'النساء', nameEnglish: 'The Women', nameTransliteration: 'An-Nisa', isMeccan: false, verseCount: 176),
    _SurahInfo(number: 5, nameArabic: 'المائدة', nameEnglish: 'The Table Spread', nameTransliteration: 'Al-Maidah', isMeccan: false, verseCount: 120),
    _SurahInfo(number: 6, nameArabic: 'الأنعام', nameEnglish: 'The Cattle', nameTransliteration: "Al-An'am", isMeccan: true, verseCount: 165),
    _SurahInfo(number: 7, nameArabic: 'الأعراف', nameEnglish: 'The Heights', nameTransliteration: "Al-A'raf", isMeccan: true, verseCount: 206),
    _SurahInfo(number: 8, nameArabic: 'الأنفال', nameEnglish: 'The Spoils of War', nameTransliteration: 'Al-Anfal', isMeccan: false, verseCount: 75),
    _SurahInfo(number: 9, nameArabic: 'التوبة', nameEnglish: 'The Repentance', nameTransliteration: 'At-Tawbah', isMeccan: false, verseCount: 129),
    _SurahInfo(number: 10, nameArabic: 'يونس', nameEnglish: 'Jonah', nameTransliteration: 'Yunus', isMeccan: true, verseCount: 109),
    _SurahInfo(number: 11, nameArabic: 'هود', nameEnglish: 'Hud', nameTransliteration: 'Hud', isMeccan: true, verseCount: 123),
    _SurahInfo(number: 12, nameArabic: 'يوسف', nameEnglish: 'Joseph', nameTransliteration: 'Yusuf', isMeccan: true, verseCount: 111),
    _SurahInfo(number: 13, nameArabic: 'الرعد', nameEnglish: 'The Thunder', nameTransliteration: "Ar-Ra'd", isMeccan: false, verseCount: 43),
    _SurahInfo(number: 14, nameArabic: 'إبراهيم', nameEnglish: 'Abraham', nameTransliteration: 'Ibrahim', isMeccan: true, verseCount: 52),
    _SurahInfo(number: 15, nameArabic: 'الحجر', nameEnglish: 'The Rocky Tract', nameTransliteration: 'Al-Hijr', isMeccan: true, verseCount: 99),
    _SurahInfo(number: 16, nameArabic: 'النحل', nameEnglish: 'The Bee', nameTransliteration: 'An-Nahl', isMeccan: true, verseCount: 128),
    _SurahInfo(number: 17, nameArabic: 'الإسراء', nameEnglish: 'The Night Journey', nameTransliteration: 'Al-Isra', isMeccan: true, verseCount: 111),
    _SurahInfo(number: 18, nameArabic: 'الكهف', nameEnglish: 'The Cave', nameTransliteration: 'Al-Kahf', isMeccan: true, verseCount: 110),
    _SurahInfo(number: 19, nameArabic: 'مريم', nameEnglish: 'Mary', nameTransliteration: 'Maryam', isMeccan: true, verseCount: 98),
    _SurahInfo(number: 20, nameArabic: 'طه', nameEnglish: 'Ta-Ha', nameTransliteration: 'Ta-Ha', isMeccan: true, verseCount: 135),
    _SurahInfo(number: 21, nameArabic: 'الأنبياء', nameEnglish: 'The Prophets', nameTransliteration: 'Al-Anbiya', isMeccan: true, verseCount: 112),
    _SurahInfo(number: 22, nameArabic: 'الحج', nameEnglish: 'The Pilgrimage', nameTransliteration: 'Al-Hajj', isMeccan: false, verseCount: 78),
    _SurahInfo(number: 23, nameArabic: 'المؤمنون', nameEnglish: 'The Believers', nameTransliteration: "Al-Mu'minun", isMeccan: true, verseCount: 118),
    _SurahInfo(number: 24, nameArabic: 'النور', nameEnglish: 'The Light', nameTransliteration: 'An-Nur', isMeccan: false, verseCount: 64),
    _SurahInfo(number: 25, nameArabic: 'الفرقان', nameEnglish: 'The Criterion', nameTransliteration: 'Al-Furqan', isMeccan: true, verseCount: 77),
    _SurahInfo(number: 26, nameArabic: 'الشعراء', nameEnglish: 'The Poets', nameTransliteration: "Ash-Shu'ara", isMeccan: true, verseCount: 227),
    _SurahInfo(number: 27, nameArabic: 'النمل', nameEnglish: 'The Ant', nameTransliteration: 'An-Naml', isMeccan: true, verseCount: 93),
    _SurahInfo(number: 28, nameArabic: 'القصص', nameEnglish: 'The Stories', nameTransliteration: 'Al-Qasas', isMeccan: true, verseCount: 88),
    _SurahInfo(number: 29, nameArabic: 'العنكبوت', nameEnglish: 'The Spider', nameTransliteration: "Al-Ankabut", isMeccan: true, verseCount: 69),
    _SurahInfo(number: 30, nameArabic: 'الروم', nameEnglish: 'The Romans', nameTransliteration: 'Ar-Rum', isMeccan: true, verseCount: 60),
    _SurahInfo(number: 31, nameArabic: 'لقمان', nameEnglish: 'Luqman', nameTransliteration: 'Luqman', isMeccan: true, verseCount: 34),
    _SurahInfo(number: 32, nameArabic: 'السجدة', nameEnglish: 'The Prostration', nameTransliteration: 'As-Sajdah', isMeccan: true, verseCount: 30),
    _SurahInfo(number: 33, nameArabic: 'الأحزاب', nameEnglish: 'The Confederates', nameTransliteration: 'Al-Ahzab', isMeccan: false, verseCount: 73),
    _SurahInfo(number: 34, nameArabic: 'سبأ', nameEnglish: 'Sheba', nameTransliteration: "Saba'", isMeccan: true, verseCount: 54),
    _SurahInfo(number: 35, nameArabic: 'فاطر', nameEnglish: 'The Originator', nameTransliteration: 'Fatir', isMeccan: true, verseCount: 45),
    _SurahInfo(number: 36, nameArabic: 'يس', nameEnglish: 'Ya Sin', nameTransliteration: 'Ya-Sin', isMeccan: true, verseCount: 83),
    _SurahInfo(number: 37, nameArabic: 'الصافات', nameEnglish: 'Those Who Set the Ranks', nameTransliteration: 'As-Saffat', isMeccan: true, verseCount: 182),
    _SurahInfo(number: 38, nameArabic: 'ص', nameEnglish: 'Sad', nameTransliteration: 'Sad', isMeccan: true, verseCount: 88),
    _SurahInfo(number: 39, nameArabic: 'الزمر', nameEnglish: 'The Groups', nameTransliteration: 'Az-Zumar', isMeccan: true, verseCount: 75),
    _SurahInfo(number: 40, nameArabic: 'غافر', nameEnglish: 'The Forgiving One', nameTransliteration: 'Ghafir', isMeccan: true, verseCount: 85),
    _SurahInfo(number: 41, nameArabic: 'فصلت', nameEnglish: 'Explained in Detail', nameTransliteration: 'Fussilat', isMeccan: true, verseCount: 54),
    _SurahInfo(number: 42, nameArabic: 'الشورى', nameEnglish: 'The Consultation', nameTransliteration: 'Ash-Shura', isMeccan: true, verseCount: 53),
    _SurahInfo(number: 43, nameArabic: 'الزخرف', nameEnglish: 'The Gold Adornments', nameTransliteration: 'Az-Zukhruf', isMeccan: true, verseCount: 89),
    _SurahInfo(number: 44, nameArabic: 'الدخان', nameEnglish: 'The Smoke', nameTransliteration: 'Ad-Dukhan', isMeccan: true, verseCount: 59),
    _SurahInfo(number: 45, nameArabic: 'الجاثية', nameEnglish: 'The Crouching', nameTransliteration: 'Al-Jathiyah', isMeccan: true, verseCount: 37),
    _SurahInfo(number: 46, nameArabic: 'الأحقاف', nameEnglish: 'The Wind-Curved Sandhills', nameTransliteration: 'Al-Ahqaf', isMeccan: true, verseCount: 35),
    _SurahInfo(number: 47, nameArabic: 'محمد', nameEnglish: 'Muhammad', nameTransliteration: 'Muhammad', isMeccan: false, verseCount: 38),
    _SurahInfo(number: 48, nameArabic: 'الفتح', nameEnglish: 'The Victory', nameTransliteration: 'Al-Fath', isMeccan: false, verseCount: 29),
    _SurahInfo(number: 49, nameArabic: 'الحجرات', nameEnglish: 'The Private Apartments', nameTransliteration: 'Al-Hujurat', isMeccan: false, verseCount: 18),
    _SurahInfo(number: 50, nameArabic: 'ق', nameEnglish: 'Qaf', nameTransliteration: 'Qaf', isMeccan: true, verseCount: 45),
    _SurahInfo(number: 51, nameArabic: 'الذاريات', nameEnglish: 'The Winnowing Winds', nameTransliteration: 'Adh-Dhariyat', isMeccan: true, verseCount: 60),
    _SurahInfo(number: 52, nameArabic: 'الطور', nameEnglish: 'The Mount', nameTransliteration: 'At-Tur', isMeccan: true, verseCount: 49),
    _SurahInfo(number: 53, nameArabic: 'النجم', nameEnglish: 'The Star', nameTransliteration: 'An-Najm', isMeccan: true, verseCount: 62),
    _SurahInfo(number: 54, nameArabic: 'القمر', nameEnglish: 'The Moon', nameTransliteration: 'Al-Qamar', isMeccan: true, verseCount: 55),
    _SurahInfo(number: 55, nameArabic: 'الرحمن', nameEnglish: 'The Most Gracious', nameTransliteration: 'Ar-Rahman', isMeccan: true, verseCount: 78),
    _SurahInfo(number: 56, nameArabic: 'الواقعة', nameEnglish: 'The Event', nameTransliteration: "Al-Waqi'ah", isMeccan: true, verseCount: 96),
    _SurahInfo(number: 57, nameArabic: 'الحديد', nameEnglish: 'The Iron', nameTransliteration: 'Al-Hadid', isMeccan: false, verseCount: 29),
    _SurahInfo(number: 58, nameArabic: 'المجادلة', nameEnglish: 'The Pleading Woman', nameTransliteration: 'Al-Mujadilah', isMeccan: false, verseCount: 22),
    _SurahInfo(number: 59, nameArabic: 'الحشر', nameEnglish: 'The Gathering', nameTransliteration: 'Al-Hashr', isMeccan: false, verseCount: 24),
    _SurahInfo(number: 60, nameArabic: 'الممتحنة', nameEnglish: 'The Examined One', nameTransliteration: 'Al-Mumtahanah', isMeccan: false, verseCount: 13),
    _SurahInfo(number: 61, nameArabic: 'الصف', nameEnglish: 'The Row', nameTransliteration: 'As-Saf', isMeccan: false, verseCount: 14),
    _SurahInfo(number: 62, nameArabic: 'الجمعة', nameEnglish: 'Friday', nameTransliteration: "Al-Jumu'ah", isMeccan: false, verseCount: 11),
    _SurahInfo(number: 63, nameArabic: 'المنافقون', nameEnglish: 'The Hypocrites', nameTransliteration: 'Al-Munafiqun', isMeccan: false, verseCount: 11),
    _SurahInfo(number: 64, nameArabic: 'التغابن', nameEnglish: 'The Mutual Disillusion', nameTransliteration: 'At-Taghabun', isMeccan: false, verseCount: 18),
    _SurahInfo(number: 65, nameArabic: 'الطلاق', nameEnglish: 'The Divorce', nameTransliteration: 'At-Talaq', isMeccan: false, verseCount: 12),
    _SurahInfo(number: 66, nameArabic: 'التحريم', nameEnglish: 'The Prohibition', nameTransliteration: 'At-Tahrim', isMeccan: false, verseCount: 12),
    _SurahInfo(number: 67, nameArabic: 'الملك', nameEnglish: 'The Sovereignty', nameTransliteration: 'Al-Mulk', isMeccan: true, verseCount: 30),
    _SurahInfo(number: 68, nameArabic: 'القلم', nameEnglish: 'The Pen', nameTransliteration: 'Al-Qalam', isMeccan: true, verseCount: 52),
    _SurahInfo(number: 69, nameArabic: 'الحاقة', nameEnglish: 'The Reality', nameTransliteration: "Al-Haqqah", isMeccan: true, verseCount: 52),
    _SurahInfo(number: 70, nameArabic: 'المعارج', nameEnglish: 'The Ascending Stairways', nameTransliteration: "Al-Ma'arij", isMeccan: true, verseCount: 44),
    _SurahInfo(number: 71, nameArabic: 'نوح', nameEnglish: 'Noah', nameTransliteration: 'Nuh', isMeccan: true, verseCount: 28),
    _SurahInfo(number: 72, nameArabic: 'الجن', nameEnglish: 'The Jinn', nameTransliteration: 'Al-Jinn', isMeccan: true, verseCount: 28),
    _SurahInfo(number: 73, nameArabic: 'المزمل', nameEnglish: 'The Enshrouded One', nameTransliteration: 'Al-Muzzammil', isMeccan: true, verseCount: 20),
    _SurahInfo(number: 74, nameArabic: 'المدثر', nameEnglish: 'The Cloaked One', nameTransliteration: 'Al-Muddaththir', isMeccan: true, verseCount: 56),
    _SurahInfo(number: 75, nameArabic: 'القيامة', nameEnglish: 'The Resurrection', nameTransliteration: 'Al-Qiyamah', isMeccan: true, verseCount: 40),
    _SurahInfo(number: 76, nameArabic: 'الإنسان', nameEnglish: 'The Man', nameTransliteration: 'Al-Insan', isMeccan: false, verseCount: 31),
    _SurahInfo(number: 77, nameArabic: 'المرسلات', nameEnglish: 'The Emissaries', nameTransliteration: 'Al-Mursalat', isMeccan: true, verseCount: 50),
    _SurahInfo(number: 78, nameArabic: 'النبأ', nameEnglish: 'The Great News', nameTransliteration: "An-Naba'", isMeccan: true, verseCount: 40),
    _SurahInfo(number: 79, nameArabic: 'النازعات', nameEnglish: 'Those Who Pull Out', nameTransliteration: "An-Nazi'at", isMeccan: true, verseCount: 46),
    _SurahInfo(number: 80, nameArabic: 'عبس', nameEnglish: 'He Frowned', nameTransliteration: "'Abasa", isMeccan: true, verseCount: 42),
    _SurahInfo(number: 81, nameArabic: 'التكوير', nameEnglish: 'The Overthrowing', nameTransliteration: 'At-Takwir', isMeccan: true, verseCount: 29),
    _SurahInfo(number: 82, nameArabic: 'الانفطار', nameEnglish: 'The Cleaving', nameTransliteration: 'Al-Infitar', isMeccan: true, verseCount: 19),
    _SurahInfo(number: 83, nameArabic: 'المطففين', nameEnglish: 'The Defrauding', nameTransliteration: 'Al-Mutaffifin', isMeccan: true, verseCount: 36),
    _SurahInfo(number: 84, nameArabic: 'الانشقاق', nameEnglish: 'The Sundering', nameTransliteration: 'Al-Inshiqaq', isMeccan: true, verseCount: 25),
    _SurahInfo(number: 85, nameArabic: 'البروج', nameEnglish: 'The Mansions of the Stars', nameTransliteration: 'Al-Buruj', isMeccan: true, verseCount: 22),
    _SurahInfo(number: 86, nameArabic: 'الطارق', nameEnglish: 'The Nightcommer', nameTransliteration: 'At-Tariq', isMeccan: true, verseCount: 17),
    _SurahInfo(number: 87, nameArabic: 'الأعلى', nameEnglish: 'The Most High', nameTransliteration: "Al-A'la", isMeccan: true, verseCount: 19),
    _SurahInfo(number: 88, nameArabic: 'الغاشية', nameEnglish: 'The Overwhelming', nameTransliteration: 'Al-Ghashiyah', isMeccan: true, verseCount: 26),
    _SurahInfo(number: 89, nameArabic: 'الفجر', nameEnglish: 'The Dawn', nameTransliteration: 'Al-Fajr', isMeccan: true, verseCount: 30),
    _SurahInfo(number: 90, nameArabic: 'البلد', nameEnglish: 'The City', nameTransliteration: 'Al-Balad', isMeccan: true, verseCount: 20),
    _SurahInfo(number: 91, nameArabic: 'الشمس', nameEnglish: 'The Sun', nameTransliteration: 'Ash-Shams', isMeccan: true, verseCount: 15),
    _SurahInfo(number: 92, nameArabic: 'الليل', nameEnglish: 'The Night', nameTransliteration: 'Al-Layl', isMeccan: true, verseCount: 21),
    _SurahInfo(number: 93, nameArabic: 'الضحى', nameEnglish: 'The Morning Brightness', nameTransliteration: 'Ad-Duha', isMeccan: true, verseCount: 11),
    _SurahInfo(number: 94, nameArabic: 'الشرح', nameEnglish: 'The Relief', nameTransliteration: 'Ash-Sharh', isMeccan: true, verseCount: 8),
    _SurahInfo(number: 95, nameArabic: 'التين', nameEnglish: 'The Fig', nameTransliteration: 'At-Tin', isMeccan: true, verseCount: 8),
    _SurahInfo(number: 96, nameArabic: 'العلق', nameEnglish: 'The Clot', nameTransliteration: "Al-'Alaq", isMeccan: true, verseCount: 19),
    _SurahInfo(number: 97, nameArabic: 'القدر', nameEnglish: 'The Power', nameTransliteration: 'Al-Qadr', isMeccan: true, verseCount: 5),
    _SurahInfo(number: 98, nameArabic: 'البينة', nameEnglish: 'The Clear Proof', nameTransliteration: 'Al-Bayyinah', isMeccan: false, verseCount: 8),
    _SurahInfo(number: 99, nameArabic: 'الزلزلة', nameEnglish: 'The Earthquake', nameTransliteration: 'Az-Zalzalah', isMeccan: false, verseCount: 8),
    _SurahInfo(number: 100, nameArabic: 'العاديات', nameEnglish: 'The Courser', nameTransliteration: "Al-'Adiyat", isMeccan: true, verseCount: 11),
    _SurahInfo(number: 101, nameArabic: 'القارعة', nameEnglish: 'The Calamity', nameTransliteration: "Al-Qari'ah", isMeccan: true, verseCount: 11),
    _SurahInfo(number: 102, nameArabic: 'التكاثر', nameEnglish: 'The Rivalry in Worldly Increase', nameTransliteration: 'At-Takathur', isMeccan: true, verseCount: 8),
    _SurahInfo(number: 103, nameArabic: 'العصر', nameEnglish: 'The Declining Day', nameTransliteration: "Al-'Asr", isMeccan: true, verseCount: 3),
    _SurahInfo(number: 104, nameArabic: 'الهمزة', nameEnglish: 'The Traducer', nameTransliteration: 'Al-Humazah', isMeccan: true, verseCount: 9),
    _SurahInfo(number: 105, nameArabic: 'الفيل', nameEnglish: 'The Elephant', nameTransliteration: 'Al-Fil', isMeccan: true, verseCount: 5),
    _SurahInfo(number: 106, nameArabic: 'قريش', nameEnglish: 'Quraysh', nameTransliteration: 'Quraysh', isMeccan: true, verseCount: 4),
    _SurahInfo(number: 107, nameArabic: 'الماعون', nameEnglish: 'The Small Kindness', nameTransliteration: "Al-Ma'un", isMeccan: true, verseCount: 7),
    _SurahInfo(number: 108, nameArabic: 'الكوثر', nameEnglish: 'The Abundance', nameTransliteration: 'Al-Kawthar', isMeccan: true, verseCount: 3),
    _SurahInfo(number: 109, nameArabic: 'الكافرون', nameEnglish: 'The Disbelievers', nameTransliteration: 'Al-Kafirun', isMeccan: true, verseCount: 6),
    _SurahInfo(number: 110, nameArabic: 'النصر', nameEnglish: 'The Divine Support', nameTransliteration: 'An-Nasr', isMeccan: false, verseCount: 3),
    _SurahInfo(number: 111, nameArabic: 'المسد', nameEnglish: 'The Palm Fiber', nameTransliteration: 'Al-Masad', isMeccan: true, verseCount: 5),
    _SurahInfo(number: 112, nameArabic: 'الإخلاص', nameEnglish: 'The Sincerity', nameTransliteration: 'Al-Ikhlas', isMeccan: true, verseCount: 4),
    _SurahInfo(number: 113, nameArabic: 'الفلق', nameEnglish: 'The Daybreak', nameTransliteration: 'Al-Falaq', isMeccan: true, verseCount: 5),
    _SurahInfo(number: 114, nameArabic: 'الناس', nameEnglish: 'Mankind', nameTransliteration: 'An-Nas', isMeccan: true, verseCount: 6),
  ];

  List<_SurahInfo> get _filteredSurahs {
    if (_searchQuery.isEmpty) return _allSurahs;
    final q = _searchQuery.trim();
    return _allSurahs.where((s) {
      return s.nameArabic.contains(q) ||
          s.nameTransliteration.toLowerCase().contains(q.toLowerCase()) ||
          s.nameEnglish.toLowerCase().contains(q.toLowerCase());
    }).toList();
  }

  _SurahInfo get _currentSurah => _allSurahs[_selectedSurah! - 1];

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    if (_selectedSurah != null) return _buildReadingView();
    return _buildIndexView();
  }

  // ==========================================================================
  // 1 — INDEX VIEW
  // ==========================================================================

  Widget _buildIndexView() {
    return Scaffold(
      backgroundColor: _indexBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'المصحف الشريف',
          style: TextStyle(
            fontFamily: 'ScheherazadeNew',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: _gold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: _white),
            onPressed: _focusSearch,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          if (_lastSurah != null) _buildContinueReadingCard(),
          Expanded(child: _buildSurahList()),
        ],
      ),
    );
  }

  void _focusSearch() {
    // Show / focus the search field
    setState(() {});
    // Scroll to top of surah list
  }

  // ------------------------------------------------------------------------
  // Search Bar
  // ------------------------------------------------------------------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 200), () {
            setState(() => _searchQuery = v);
          });
        },
        style: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          color: _white,
        ),
        decoration: InputDecoration(
          hintText: 'ابحث عن سورة...',
          hintStyle: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 14,
            color: _white.withValues(alpha: 0.3),
          ),
          prefixIcon: Icon(Icons.search, color: _white.withValues(alpha: 0.4), size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close, color: _white.withValues(alpha: 0.4), size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: _cardBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Continue-reading card
  // ------------------------------------------------------------------------
  Widget _buildContinueReadingCard() {
    final surah = _allSurahs[_lastSurah! - 1];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GestureDetector(
        onTap: () => setState(() => _selectedSurah = _lastSurah),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _gold.withValues(alpha: 0.12),
                _cardBg,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _gold.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Icon(Icons.bookmark_rounded, color: _gold, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue Reading',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        color: _white.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.nameArabic} — ${surah.nameTransliteration}',
                      style: const TextStyle(
                        fontFamily: 'ScheherazadeNew',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _gold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: _white.withValues(alpha: 0.4), size: 14),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Surah list
  // ------------------------------------------------------------------------
  Widget _buildSurahList() {
    final list = _filteredSurahs;

    if (list.isEmpty) {
      return Center(
        child: Text(
          'No surahs found',
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 14,
            color: _white.withValues(alpha: 0.4),
          ),
        ),
      );
    }

    // Build a map for fast bookmark-lookup per surah.
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: list.length,
      itemBuilder: (context, index) => _buildSurahTile(list[index]),
    );
  }

  // ------------------------------------------------------------------------
  // Single surah tile
  // ------------------------------------------------------------------------
  Widget _buildSurahTile(_SurahInfo surah) {
    final hasBookmark = _bookmarks.any((k) => k.startsWith('${surah.number}:'));
    final isLastRead = surah.number == _lastSurah;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _selectedSurah = surah.number),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isLastRead
                  ? _gold.withValues(alpha: 0.06)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: isLastRead
                  ? Border.all(color: _gold.withValues(alpha: 0.12))
                  : null,
            ),
            child: Row(
              children: [
                // Surah number badge
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _gold.withValues(alpha: 0.1),
                    border: Border.all(
                      color: _gold.withValues(alpha: 0.2),
                      width: 0.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${surah.number}',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _gold.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Names
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        surah.nameArabic,
                        style: const TextStyle(
                          fontFamily: 'ScheherazadeNew',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _white,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Row(
                        children: [
                          Text(
                            surah.nameTransliteration,
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 12,
                              color: _white.withValues(alpha: 0.45),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: _white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              surah.isMeccan ? 'Meccan' : 'Medinan',
                              style: TextStyle(
                                fontFamily: 'Tajawal',
                                fontSize: 9,
                                color: _white.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Verse count + bookmark
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${surah.verseCount} verses',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11,
                        color: _white.withValues(alpha: 0.35),
                      ),
                    ),
                    if (hasBookmark)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Icon(Icons.bookmark, size: 14, color: _gold),
                      ),
                  ],
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_left,
                  size: 20,
                  color: _white.withValues(alpha: 0.15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // 2 — READING VIEW
  // ==========================================================================

  Widget _buildReadingView() {
    final surah = _currentSurah;
    final allAyahs = List.generate(
      surah.verseCount,
      (i) => _verseText(surah.number, i + 1),
    );

    return Scaffold(
      backgroundColor: _paperBg,
      appBar: AppBar(
        backgroundColor: _paperBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: _ink.withValues(alpha: 0.7)),
          onPressed: () => setState(() => _selectedSurah = null),
        ),
        title: Column(
          children: [
            Text(
              surah.nameArabic,
              style: const TextStyle(
                fontFamily: 'ScheherazadeNew',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _ink,
              ),
            ),
            Text(
              '${surah.nameTransliteration} — ${surah.verseCount} verses',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 11,
                color: _ink.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isBookmarked(surah.number, 1)
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _gold,
            ),
            onPressed: () => _toggleBookmark(surah.number, 1),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scrollable verses
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                // Bismillah (except Surah 9 — At-Tawbah)
                if (surah.number != 9) _buildBismillah(),

                // Verses
                for (int i = 0; i < allAyahs.length; i++)
                  _buildAyah(
                    surahNumber: surah.number,
                    ayahNumber: i + 1,
                    text: allAyahs[i],
                  ),

                const SizedBox(height: 24),

                // End-of-surah marker
                _buildSurahEnd(surah),

                const SizedBox(height: 40),
              ],
            ),
          ),

          // Bottom font controls
          _buildFontControls(),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Bismillah
  // ------------------------------------------------------------------------
  Widget _buildBismillah() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: _gold.withValues(alpha: 0.25),
                    width: 1,
                  ),
                  bottom: BorderSide(
                    color: _gold.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                style: TextStyle(
                  fontFamily: 'ScheherazadeNew',
                  fontSize: _fontSize + 4,
                  fontWeight: FontWeight.w600,
                  color: _gold,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Single ayah
  // ------------------------------------------------------------------------
  Widget _buildAyah({
    required int surahNumber,
    required int ayahNumber,
    required String text,
  }) {
    final isBm = _isBookmarked(surahNumber, ayahNumber);

    return GestureDetector(
      onLongPress: () => _toggleBookmark(surahNumber, ayahNumber),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
        decoration: BoxDecoration(
          color: isBm ? _gold.withValues(alpha: 0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isBm
              ? Border.all(color: _gold.withValues(alpha: 0.12))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Verse number marker
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _gold.withValues(alpha: 0.08),
                border: Border.all(
                  color: _gold.withValues(alpha: 0.15),
                  width: 0.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '${_toArabicNumber(ayahNumber)}',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _gold.withValues(alpha: 0.8),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Verse text
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: 'ScheherazadeNew',
                  fontSize: _fontSize,
                  fontWeight: FontWeight.w400,
                  color: _ink,
                  height: 1.9,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ),

            // Bookmark indicator
            if (isBm)
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 6),
                child: Icon(Icons.bookmark, size: 14, color: _gold),
              ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Surah end decoration
  // ------------------------------------------------------------------------
  Widget _buildSurahEnd(_SurahInfo surah) {
    return Center(
      child: Column(
        children: [
          Icon(Icons.star_rounded, color: _gold.withValues(alpha: 0.3), size: 28),
          const SizedBox(height: 8),
          Text(
            'صَدَقَ اللَّهُ الْعَظِيمُ',
            style: TextStyle(
              fontFamily: 'ScheherazadeNew',
              fontSize: _fontSize - 2,
              fontWeight: FontWeight.w600,
              color: _ink.withValues(alpha: 0.5),
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'End of ${surah.nameTransliteration}',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 12,
              color: _ink.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Font-size controls (bottom bar)
  // ------------------------------------------------------------------------
  Widget _buildFontControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _paperBg,
        border: Border(
          top: BorderSide(color: _ink.withValues(alpha: 0.06)),
        ),
      ),
      child: Row(
        children: [
          // Decrease
          IconButton(
            icon: Icon(Icons.text_decrease_rounded,
                color: _ink.withValues(alpha: 0.6)),
            onPressed: () {
              if (_fontSize > 14) _saveFontSize(_fontSize - 2);
              setState(() {});
            },
          ),

          // Slider
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                activeTrackColor: _gold,
                inactiveTrackColor: _gold.withValues(alpha: 0.15),
                thumbColor: _gold,
                overlayColor: _gold.withValues(alpha: 0.1),
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                min: 14,
                max: 42,
                value: _fontSize,
                onChanged: (v) {
                  _saveFontSize(v);
                  setState(() {});
                },
              ),
            ),
          ),

          // Increase
          IconButton(
            icon: Icon(Icons.text_increase_rounded,
                color: _ink.withValues(alpha: 0.6)),
            onPressed: () {
              if (_fontSize < 42) _saveFontSize(_fontSize + 2);
              setState(() {});
            },
          ),

          // Current size label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${_fontSize.round()}',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _gold.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Arabic numeral converter (Western → Eastern Arabic)
  // ------------------------------------------------------------------------
  static String _toArabicNumber(int n) {
    const western = '0123456789';
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    final sb = StringBuffer();
    for (final ch in n.toString().split('')) {
      final idx = western.indexOf(ch);
      sb.write(idx >= 0 ? eastern[idx] : ch);
    }
    return sb.toString();
  }
}
