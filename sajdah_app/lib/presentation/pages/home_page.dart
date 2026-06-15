import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/navigation/navigation_bloc.dart';
import 'prayer_dashboard_page.dart';
import 'quran_page.dart';
import 'qibla_page.dart';
import 'athkar_page.dart';
import 'more_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationBloc, NavigationState>(
      builder: (context, navState) {
        final pages = [
          const PrayerDashboardPage(),
          const QuranPage(),
          const QiblaPage(),
          const AthkarPage(),
          const MorePage(),
        ];

        return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: pages[navState.tabIndex],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: navState.tabIndex,
            onDestinationSelected: (index) {
              context
                  .read<NavigationBloc>()
                  .add(NavigateToTab(tab: AppTab.values[index]));
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.access_time_outlined),
                selectedIcon: Icon(Icons.access_time),
                label: 'Prayer',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Quran',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Qibla',
              ),
              NavigationDestination(
                icon: Icon(Icons.repeat_outlined),
                selectedIcon: Icon(Icons.repeat),
                label: 'Athkar',
              ),
              NavigationDestination(
                icon: Icon(Icons.more_horiz_outlined),
                selectedIcon: Icon(Icons.more_horiz),
                label: 'More',
              ),
            ],
          ),
        );
      },
    );
  }
}
