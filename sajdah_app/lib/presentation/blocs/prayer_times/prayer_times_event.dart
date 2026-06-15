import 'package:equatable/equatable.dart';

abstract class PrayerTimesEvent extends Equatable {
  const PrayerTimesEvent();

  @override
  List<Object?> get props => [];
}

class FetchPrayerTimes extends PrayerTimesEvent {
  final double latitude;
  final double longitude;
  final int calculationMethod;

  const FetchPrayerTimes({
    required this.latitude,
    required this.longitude,
    this.calculationMethod = 3,
  });

  @override
  List<Object> get props => [latitude, longitude, calculationMethod];
}

class UpdateCalculationMethod extends PrayerTimesEvent {
  final int methodId;

  const UpdateCalculationMethod({required this.methodId});

  @override
  List<Object> get props => [methodId];
}

class RefreshPrayerTimes extends PrayerTimesEvent {}
