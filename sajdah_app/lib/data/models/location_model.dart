import '../../domain/entities/location_data.dart';

class LocationModel extends LocationData {
  const LocationModel({
    required super.latitude,
    required super.longitude,
    super.cityName,
    super.countryCode,
  });

  factory LocationModel.fromEntity(LocationData entity) {
    return LocationModel(
      latitude: entity.latitude,
      longitude: entity.longitude,
      cityName: entity.cityName,
      countryCode: entity.countryCode,
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'cityName': cityName,
        'countryCode': countryCode,
      };

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        cityName: json['cityName'] as String?,
        countryCode: json['countryCode'] as String?,
      );
}
