import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter/foundation.dart';

import '../network/network_info.dart';
import '../utils/location_helper.dart';
import '../../data/datasources/local/prayer_times_local_datasource.dart';
import '../../data/datasources/remote/firebase_datasource.dart';
import '../../data/repositories/prayer_times_repository_impl.dart';
import '../../data/repositories/qibla_repository_impl.dart';
import '../../domain/repositories/prayer_times_repository.dart';
import '../../domain/repositories/qibla_repository.dart';
import '../../domain/usecases/get_prayer_times.dart';
import '../../domain/usecases/calculate_qibla.dart';
import '../../presentation/blocs/prayer_times/prayer_times_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // -----------------------------------------------------------------
  // Core
  // -----------------------------------------------------------------
  sl.registerLazySingleton<LocationHelper>(() => LocationHelperImpl());
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: Connectivity()),
  );

  // -----------------------------------------------------------------
  // Data Sources
  // -----------------------------------------------------------------
  sl.registerLazySingleton<PrayerTimesLocalDataSource>(
    () => PrayerTimesLocalDataSourceImpl(
      settingsBox: Hive.box('prayer_settings'),
    ),
  );
  sl.registerLazySingleton<FirebaseDataSource>(
    () => FirebaseDataSourceImpl(),
  );

  // -----------------------------------------------------------------
  // Repositories
  // -----------------------------------------------------------------
  sl.registerLazySingleton<PrayerTimesRepository>(
    () => PrayerTimesRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<QiblaRepository>(
    () => QiblaRepositoryImpl(),
  );

  // -----------------------------------------------------------------
  // Use Cases
  // -----------------------------------------------------------------
  sl.registerLazySingleton(() => GetPrayerTimes(sl()));
  sl.registerLazySingleton(() => CalculateQibla(sl()));

  // -----------------------------------------------------------------
  // BLoCs
  // -----------------------------------------------------------------
  sl.registerFactory(
    () => PrayerTimesBloc(
      getPrayerTimes: sl(),
      locationHelper: sl(),
    ),
  );
}
