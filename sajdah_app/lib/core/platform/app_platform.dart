import 'package:flutter/foundation.dart';

bool get isWeb => kIsWeb;
bool get isMobile => !kIsWeb;
bool get isAndroid => !kIsWeb;
bool get isIOS => !kIsWeb;

/// Default coordinates used when location is unavailable (Makka).
class DefaultCoordinates {
  static const double latitude = 21.4225;
  static const double longitude = 39.8262;
}
