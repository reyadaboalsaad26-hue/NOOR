import 'package:equatable/equatable.dart';

class QiblaDirection extends Equatable {
  final double direction; // degrees from true north
  final double? deviceAzimuth; // current device heading
  final double? latitude;
  final double? longitude;

  const QiblaDirection({
    required this.direction,
    this.deviceAzimuth,
    this.latitude,
    this.longitude,
  });

  /// Angle difference between device heading and qibla
  double? get offset {
    if (deviceAzimuth == null) return null;
    double diff = (direction - deviceAzimuth!) % 360;
    if (diff > 180) diff -= 360;
    return diff;
  }

  bool get isAligned => offset != null && offset!.abs() <= 3;

  @override
  List<Object?> get props => [direction, deviceAzimuth];
}
