import 'package:flutter/material.dart';
import 'add_meal_screen.dart';
import 'analytics_screen.dart';
import 'calendar_screen.dart';
import 'home_dashboard_screen.dart';
import 'pattern_viewer_screen.dart';
import 'profile_settings_screen.dart';

/// Root shell hosting the five required bottom navigation tabs:
/// 1. Home  2. Add Meal  3. Patterns  4. Calendar  5. Analytics
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _setTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _openProfile() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const ProfileSettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeDashboardScreen(
        onNavigateToAddMeal: () => _setTab(1),
        onNavigateToPatterns: () => _setTab(2),
        onNavigateToAnalytics: () => _setTab(4),
        onOpenProfile: _openProfile,
      ),
      AddMealScreen(
        embeddedInTab: true,
        onSaved: () => _setTab(2),
      ),
      PatternViewerScreen(onOpenProfile: _openProfile),
      CalendarScreen(onOpenProfile: _openProfile),
      AnalyticsScreen(
        onAddMeal: () => _setTab(1),
        onOpenProfile: _openProfile,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _setTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Add Meal',
          ),
          NavigationDestination(
            icon: Icon(Icons.timeline_outlined),
            selectedIcon: Icon(Icons.timeline_rounded),
            label: 'Patterns',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }
}
