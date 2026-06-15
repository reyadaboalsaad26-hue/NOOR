import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

class PrayerTimeCard extends StatelessWidget {
  final String name;
  final String time;
  final IconData icon;
  final bool isCurrent;
  final bool isNext;
  final bool isPassed;

  const PrayerTimeCard({
    super.key,
    required this.name,
    required this.time,
    required this.icon,
    this.isCurrent = false,
    this.isNext = false,
    this.isPassed = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color bgColor;
    Color fgColor;
    Color iconColor;

    if (isCurrent) {
      bgColor = AppConstants.primaryGreen.withValues(alpha: 0.15);
      fgColor = AppConstants.primaryGreen;
      iconColor = AppConstants.primaryGreen;
    } else if (isNext) {
      bgColor = AppConstants.goldAccent.withValues(alpha: 0.15);
      fgColor = isDark ? AppConstants.goldAccent : AppConstants.goldAccent;
      iconColor = AppConstants.goldAccent;
    } else if (isPassed) {
      bgColor = Colors.transparent;
      fgColor = isDark ? Colors.grey[600]! : Colors.grey[400]!;
      iconColor = isDark ? Colors.grey[600]! : Colors.grey[400]!;
    } else {
      bgColor = Colors.transparent;
      fgColor = isDark ? Colors.white70 : Colors.black87;
      iconColor = isDark ? Colors.white54 : Colors.black54;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: isNext
            ? Border.all(
                color: AppConstants.goldAccent.withValues(alpha: 0.4),
                width: 1.5,
              )
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Icon(icon, color: iconColor, size: 24),
        title: Text(
          name,
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 16,
            fontWeight: isCurrent || isNext ? FontWeight.w700 : FontWeight.w500,
            color: fgColor,
          ),
        ),
        trailing: Text(
          time,
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 18,
            fontWeight: isCurrent || isNext ? FontWeight.w700 : FontWeight.w500,
            color: fgColor,
          ),
        ),
        onTap: () {},
      ),
    );
  }
}
