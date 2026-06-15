import 'package:dartz/dartz.dart';
import 'package:adhan_dart/adhan_dart.dart';

import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/prayer_times.dart';
import '../../domain/entities/location_data.dart';
import '../../domain/repositories/prayer_times_repository.dart';
import '../datasources/local/prayer_times_local_datasource.dart';
import '../datasources/remote/firebase_datasource.dart';
import '../models/location_model.dart';

class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  final PrayerTimesLocalDataSource localDataSource;
  final FirebaseDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  PrayerTimesRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Either<Failure, PrayerTimes> calculatePrayerTimes({
    required LocationData location,
    required int calculationMethod,
    required int madhab,
  }) {
    try {
      final coords = Coordinates(location.latitude, location.longitude);
      final date = DateComponents.fromDate(DateTime.now());
      final params = _getCalculationParams(calculationMethod);

      final prayerTimes = PrayerTimesCalculator(
        coordinates: coords,
        date: date,
        calculationParameters: params,
      );

      return Right(PrayerTimes(
        fajr: prayerTimes.fajr!,
        sunrise: prayerTimes.sunrise!,
        dhuhr: prayerTimes.dhuhr!,
        asr: prayerTimes.asr!,
        maghrib: prayerTimes.maghrib!,
        isha: prayerTimes.isha!,
        imsak: prayerTimes.imsak,
        midnight: prayerTimes.middleOfTheNight,
      ));
    } catch (e) {
      return Left(PrayerTimesFailure(
        'Failed to calculate prayer times: ${e.toString()}',
      ));
    }
  }

  CalculationParameters _getCalculationParams(int methodId) {
    CalculationParameters params;

    switch (methodId) {
      case 1: // University of Islamic Sciences, Karachi
        params = Karachi();
      case 2: // ISNA
        params = Isna();
      case 3: // Muslim World League
        params = MuslimWorldLeague();
      case 4: // Umm Al-Qura, Makka
        params = UmmQura();
      case 5: // Egyptian General Authority of Survey
        params = Egyptian();
      case 9: // Gulf Region
        params = Gulf();
      case 10: // Dubai
        params = Dubai();
      default:
        params = MuslimWorldLeague();
    }

    // Apply high latitude rule
    params.adjustments = PrayerAdjustments(
      fajrAngle: params.fajrAngle,
      ishaAngle: params.ishaAngle,
      highLatitudeRule: HighLatitudeRule(
        rule: HighLatitudeAqrabBalad,
      ),
    );

    return params;
  }

  @override
  Future<Either<Failure, List<String>>> getCalculationMethods() async {
    return const Right([
      'Muslim World League',
      'Egyptian General Authority',
      'Umm Al-Qura (Makka)',
      'University of Islamic Sciences, Karachi',
      'Islamic Society of North America',
      'Gulf Region',
      'Dubai',
    ]);
  }

  @override
  Future<Either<Failure, int>> loadCalculationMethod() async {
    try {
      final method = await localDataSource.loadCalculationMethod();
      return Right(method);
    } catch (e) {
      return Left(DatabaseFailure('Failed to load calculation method'));
    }
  }

  @override
  Future<Either<Failure, void>> saveCalculationMethod(int methodId) async {
    try {
      await localDataSource.saveCalculationMethod(methodId);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to save calculation method'));
    }
  }

  @override
  Future<Either<Failure, LocationData>> getSavedLocation() async {
    try {
      final lat = await localDataSource.loadLatitude();
      final lng = await localDataSource.loadLongitude();
      return Right(LocationData(latitude: lat, longitude: lng));
    } catch (e) {
      return Left(DatabaseFailure('Failed to load saved location'));
    }
  }

  @override
  Future<Either<Failure, void>> saveLocation(LocationData location) async {
    try {
      await localDataSource.saveLatitude(location.latitude);
      await localDataSource.saveLongitude(location.longitude);

      // Sync to cloud if connected
      final connected = await networkInfo.isConnected;
      if (connected) {
        // Fire-and-forget cloud sync
        remoteDataSource.syncLocation(
          LocationModel(
            latitude: location.latitude,
            longitude: location.longitude,
            cityName: location.cityName,
            countryCode: location.countryCode,
          ),
        );
      }

      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to save location'));
    }
  }
}
