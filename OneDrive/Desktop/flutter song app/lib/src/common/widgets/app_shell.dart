import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../features/player/presentation/mini_player.dart';
import '../../features/player/application/player_controller.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    _NavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    _NavDestination(
      label: 'Search',
      icon: Icons.search_outlined,
      selectedIcon: Icons.search,
    ),
    _NavDestination(
      label: 'Library',
      icon: Icons.library_music_outlined,
      selectedIcon: Icons.library_music,
    ),
    _NavDestination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nowPlaying = ref.watch(nowPlayingTrackProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1F1D2B),
              Color(0xFF13131A),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: navigationShell,
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (nowPlaying != null) const MiniPlayer(),
            BottomNavigationBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => _onTapDestination(index, context),
              items: _destinations
                  .map(
                    (item) => BottomNavigationBarItem(
                      icon: Icon(item.icon),
                      activeIcon: Icon(item.selectedIcon),
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _onTapDestination(int index, BuildContext context) {
    if (index == navigationShell.currentIndex) {
      navigationShell.goBranch(
        index,
        initialLocation: true,
      );
      return;
    }
    navigationShell.goBranch(index);
  }
}

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

