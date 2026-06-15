import 'package:equatable/equatable.dart';

class PrayerTimes extends Equatable {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime? imsak;
  final DateTime? midnight;

  const PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    this.imsak,
    this.midnight,
  });

  DateTime get currentPrayer {
    final now = DateTime.now();
    if (now.isAfter(fajr) && now.isBefore(dhuhr)) return fajr;
    if (now.isAfter(dhuhr) && now.isBefore(asr)) return dhuhr;
    if (now.isAfter(asr) && now.isBefore(maghrib)) return asr;
    if (now.isAfter(maghrib) && now.isBefore(isha)) return maghrib;
    if (now.isAfter(isha)) return isha;
    return fajr;
  }

  DateTime? get nextPrayer {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return fajr;
    if (now.isBefore(dhuhr)) return dhuhr;
    if (now.isBefore(asr)) return asr;
    if (now.isBefore(maghrib)) return maghrib;
    if (now.isBefore(isha)) return isha;
    return fajr.add(const Duration(days: 1));
  }

  Duration get timeToNextPrayer {
    final next = nextPrayer;
    if (next == null) return Duration.zero;
    final diff = next.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  String get currentPrayerName {
    final now = DateTime.now();
    if (now.isAfter(isha) || now.isBefore(fajr)) return 'Isha';
    if (now.isAfter(fajr) && now.isBefore(sunrise)) return 'Fajr';
    if (now.isAfter(sunrise) && now.isBefore(dhuhr)) return 'Sunrise';
    if (now.isAfter(dhuhr) && now.isBefore(asr)) return 'Dhuhr';
    if (now.isAfter(asr) && now.isBefore(maghrib)) return 'Asr';
    if (now.isAfter(maghrib) && now.isBefore(isha)) return 'Maghrib';
    return 'Fajr';
  }

  String get nextPrayerName {
    final now = DateTime.now();
    if (now.isBefore(fajr)) return 'Fajr';
    if (now.isBefore(dhuhr)) return 'Dhuhr';
    if (now.isBefore(asr)) return 'Asr';
    if (now.isBefore(maghrib)) return 'Maghrib';
    if (now.isBefore(isha)) return 'Isha';
    return 'Fajr';
  }

  @override
  List<Object> get props => [fajr, sunrise, dhuhr, asr, maghrib, isha];
}
