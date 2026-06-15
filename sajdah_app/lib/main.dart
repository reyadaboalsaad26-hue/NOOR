import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/utils/di_container.dart';
import 'core/platform/workmanager_init.dart';

// Firebase works on web too (uses firebase_core_web)
import 'package:firebase_core/firebase_core.dart' show Firebase;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Hive — works on all platforms
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.boxPrayerSettings);
  await Hive.openBox(AppConstants.boxQuranPages);
  await Hive.openBox(AppConstants.boxBookmarks);
  await Hive.openBox(AppConstants.boxUserPreferences);

  await initDependencies();

  // Firebase (optional — graceful fallback)
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
    } catch (_) {
      debugPrint('Firebase not configured — offline mode.');
    }
  }

  // WorkManager (native-only — no-op on web)
  await initWorkManager();

  runApp(const SajdahApp());
}
