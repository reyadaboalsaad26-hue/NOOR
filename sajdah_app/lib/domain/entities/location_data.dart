import 'package:equatable/equatable.dart';

class LocationData extends Equatable {
  final double latitude;
  final double longitude;
  final String? cityName;
  final String? countryCode;

  const LocationData({
    required this.latitude,
    required this.longitude,
    this.cityName,
    this.countryCode,
  });

  @override
  List<Object?> get props => [latitude, longitude, cityName, countryCode];
}
