import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/di_container.dart';
import 'presentation/blocs/navigation/navigation_bloc.dart';
import 'presentation/blocs/prayer_times/prayer_times_bloc.dart';
import 'presentation/pages/home_page.dart';

class SajdahApp extends StatelessWidget {
  final bool useDarkMode;

  const SajdahApp({super.key, this.useDarkMode = false});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationBloc()),
        BlocProvider(create: (_) => sl<PrayerTimesBloc>()),
      ],
      child: MaterialApp(
        title: 'Sajdah',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: useDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: const HomePage(),
      ),
    );
  }
}
