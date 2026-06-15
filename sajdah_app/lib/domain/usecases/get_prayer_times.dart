import 'package:dartz/dartz.dart' show Either;

import '../entities/prayer_times.dart';
import '../entities/location_data.dart';
import '../repositories/prayer_times_repository.dart';
import '../../core/errors/failures.dart';

class GetPrayerTimes {
  final PrayerTimesRepository repository;

  GetPrayerTimes(this.repository);

  Either<Failure, PrayerTimes> call({
    required LocationData location,
    int calculationMethod = 3,  // MWL default
    int madhab = 0,             // Shafi
  }) {
    return repository.calculatePrayerTimes(
      location: location,
      calculationMethod: calculationMethod,
      madhab: madhab,
    );
  }
}
