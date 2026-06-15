import 'dart:math';
import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/qibla_direction.dart';
import '../../domain/entities/location_data.dart';
import '../../domain/repositories/qibla_repository.dart';

class QiblaRepositoryImpl implements QiblaRepository {
  /// Qibla direction from Makka (Kaaba coordinates)
  static const double _kaabaLatitude = 21.4225;
  static const double _kaabaLongitude = 39.8262;

  @override
  Either<Failure, QiblaDirection> calculateQibla({
    required LocationData location,
    double? deviceAzimuth,
  }) {
    try {
      final double lat = location.latitude * pi / 180;
      final double lng = location.longitude * pi / 180;
      final double kaabaLat = _kaabaLatitude * pi / 180;
      final double kaabaLng = _kaabaLongitude * pi / 180;

      final double dLng = kaabaLng - lng;

      final double y = sin(dLng);
      final double x = cos(lat) * tan(kaabaLat) - sin(lat) * cos(dLng);

      double qiblaDeg = atan2(y, x) * 180 / pi;
      qiblaDeg = (qiblaDeg + 360) % 360;

      return Right(QiblaDirection(
        direction: qiblaDeg,
        deviceAzimuth: deviceAzimuth,
        latitude: location.latitude,
        longitude: location.longitude,
      ));
    } catch (e) {
      return Left(
        const LocationFailure('Failed to calculate Qibla direction'),
      );
    }
  }
}
