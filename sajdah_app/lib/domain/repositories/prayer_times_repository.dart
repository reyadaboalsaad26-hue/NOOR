import 'package:dartz/dartz.dart' show Either;

import '../entities/prayer_times.dart';
import '../entities/location_data.dart';
import '../../core/errors/failures.dart';

abstract class PrayerTimesRepository {
  Either<Failure, PrayerTimes> calculatePrayerTimes({
    required LocationData location,
    required int calculationMethod,
    required int madhab,
  });

  Future<Either<Failure, List<String>>> getCalculationMethods();

  Future<Either<Failure, void>> saveCalculationMethod(int methodId);
  Future<Either<Failure, int>> loadCalculationMethod();

  Future<Either<Failure, LocationData>> getSavedLocation();
  Future<Either<Failure, void>> saveLocation(LocationData location);
}
