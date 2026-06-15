import 'package:dartz/dartz.dart' show Either;

import '../entities/qibla_direction.dart';
import '../entities/location_data.dart';
import '../repositories/qibla_repository.dart';
import '../../core/errors/failures.dart';

class CalculateQibla {
  final QiblaRepository repository;

  CalculateQibla(this.repository);

  Either<Failure, QiblaDirection> call({
    required LocationData location,
    double? deviceAzimuth,
  }) {
    return repository.calculateQibla(
      location: location,
      deviceAzimuth: deviceAzimuth,
    );
  }
}
