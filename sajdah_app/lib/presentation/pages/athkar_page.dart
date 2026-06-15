import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';

// ============================================================================
// Sajdah — AthkarPage
//
// Two-mode screen:
//   1. Index — category cards (Morning, Evening, Post-Prayer, Sleep).
//   2. Counter — tap-anywhere tasbeeh with haptic feedback & auto-advance.
//
// Palette:
//   Background 0xFF122420
//   Card       0xFF1B352F
//   Gold       0xFFD4AF37
//   White      0xFFFFFFFF
// ============================================================================

// --------------------------------------------------------------------------
// Data model
// --------------------------------------------------------------------------
class _Dhikr {
  final String arabicText;
  final String? translation;
  final int target;

  const _Dhikr({
    required this.arabicText,
    this.translation,
    required this.target,
  });
}

class _AthkarCategory {
  final String title;
  final String titleAr;
  final IconData icon;
  final Color color;
  final List<_Dhikr> athkar;

  const _AthkarCategory({
    required this.title,
    required this.titleAr,
    required this.icon,
    required this.color,
    required this.athkar,
  });
}

// --------------------------------------------------------------------------
// Athkar data — authentic phrases with traditional counts
// --------------------------------------------------------------------------
const List<_AthkarCategory> _categories = [
  // --- Morning ---
  _AthkarCategory(
    title: 'Morning Athkar',
    titleAr: 'أذكار الصباح',
    icon: Icons.wb_sunny_rounded,
    color: Color(0xFFF9A825),
    athkar: [
      _Dhikr(arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', target: 100),
      _Dhikr(arabicText: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', target: 100),
      _Dhikr(arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ', target: 10),
      _Dhikr(arabicText: 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ', target: 1),
      _Dhikr(arabicText: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ', target: 1),
      _Dhikr(arabicText: 'سُبْحَانَ اللَّهِ الْعَظِيمِ وَبِحَمْدِهِ', target: 3),
      _Dhikr(arabicText: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا', target: 1),
      _Dhikr(arabicText: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ', target: 3),
      _Dhikr(arabicText: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا', target: 3),
    ],
  ),

  // --- Evening ---
  _AthkarCategory(
    title: 'Evening Athkar',
    titleAr: 'أذكار المساء',
    icon: Icons.nightlight_round,
    color: Color(0xFF5C6BC0),
    athkar: [
      _Dhikr(arabicText: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', target: 100),
      _Dhikr(arabicText: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ', target: 100),
      _Dhikr(arabicText: 'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ', target: 1),
      _Dhikr(arabicText: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ', target: 1),
      _Dhikr(arabicText: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', target: 1),
      _Dhikr(arabicText: 'سُبْحَانَ اللَّهِ الْعَظِيمِ وَبِحَمْدِهِ', target: 3),
      _Dhikr(arabicText: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي', target: 3),
      _Dhikr(arabicText: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ', target: 3),
    ],
  ),

  // --- Post-Prayer ---
  _AthkarCategory(
    title: 'Post-Prayer Athkar',
    titleAr: 'أذكار بعد الصلاة',
    icon: Icons.mosque_rounded,
    color: Color(0xFF66BB6A),
    athkar: [
      _Dhikr(arabicText: 'أَسْتَغْفِرُ اللَّهَ', target: 3),
      _Dhikr(arabicText: 'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ', target: 1),
      _Dhikr(arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ', target: 1),
      _Dhikr(arabicText: 'سُبْحَانَ اللَّهِ', target: 33),
      _Dhikr(arabicText: 'الْحَمْدُ لِلَّهِ', target: 33),
      _Dhikr(arabicText: 'اللَّهُ أَكْبَرُ', target: 33),
      _Dhikr(arabicText: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ', target: 1),
      _Dhikr(arabicText: 'اللَّهُمَّ أَعِنِّي عَلَىٰ ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ', target: 1),
    ],
  ),

  // --- Sleep ---
  _AthkarCategory(
    title: 'Before Sleep',
    titleAr: 'أذكار النوم',
    icon: Icons.bedtime_rounded,
    color: Color(0xFF7E57C2),
    athkar: [
      _Dhikr(arabicText: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', target: 1),
      _Dhikr(arabicText: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ', target: 1),
      _Dhikr(arabicText: 'سُبْحَانَ اللَّهِ', target: 33),
      _Dhikr(arabicText: 'الْحَمْدُ لِلَّهِ', target: 33),
      _Dhikr(arabicText: 'اللَّهُ أَكْبَرُ', target: 34),
      _Dhikr(arabicText: 'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ', target: 1),
      _Dhikr(arabicText: 'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ', target: 1),
      _Dhikr(arabicText: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', target: 3),
    ],
  ),
];

// ============================================================================
// Main Widget
// ============================================================================

class AthkarPage extends StatefulWidget {
  const AthkarPage({super.key});

  @override
  State<AthkarPage> createState() => _AthkarPageState();
}

class _AthkarPageState extends State<AthkarPage> {
  // --------------------------------------------------------------------------
  // State
  // --------------------------------------------------------------------------
  int? _selectedCategoryIndex; // null → show index view
  int _currentDhikrIndex = 0;
  int _currentProgress = 0; // how many times user has tapped for current dhikr
  bool _justAdvanced = false; // flash animation flag

  // --------------------------------------------------------------------------
  // Derived getters
  // --------------------------------------------------------------------------
  _AthkarCategory get _category => _categories[_selectedCategoryIndex!];
  _Dhikr get _currentDhikr => _category.athkar[_currentDhikrIndex];
  int get _remaining => _currentDhikr.target - _currentProgress;
  bool get _isComplete => _currentProgress >= _currentDhikr.target;
  bool get _isLastDhikr => _currentDhikrIndex >= _category.athkar.length - 1;

  // --------------------------------------------------------------------------
  // Tap handler
  // --------------------------------------------------------------------------
  void _handleTap() {
    if (_selectedCategoryIndex == null) return;

    setState(() {
      _currentProgress++;
      _justAdvanced = false;
    });

    // Subtle haptic on every tap
    HapticFeedback.lightImpact();

    // Check if target reached
    if (_isComplete) {
      // Long vibration to signal completion
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 80), () {
        HapticFeedback.heavyImpact();
      });

      if (_isLastDhikr) {
        // All done — show completion briefly, then go to index
        _showCompletion();
      } else {
        // Advance to next dhikr
        _advanceToNext();
      }
    }
  }

  void _advanceToNext() {
    setState(() {
      _currentDhikrIndex++;
      _currentProgress = 0;
      _justAdvanced = true;
    });
    // Clear flash after a moment
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _justAdvanced = false);
    });
  }

  void _showCompletion() {
    setState(() {
      _justAdvanced = true;
    });
    // Vibrate pattern
    Future.delayed(const Duration(milliseconds: 150), () {
      HapticFeedback.heavyImpact();
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      HapticFeedback.heavyImpact();
    });
    // Return to index after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _resetAndGoBack();
    });
  }

  void _resetAndGoBack() {
    setState(() {
      _selectedCategoryIndex = null;
      _currentDhikrIndex = 0;
      _currentProgress = 0;
      _justAdvanced = false;
    });
  }

  // --------------------------------------------------------------------------
  // Select category
  // --------------------------------------------------------------------------
  void _selectCategory(int index) {
    HapticFeedback.mediumImpact();
    setState(() {
      _selectedCategoryIndex = index;
      _currentDhikrIndex = 0;
      _currentProgress = 0;
    });
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    if (_selectedCategoryIndex != null) return _buildCounterView();
    return _buildIndexView();
  }

  // ==========================================================================
  // 1 — INDEX VIEW
  // ==========================================================================

  Widget _buildIndexView() {
    const bg = Color(0xFF122420);
    const gold = Color(0xFFD4AF37);
    const white = Color(0xFFFFFFFF);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'الأذكار',
          style: TextStyle(
            fontFamily: 'ScheherazadeNew',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: gold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        itemCount: _categories.length,
        itemBuilder: (context, index) => _buildCategoryCard(_categories[index], index),
      ),
    );
  }

  Widget _buildCategoryCard(_AthkarCategory cat, int index) {
    const gold = Color(0xFFD4AF37);
    const white = Color(0xFFFFFFFF);
    final isDark = true;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _selectCategory(index),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1B352F),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: cat.color.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                // Category icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cat.color.withValues(alpha: 0.1),
                    border: Border.all(
                      color: cat.color.withValues(alpha: 0.15),
                      width: 0.5,
                    ),
                  ),
                  child: Icon(cat.icon, color: cat.color, size: 26),
                ),
                const SizedBox(width: 18),

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.titleAr,
                        style: const TextStyle(
                          fontFamily: 'ScheherazadeNew',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cat.title,
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13,
                          color: white.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),

                // Count badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${cat.athkar.length} athkar',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 11,
                      color: gold.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_left,
                  size: 20,
                  color: white.withValues(alpha: 0.12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // 2 — COUNTER VIEW (Tasbeeh)
  // ==========================================================================

  Widget _buildCounterView() {
    const bg = Color(0xFF122420);
    const gold = Color(0xFFD4AF37);
    const white = Color(0xFFFFFFFF);

    final dhikr = _currentDhikr;
    final progress = _currentProgress;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: white.withValues(alpha: 0.6)),
          onPressed: _resetAndGoBack,
        ),
        title: Text(
          _category.titleAr,
          style: const TextStyle(
            fontFamily: 'ScheherazadeNew',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: white,
          ),
        ),
        centerTitle: true,
        actions: [
          // Progress indicator across athkar
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${_currentDhikrIndex + 1}/${_category.athkar.length}',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12,
                  color: white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            const Spacer(flex: 1),

            // --- Progress ring ---
            _buildProgressRing(progress, dhikr.target),

            const SizedBox(height: 32),

            // --- Dhikr text ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, anim) {
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.15),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  key: ValueKey('${_currentDhikrIndex}_$_justAdvanced'),
                  children: [
                    Text(
                      dhikr.arabicText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'ScheherazadeNew',
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: white,
                        height: 1.7,
                      ),
                    ),
                    if (dhikr.translation != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        dhikr.translation!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 14,
                          color: white.withValues(alpha: 0.45),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // --- Remaining hint ---
            const SizedBox(height: 28),
            Text(
              _isComplete
                  ? '✅ Completed!'
                  : 'Tap anywhere to count — $_remaining remaining',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 12,
                color: _isComplete
                    ? const Color(0xFF4CAF50)
                    : white.withValues(alpha: 0.3),
              ),
            ),

            const Spacer(flex: 1),

            // --- Bottom progress dots ---
            _buildDhikrDots(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Progress ring
  // ------------------------------------------------------------------------
  Widget _buildProgressRing(int progress, int target) {
    const white = Color(0xFFFFFFFF);
    const gold = Color(0xFFD4AF37);
    final fraction = target > 0 ? progress / target : 0.0;
    final isComplete = progress >= target;

    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ring
          SizedBox(
            width: 200,
            height: 200,
            child: CustomPaint(
              painter: _RingPainter(
                fraction: fraction,
                trackColor: white.withValues(alpha: 0.06),
                progressColor: isComplete
                    ? const Color(0xFF4CAF50)
                    : gold,
                strokeWidth: 6,
              ),
            ),
          ),
          // Count text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${progress.clamp(0, target)}',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 52,
                  fontWeight: FontWeight.w200,
                  color: isComplete
                      ? const Color(0xFF4CAF50)
                      : white,
                  letterSpacing: 1,
                ),
              ),
              Text(
                '/ $target',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: white.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------------
  // Dhikr progress dots
  // ------------------------------------------------------------------------
  Widget _buildDhikrDots() {
    const white = Color(0xFFFFFFFF);
    final count = _category.athkar.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == _currentDhikrIndex;
        final isDone = i < _currentDhikrIndex;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 10 : 6,
          height: isActive ? 10 : 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDone
                ? const Color(0xFF4CAF50).withValues(alpha: 0.5)
                : isActive
                    ? const Color(0xFFD4AF37)
                    : white.withValues(alpha: 0.1),
          ),
        );
      }),
    );
  }
}

// ============================================================================
// Circular progress ring painter
// ============================================================================

class _RingPainter extends CustomPainter {
  final double fraction;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  _RingPainter({
    required this.fraction,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = (min(cx, cy) - strokeWidth / 2);

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(cx, cy), r, trackPaint);

    // Progress arc
    if (fraction > 0) {
      final progressPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        -pi / 2, // start from top (12 o'clock)
        2 * pi * fraction,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.fraction != fraction ||
      old.trackColor != trackColor ||
      old.progressColor != progressColor;
}
