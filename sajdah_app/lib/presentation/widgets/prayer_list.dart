import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../domain/entities/prayer_times.dart';
import 'prayer_time_card.dart';

class PrayerList extends StatelessWidget {
  final PrayerTimes prayerTimes;

  const PrayerList({super.key, required this.prayerTimes});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentName = prayerTimes.currentPrayerName;
    final nextName = prayerTimes.nextPrayerName;

    final prayers = [
      _PrayerEntry(
        name: 'Fajr',
        time: prayerTimes.fajr,
        icon: Icons.wb_twilight,
      ),
      _PrayerEntry(
        name: 'Sunrise',
        time: prayerTimes.sunrise,
        icon: Icons.wb_sunny,
      ),
      _PrayerEntry(
        name: 'Dhuhr',
        time: prayerTimes.dhuhr,
        icon: Icons.sunny,
      ),
      _PrayerEntry(
        name: 'Asr',
        time: prayerTimes.asr,
        icon: Icons.sunny_snowing,
      ),
      _PrayerEntry(
        name: 'Maghrib',
        time: prayerTimes.maghrib,
        icon: Icons.sunset,
      ),
      _PrayerEntry(
        name: 'Isha',
        time: prayerTimes.isha,
        icon: Icons.nights_stay,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: prayers.map((p) {
            final isCurrent = p.name == currentName;
            final isNext = p.name == nextName;
            final isPassed = p.time.isBefore(now) && !isCurrent;

            return PrayerTimeCard(
              name: p.name,
              time: p.time.toTimeString(),
              icon: p.icon,
              isCurrent: isCurrent,
              isNext: isNext,
              isPassed: isPassed,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _PrayerEntry {
  final String name;
  final DateTime time;
  final IconData icon;

  const _PrayerEntry({
    required this.name,
    required this.time,
    required this.icon,
  });
}
