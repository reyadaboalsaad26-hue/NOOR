import 'dart:html' as html;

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
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> requestPermission() async {
    try {
      final pos = await _getBrowserPosition();
      return pos != null;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<LocationResult> getCurrentLocation() async {
    try {
      final pos = await _getBrowserPosition();
      if (pos != null) return pos;
    } catch (_) {}
    return getDefaultLocation();
  }

  Future<LocationResult?> _getBrowserPosition() async {
    try {
      final geo = html.window.navigator.geolocation;
      if (geo == null) return null;
      final pos = await geo.getCurrentPosition();
      return LocationResult(
        latitude: pos.coords.latitude,
        longitude: pos.coords.longitude,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  LocationResult getDefaultLocation() {
    return const LocationResult(
      latitude: 21.4225,
      longitude: 39.8262,
    );
  }
}
