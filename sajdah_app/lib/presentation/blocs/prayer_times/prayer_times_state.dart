import 'package:equatable/equatable.dart';

import '../../../domain/entities/prayer_times.dart';
import '../../../domain/entities/location_data.dart';

enum PrayerTimesStatus { initial, loading, loaded, error }

class PrayerTimesState extends Equatable {
  final PrayerTimesStatus status;
  final PrayerTimes? prayerTimes;
  final LocationData? location;
  final int calculationMethod;
  final String? errorMessage;
  final Duration? timeToNextPrayer;
  final String? nextPrayerName;

  const PrayerTimesState({
    this.status = PrayerTimesStatus.initial,
    this.prayerTimes,
    this.location,
    this.calculationMethod = 3,
    this.errorMessage,
    this.timeToNextPrayer,
    this.nextPrayerName,
  });

  PrayerTimesState copyWith({
    PrayerTimesStatus? status,
    PrayerTimes? prayerTimes,
    LocationData? location,
    int? calculationMethod,
    String? errorMessage,
    Duration? timeToNextPrayer,
    String? nextPrayerName,
  }) {
    return PrayerTimesState(
      status: status ?? this.status,
      prayerTimes: prayerTimes ?? this.prayerTimes,
      location: location ?? this.location,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      errorMessage: errorMessage,
      timeToNextPrayer: timeToNextPrayer ?? this.timeToNextPrayer,
      nextPrayerName: nextPrayerName ?? this.nextPrayerName,
    );
  }

  @override
  List<Object?> get props => [
        status,
        prayerTimes,
        location,
        calculationMethod,
        errorMessage,
        timeToNextPrayer,
        nextPrayerName,
      ];
}
