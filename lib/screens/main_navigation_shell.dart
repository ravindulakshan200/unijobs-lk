import 'package:flutter/material.dart';
import '../services/profile_session.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../localization/app_localizations.dart';
import 'home_dashboard_screen.dart';
import 'saved_jobs_screen.dart';
import 'application_tracker_screen.dart';
import 'reminders_screen.dart';
import 'settings_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;
  const MainNavigationShell({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = ProfileSession.instance.selectedLanguage;

    final List<Widget> screens = [
      HomeDashboardScreen(selectedLanguage: language),
      SavedJobsScreen(selectedLanguage: language),
      ApplicationTrackerScreen(selectedLanguage: language),
      RemindersScreen(selectedLanguage: language),
      SettingsScreen(selectedLanguage: language),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: AppShadows.premium,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onItemTapped,
            backgroundColor: Colors.white,
            indicatorColor: AppColors.primaryPurple.withValues(alpha: 0.1),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            height: 72,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.dashboard_outlined),
                selectedIcon: const Icon(
                  Icons.dashboard_rounded,
                  color: AppColors.primaryPurple,
                ),
                label: AppLocalizations.getText('dashboard'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.bookmark_outline_rounded),
                selectedIcon: const Icon(
                  Icons.bookmark_rounded,
                  color: AppColors.primaryPurple,
                ),
                label: AppLocalizations.getText('saved_jobs'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.analytics_outlined),
                selectedIcon: const Icon(
                  Icons.analytics_rounded,
                  color: AppColors.primaryPurple,
                ),
                label: AppLocalizations.getText('app_tracker'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.notifications_none_rounded),
                selectedIcon: const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.primaryPurple,
                ),
                label: AppLocalizations.getText('reminders'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.more_horiz_rounded),
                selectedIcon: const Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.primaryPurple,
                ),
                label: AppLocalizations.getText('more'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
