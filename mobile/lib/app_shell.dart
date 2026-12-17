import 'package:flutter/material.dart';
import 'features/communication/screens/communication_screen.dart';
import 'core/navigation/app_tab.dart';
import 'core/navigation/app_tab_bar.dart';
import 'features/daily_routines/daily_routines_screen.dart';
import 'features/Home/home_progress.dart';
import 'features/Home/home_screen.dart';
import 'features/games/data/games_plan_storage.dart';
import 'features/games/logic/games_settings.dart';
import 'features/games/screens/games_screen.dart';
import 'features/social_situations/screens/social_situations_screen.dart';
import 'features/home/child_dashboard_screen.dart';

/// The main frame of the app: the current section page and the tab bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppTab _selectedTab = AppTab.home;

  // One games plan for the Home card and the games section, so a change in
  // one shows in the other.
  final GamesSettings _games = GamesSettings(
    SharedPreferencesGamesPlanStorage(),
  );

  @override
  void initState() {
    super.initState();
    _games.load();
  }

  @override
  void dispose() {
    _games.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps every page alive, so a tab keeps its state.
      body: IndexedStack(
        index: _selectedTab.index,
        children: [for (final tab in AppTab.values) _pageFor(tab)],
      ),
      bottomNavigationBar: AppTabBar(
        selectedTab: _selectedTab,
        onTabSelected: _selectTab,
      ),
    );
  }

  void _selectTab(AppTab tab) {
    // The child may have played since the plan was read.
    if (tab == AppTab.home || tab == AppTab.play) _games.load();
    setState(() => _selectedTab = tab);
  }

  void _goHome() => _selectTab(AppTab.home);

  // توجيه الـ Tabs مع تمرير الـ onBack المطلوب لشاشة الألعاب
  Widget _pageFor(AppTab tab) {
    return switch (tab) {
      AppTab.home => HomeScreen(
        onSectionTap: (section) => _selectTab(switch (section) {
          HomeSection.communication => AppTab.communication,
          HomeSection.dailyRoutine => AppTab.routines,
          HomeSection.socialSituations => AppTab.socialSituations,
        }),
        gamesSettings: _games,
        onGamesTap: () => _selectTab(AppTab.play),
      ),
      AppTab.communication => CommunicationScreen(onBack: _goHome),
      AppTab.routines => DailyRoutinesScreen(onBack: _goHome),
      AppTab.socialSituations => SocialSituationsScreen(onBack: _goHome),

      // تمرير onBack: _goHome لشاشة الألعاب لحل المشكلة نهائياً
      AppTab.play => GamesScreen(onBack: _goHome, settings: _games),
    };
  }
}
