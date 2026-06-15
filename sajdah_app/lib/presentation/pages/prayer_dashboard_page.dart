import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/date_utils.dart';
import '../../core/utils/hijri_converter.dart';

// ---------------------------------------------------------------------------
// Sajdah — PrayerDashboardPage
//
// The main dashboard showing: greeting header, next-prayer hero card with a
// live HH:MM:SS countdown, a full daily-prayer list with active/next/passed
// visual states, and a quick-access grid.
//
// Palette:
//   Background  0xFF122420  (Dark Olive Green)
//   Card        0xFF1B352F
//   Gold        0xFFD4AF37
//   Text        0xFFFFFFFF
//
// This file is fully self-contained — uses mock prayer times so it renders
// immediately.  Swap _prayerData() for a BLoC / repository call in
// production.
// ---------------------------------------------------------------------------

// ============================================================================
// Main Widget
// ============================================================================

class PrayerDashboardPage extends StatefulWidget {
  const PrayerDashboardPage({super.key});

  @override
  State<PrayerDashboardPage> createState() => _PrayerDashboardPageState();
}

class _PrayerDashboardPageState extends State<PrayerDashboardPage>
    with TickerProviderStateMixin {
  // --------------------------------------------------------------------------
  // Constants (mock data — replace with injected repository in prod)
  // --------------------------------------------------------------------------
  static const _bgColor = Color(0xFF122420);
  static const _cardColor = Color(0xFF1B352F);
  static const _gold = Color(0xFFD4AF37);
  static const _white = Color(0xFFFFFFFF);

  static const _mockTimes = {
    'Fajr': TimeOfDay(hour: 4, minute: 32),
    'Shuruq': TimeOfDay(hour: 5, minute: 48),
    'Dhuhr': TimeOfDay(hour: 12, minute: 15),
    'Asr': TimeOfDay(hour: 15, minute: 45),
    'Maghrib': TimeOfDay(hour: 19, minute: 12),
    'Isha': TimeOfDay(hour: 20, minute: 35),
  };

  static const _prayerOrder = [
    'Fajr', 'Shuruq', 'Dhuhr', 'Asr', 'Maghrib', 'Isha',
  ];

  static const _arabicNames = {
    'Fajr': 'الفجر',
    'Shuruq': 'الشروق',
    'Dhuhr': 'الظهر',
    'Asr': 'العصر',
    'Maghrib': 'المغرب',
    'Isha': 'العشاء',
  };

  static const _prayerIcons = {
    'Fajr': Icons.brightness_3,
    'Shuruq': Icons.wb_sunny_outlined,
    'Dhuhr': Icons.wb_sunny,
    'Asr': Icons.light_mode,
    'Maghrib': Icons.wb_twilight,
    'Isha': Icons.nights_stay,
  };

  // --------------------------------------------------------------------------
  // Mutable state
  // --------------------------------------------------------------------------
  DateTime _now = DateTime.now();
  Timer? _countdownTimer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Display strings cached on init & date-boundary
  String _hijriDateStr = '';
  String _gregorianDateStr = '';

  // --------------------------------------------------------------------------
  // Lifecycle
  // --------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();

    _cacheDateStrings();

    // Pulse that gently "breathes" the hero card.
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Tick every second to keep the countdown live.
    _countdownTimer =
        Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  /// Called every second — updates [_now] and refreshes date labels at
  /// midnight.
  void _onTick() {
    if (!mounted) return;
    setState(() {
      final oldDay = _now.day;
      _now = DateTime.now();
      if (_now.day != oldDay) _cacheDateStrings();
    });
  }

  void _cacheDateStrings() {
    final d = DateTime.now();
    _gregorianDateStr = _formatGregorian(d);
    final h = HijriConverter.fromGregorian(d);
    _hijriDateStr = '${h.day} ${h.monthName} ${h.year} AH';
  }

  // --------------------------------------------------------------------------
  // Helpers
  // --------------------------------------------------------------------------

  /// Build a [DateTime] for today at the given [TimeOfDay].
  DateTime _todayAt(TimeOfDay t) =>
      DateTime(_now.year, _now.month, _now.day, t.hour, t.minute);

  /// Returns the next prayer entry whose time is still ahead.
  _PrayerData? _findNext(List<_PrayerData> prayers) {
    for (final p in prayers) {
      if (p.time.isAfter(_now)) return p;
    }
    // All passed → first prayer tomorrow.
    return prayers.isNotEmpty ? prayers.first : null;
  }

  /// Build the ordered list of [_PrayerData] with resolved status.
  List<_PrayerData> _buildPrayerData() {
    final now = _now;
    final entries = <_PrayerData>[];
    String? nextName;

    // First pass — find the next prayer name.
    for (final name in _prayerOrder) {
      final t = _todayAt(_mockTimes[name]!);
      if (t.isAfter(now)) {
        nextName = name;
        break;
      }
    }

    // Second pass — build entries with status.
    for (final name in _prayerOrder) {
      final t = _todayAt(_mockTimes[name]!);
      _PrayerStatus status;
      if (name == nextName) {
        status = _PrayerStatus.next;
      } else if (t.isBefore(now) && name != nextName) {
        status = _PrayerStatus.passed;
      } else {
        status = _PrayerStatus.upcoming;
      }
      entries.add(_PrayerData(
        name: name,
        arabic: _arabicNames[name]!,
        time: t,
        icon: _prayerIcons[name]!,
        status: status,
      ));
    }
    return entries;
  }

  /// 12-hour clock string with leading zeros (e.g. "04:32 AM").
  String _formatTime12(DateTime dt) {
    final h = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final mer = dt.hour >= 12 ? 'PM' : 'AM';
    return '${h.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $mer';
  }

  static String _formatGregorian(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
      'Sunday',
    ];
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  // ==========================================================================
  // BUILD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    final prayers = _buildPrayerData();
    final next = _findNext(prayers);

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 26),
              _buildHeroCard(next),
              const SizedBox(height: 32),
              _buildSectionTitle('Prayer Times', 'أوقات الصلاة'),
              const SizedBox(height: 14),
              _buildPrayerList(prayers),
              const SizedBox(height: 32),
              _buildSectionTitle('Quick Access', 'الوصول السريع'),
              const SizedBox(height: 16),
              _buildQuickAccess(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // 1. HEADER
  // ==========================================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Greeting ---
          Text(
            'السلام عليكم،',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontFamily: 'ScheherazadeNew',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: _white.withValues(alpha: 0.7),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  'يا رياض',
                  style: const TextStyle(
                    fontFamily: 'ScheherazadeNew',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _white,
                    height: 1.2,
                  ),
                ),
              ),
              Text(
                'Assalamu Alaikum, Reyad',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: _white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // --- Location ---
          Row(
            children: [
              Icon(Icons.near_me_rounded, size: 14, color: _gold),
              const SizedBox(width: 6),
              Text(
                'Cairo, Egypt',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _white.withValues(alpha: 0.65),
                ),
              ),
              const Spacer(),
              Text(
                'القاهرة، مصر',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // --- Dates ---
          Row(
            children: [
              // Hijri
              Row(
                children: [
                  Icon(Icons.calendar_month_rounded,
                      size: 13, color: _gold.withValues(alpha: 0.8)),
                  const SizedBox(width: 6),
                  Text(
                    _hijriDateStr,
                    style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _gold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Gregorian
              Text(
                _gregorianDateStr,
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: _white.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 2. HERO CARD (next prayer + live countdown)
  // ==========================================================================

  Widget _buildHeroCard(_PrayerData? next) {
    final Duration remaining;
    final String nextName;
    final String nextArabic;

    if (next != null) {
      final diff = next.time.difference(_now);
      remaining = diff.isNegative ? Duration.zero : diff;
      nextName = next.name;
      nextArabic = next.arabic;
    } else {
      remaining = Duration.zero;
      nextName = '--';
      nextArabic = '---';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) => Transform.scale(
          scale: _pulseAnimation.value,
          child: child,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1B3A2F),
                Color(0xFF0F2B20),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: _gold.withValues(alpha: 0.08),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
            border: Border.all(
              color: _gold.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              // Subtle geometric pattern in background
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: CustomPaint(
                    painter: _GeometricPatternPainter(
                      color: _gold.withValues(alpha: 0.04),
                    ),
                  ),
                ),
              ),
              // Content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // "Next Prayer" label
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Next Prayer',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _white.withValues(alpha: 0.5),
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'الصلاة القادمة',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _white.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Prayer name (English)
                  Text(
                    nextName,
                    style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: _white,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Prayer name (Arabic)
                  Text(
                    nextArabic,
                    style: const TextStyle(
                      fontFamily: 'ScheherazadeNew',
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: _gold,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Countdown pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: _white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: _gold.withValues(alpha: 0.12),
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      remaining.toCountdownHMS(),
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 40,
                        fontWeight: FontWeight.w200,
                        color: _gold,
                        letterSpacing: 4,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'until Adhan',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: _white.withValues(alpha: 0.35),
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // 3. PRAYER LIST
  // ==========================================================================

  Widget _buildSectionTitle(String en, String ar) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Text(
            en,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _white.withValues(alpha: 0.85),
            ),
          ),
          const Spacer(),
          Text(
            ar,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _white.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerList(List<_PrayerData> prayers) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: List.generate(prayers.length, (i) {
            final p = prayers[i];
            final isLast = i == prayers.length - 1;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PrayerRowWidget(
                  name: p.name,
                  arabic: p.arabic,
                  timeStr: _formatTime12(p.time),
                  icon: p.icon,
                  status: p.status,
                ),
                if (!isLast)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 56,
                    endIndent: 16,
                    color: _white.withValues(alpha: 0.04),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // ==========================================================================
  // 4. QUICK ACCESS
  // ==========================================================================

  Widget _buildQuickAccess() {
    const items = [
      _QuickItem(icon: Icons.menu_book_rounded, label: 'القرآن الكريم', sub: 'Quran'),
      _QuickItem(icon: Icons.explore_rounded, label: 'اتجاه القبلة', sub: 'Qibla'),
      _QuickItem(icon: Icons.favorite_border_rounded, label: 'حصن المسلم', sub: 'Athkar'),
      _QuickItem(icon: Icons.place_rounded, label: 'المساجد القريبة', sub: 'Mosques'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: items
            .map((item) => _QuickAccessTile(
                  icon: item.icon,
                  label: item.label,
                  subtitle: item.sub,
                ))
            .toList(),
      ),
    );
  }
}

// ============================================================================
// Data classes
// ============================================================================

enum _PrayerStatus { passed, next, upcoming }

class _PrayerData {
  final String name;
  final String arabic;
  final DateTime time;
  final IconData icon;
  final _PrayerStatus status;

  const _PrayerData({
    required this.name,
    required this.arabic,
    required this.time,
    required this.icon,
    required this.status,
  });
}

class _QuickItem {
  final IconData icon;
  final String label;
  final String sub;
  const _QuickItem({
    required this.icon,
    required this.label,
    required this.sub,
  });
}

// ============================================================================
// Sub-widgets
// ============================================================================

// ---------------------------------------------------------------------------
// _PrayerRowWidget — single row in the prayer-times list.
// Visually distinguishes next (gold border/glow), passed (dimmed + check),
// and upcoming (normal).
// ---------------------------------------------------------------------------
class _PrayerRowWidget extends StatelessWidget {
  final String name;
  final String arabic;
  final String timeStr;
  final IconData icon;
  final _PrayerStatus status;

  const _PrayerRowWidget({
    required this.name,
    required this.arabic,
    required this.timeStr,
    required this.icon,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    const white = Color(0xFFFFFFFF);

    final bool isNext = status == _PrayerStatus.next;
    final bool isPassed = status == _PrayerStatus.passed;
    final double baseOpacity = isPassed ? 0.4 : 1.0;

    final Color tileBg;
    final Color fg;
    final Color iconColor;
    final Color timeColor;

    if (isNext) {
      tileBg = gold.withValues(alpha: 0.08);
      fg = gold;
      iconColor = gold;
      timeColor = gold;
    } else if (isPassed) {
      tileBg = Colors.transparent;
      fg = white.withValues(alpha: 0.35);
      iconColor = white.withValues(alpha: 0.25);
      timeColor = white.withValues(alpha: 0.3);
    } else {
      tileBg = Colors.transparent;
      fg = white.withValues(alpha: 0.75);
      iconColor = white.withValues(alpha: 0.55);
      timeColor = white.withValues(alpha: 0.7);
    }

    return Container(
      decoration: BoxDecoration(
        color: tileBg,
        borderRadius: BorderRadius.circular(14),
        border: isNext
            ? Border.all(color: gold.withValues(alpha: 0.3), width: 1.2)
            : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          // Icon
          SizedBox(
            width: 28,
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 14),

          // Names
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15,
                    fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  arabic,
                  style: TextStyle(
                    fontFamily: 'ScheherazadeNew',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: fg.withValues(alpha: isNext ? 0.8 : 0.55 * baseOpacity),
                  ),
                ),
              ],
            ),
          ),

          // Time
          Text(
            timeStr,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
              color: timeColor,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(width: 8),

          // Status indicator
          if (isNext)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: gold,
              ),
            )
          else if (isPassed)
            Icon(Icons.check_circle_outlined,
                size: 16, color: white.withValues(alpha: 0.2))
          else
            const SizedBox(width: 16),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _QuickAccessTile — circular quick-access button with Arabic label.
// ---------------------------------------------------------------------------
class _QuickAccessTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;

  const _QuickAccessTile({
    required this.icon,
    required this.label,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFD4AF37);
    const white = Color(0xFFFFFFFF);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        // TODO: navigate to respective page
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gold.withValues(alpha: 0.08),
              border: Border.all(
                color: gold.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            child: Icon(icon, color: gold, size: 26),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'ScheherazadeNew',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: white,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 9,
              fontWeight: FontWeight.w400,
              color: white.withValues(alpha: 0.35),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _GeometricPatternPainter — draws a subtle repeating diamond/arch pattern
// on the hero card background for a premium Islamic aesthetic.
// Uses no external assets — pure Canvas.
// ---------------------------------------------------------------------------
class _GeometricPatternPainter extends CustomPainter {
  final Color color;

  _GeometricPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(size.width, size.height) * 0.45;

    // --- Concentric diamonds ---
    for (int i = 0; i < 3; i++) {
      final scale = 0.3 + i * 0.25;
      final d = r * scale;
      final path = Path()
        ..moveTo(cx, cy - d)
        ..lineTo(cx + d, cy)
        ..lineTo(cx, cy + d)
        ..lineTo(cx - d, cy)
        ..close();
      canvas.drawPath(path, paint);
    }

    // --- Radial lines from centre ---
    paint.strokeWidth = 0.8;
    for (int i = 0; i < 8; i++) {
      final angle = i * (pi / 4);
      final dx = cos(angle) * r * 0.9;
      final dy = sin(angle) * r * 0.9;
      canvas.drawLine(Offset(cx, cy), Offset(cx + dx, cy + dy), paint);
    }

    // --- Outer arch ---
    final archPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final archPath = Path()
      ..moveTo(cx - r * 0.6, cy + r * 0.3)
      ..quadraticBezierTo(cx, cy - r * 0.5, cx + r * 0.6, cy + r * 0.3);
    canvas.drawPath(archPath, archPaint);
  }

  @override
  bool shouldRepaint(covariant _GeometricPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
