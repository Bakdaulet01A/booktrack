import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/catalogue/explore_screen.dart';
import '../../features/library/library_model.dart';
import '../../features/library/my_library_screen.dart';
import '../../features/library/stats_model.dart';
import '../../features/library/statistics_screen.dart';
import '../../features/profile/profile_screen.dart';
import 'home_tabs.dart';

/// The four tabs. A bottom bar on phones, a rail from 600 px (F6).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _pages = [
    ExploreScreen(),
    MyLibraryScreen(),
    StatisticsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    context.read<HomeTabs>().addListener(_onTab);
  }

  /// Statistics are recomputed each time the tab is opened.
  void _onTab() {
    if (context.read<HomeTabs>().value == HomeTabs.statistics) {
      context.read<StatsModel>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<HomeTabs>().value;
    // select: only the reading count rebuilds the badge (R18).
    final reading = context.select<LibraryModel, int>((m) => m.readingCount);
    final destinations = _destinations(reading);
    return LayoutBuilder(
      builder: (context, constraints) {
        final body = IndexedStack(index: tab, children: _pages);
        if (constraints.maxWidth < 600) {
          return Scaffold(
            body: body,
            bottomNavigationBar: NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: context.read<HomeTabs>().select,
              destinations: destinations,
            ),
          );
        }
        return Scaffold(
          body: Row(
            children: [
              _Rail(tab: tab, destinations: destinations),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }

  static List<NavigationDestination> _destinations(int reading) => [
    const NavigationDestination(
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore),
      label: 'Explore',
    ),
    NavigationDestination(
      icon: Badge(
        isLabelVisible: reading > 0,
        label: Text('$reading'),
        child: const Icon(Icons.auto_stories_outlined),
      ),
      selectedIcon: const Icon(Icons.auto_stories),
      label: 'My Library',
    ),
    const NavigationDestination(
      icon: Icon(Icons.insights_outlined),
      selectedIcon: Icon(Icons.insights),
      label: 'Statistics',
    ),
    const NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profile',
    ),
  ];
}

class _Rail extends StatelessWidget {
  const _Rail({required this.tab, required this.destinations});

  final int tab;
  final List<NavigationDestination> destinations;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: tab,
      labelType: NavigationRailLabelType.all,
      onDestinationSelected: context.read<HomeTabs>().select,
      destinations: [
        for (final d in destinations)
          NavigationRailDestination(
            icon: d.icon,
            selectedIcon: d.selectedIcon,
            label: Text(d.label),
          ),
      ],
    );
  }
}
