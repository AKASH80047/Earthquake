import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:earthquake/core/theme/app_theme.dart';
import 'package:earthquake/providers/settings_provider.dart';

// Screens
import 'package:earthquake/features/dashboard/dashboard_screen.dart';
import 'package:earthquake/features/map/map_screen.dart';
import 'package:earthquake/features/history/history_screen.dart';
import 'package:earthquake/features/emergency/emergency_screen.dart';
import 'package:earthquake/features/profile/profile_screen.dart';

class MainNavigationWrapper extends ConsumerStatefulWidget {
  final int initialTab;
  const MainNavigationWrapper({super.key, this.initialTab = 0});

  @override
  ConsumerState<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends ConsumerState<MainNavigationWrapper> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  @override
  void didUpdateWidget(covariant MainNavigationWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      setState(() {
        _currentIndex = widget.initialTab;
      });
    }
  }

  final List<Widget> _screens = const [
    DashboardScreen(),
    MapScreen(),
    HistoryScreen(),
    EmergencyScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(settingsProvider).isDarkMode;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: isDark ? const Color(0xFF161B22) : Colors.white,
          indicatorColor: AppTheme.primaryColor.withOpacity(0.18),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 66,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: isDark ? Colors.white60 : Colors.black54),
              selectedIcon: const Icon(Icons.dashboard, color: AppTheme.primaryColor),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined, color: isDark ? Colors.white60 : Colors.black54),
              selectedIcon: const Icon(Icons.map, color: AppTheme.primaryColor),
              label: 'Live Map',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined, color: isDark ? Colors.white60 : Colors.black54),
              selectedIcon: const Icon(Icons.history, color: AppTheme.primaryColor),
              label: 'Timeline',
            ),
            NavigationDestination(
              icon: Icon(Icons.sos_outlined, color: isDark ? Colors.white60 : Colors.black54),
              selectedIcon: const Icon(Icons.sos, color: Colors.red),
              label: 'SOS',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: isDark ? Colors.white60 : Colors.black54),
              selectedIcon: const Icon(Icons.person, color: AppTheme.primaryColor),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
