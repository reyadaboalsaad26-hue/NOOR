import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as perm;

import '../errors/exceptions.dart';
import '../constants/app_constants.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final String? address;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    this.address,
  });
}

abstract class LocationHelper {
  Future<bool> hasPermission();
  Future<bool> requestPermission();
  Future<LocationResult> getCurrentLocation();
  LocationResult getDefaultLocation();
}

class LocationHelperImpl extends LocationHelper {
  @override
  Future<bool> hasPermission() async {
    final status = await perm.Permission.locationWhenInUse.status;
    return status.isGranted;
  }

  @override
  Future<bool> requestPermission() async {
    final status = await perm.Permission.locationWhenInUse.request();
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      await perm.openAppSettings();
      return false;
    }
    return false;
  }

  @override
  Future<LocationResult> getCurrentLocation() async {
    final hasPerm = await hasPermission();
    if (!hasPerm) {
      final granted = await requestPermission();
      if (!granted) {
        throw LocationException(
          'Location permission is required for accurate prayer times.',
          code: 'PERMISSION_DENIED',
        );
      }
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationException(
        'Location services are disabled. Please enable GPS.',
        code: 'GPS_DISABLED',
      );
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null) {
        return LocationResult(
          latitude: lastPos.latitude,
          longitude: lastPos.longitude,
        );
      }
      throw LocationException(
        'Unable to determine location. Using default coordinates.',
        code: 'LOCATION_FAILED',
      );
    }
  }

  @override
  LocationResult getDefaultLocation() {
    return const LocationResult(
      latitude: AppConstants.defaultLatitude,
      longitude: AppConstants.defaultLongitude,
    );
  }
}
