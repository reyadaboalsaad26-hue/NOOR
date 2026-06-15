import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case 'refreshPrayerTimes':
      case 'prayerNotification':
      case 'silentModePrayer':
        break;
    }
    return Future.value(true);
  });
}

Future<void> initWorkManager() async {
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  await Workmanager().registerPeriodicTask(
    'prayerTimesRefresh',
    'refreshPrayerTimes',
    frequency: const Duration(hours: 1),
    constraints: Constraints(networkType: NetworkType.not_required),
  );
}
