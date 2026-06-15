import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';

abstract class PrayerTimesLocalDataSource {
  Future<int> loadCalculationMethod();
  Future<void> saveCalculationMethod(int methodId);
  Future<double> loadLatitude();
  Future<void> saveLatitude(double lat);
  Future<double> loadLongitude();
  Future<void> saveLongitude(double lng);
}

class PrayerTimesLocalDataSourceImpl implements PrayerTimesLocalDataSource {
  final Box settingsBox;

  PrayerTimesLocalDataSourceImpl({required this.settingsBox});

  @override
  Future<int> loadCalculationMethod() async {
    return settingsBox.get('calc_method', defaultValue: 3) as int;
  }

  @override
  Future<void> saveCalculationMethod(int methodId) async {
    await settingsBox.put('calc_method', methodId);
  }

  @override
  Future<double> loadLatitude() async {
    return settingsBox.get('latitude', defaultValue: 21.4225) as double;
  }

  @override
  Future<void> saveLatitude(double lat) async {
    await settingsBox.put('latitude', lat);
  }

  @override
  Future<double> loadLongitude() async {
    return settingsBox.get('longitude', defaultValue: 39.8262) as double;
  }

  @override
  Future<void> saveLongitude(double lng) async {
    await settingsBox.put('longitude', lng);
  }
}
