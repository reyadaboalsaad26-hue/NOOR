import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';

class CountdownTimer extends StatelessWidget {
  final String nextPrayerName;
  final Duration timeRemaining;

  const CountdownTimer({
    super.key,
    required this.nextPrayerName,
    required this.timeRemaining,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppConstants.darkCard,
                  AppConstants.darkSurface,
                ]
              : [
                  AppConstants.primaryGreen,
                  AppConstants.deepOlive,
                ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryGreen.withValues(alpha: isDark ? 0.1 : 0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // "Next Prayer" label
          Text(
            'Next Prayer',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? Colors.grey[400] : Colors.white70,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),

          // Next prayer name
          Text(
            nextPrayerName,
            style: TextStyle(
              fontFamily: 'ScheherazadeNew',
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: isDark ? AppConstants.goldAccent : Colors.white,
            ),
          ),
          const SizedBox(height: 8),

          // Countdown
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              timeRemaining.toCountdownString(),
              key: ValueKey(timeRemaining.inSeconds),
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 32,
                fontWeight: FontWeight.w300,
                color: isDark ? Colors.white70 : Colors.white.withValues(alpha: 0.85),
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
