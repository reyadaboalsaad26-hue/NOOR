import 'package:dartz/dartz.dart' show Either;

import '../entities/qibla_direction.dart';
import '../entities/location_data.dart';
import '../../core/errors/failures.dart';

abstract class QiblaRepository {
  Either<Failure, QiblaDirection> calculateQibla({
    required LocationData location,
    double? deviceAzimuth,
  });
}
