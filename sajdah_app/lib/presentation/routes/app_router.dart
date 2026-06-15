import 'package:flutter/material.dart';

import '../pages/prayer_dashboard_page.dart';
import '../pages/quran_page.dart';
import '../pages/qibla_page.dart';
import '../pages/athkar_page.dart';
import '../pages/more_page.dart';

class AppRouter {
  static const String prayer = '/';
  static const String quran = '/quran';
  static const String qibla = '/qibla';
  static const String athkar = '/athkar';
  static const String more = '/more';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case prayer:
        return MaterialPageRoute(builder: (_) => const PrayerDashboardPage());
      case quran:
        return MaterialPageRoute(builder: (_) => const QuranPage());
      case qibla:
        return MaterialPageRoute(builder: (_) => const QiblaPage());
      case athkar:
        return MaterialPageRoute(builder: (_) => const AthkarPage());
      case more:
        return MaterialPageRoute(builder: (_) => const MorePage());
      default:
        return MaterialPageRoute(builder: (_) => const PrayerDashboardPage());
    }
  }
}
