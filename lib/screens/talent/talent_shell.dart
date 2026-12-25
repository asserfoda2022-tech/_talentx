import 'package:flutter/material.dart';

import 'community_screen.dart';
import 'home_screen.dart';
import 'opportunities_screen.dart';
import 'paths_screen.dart';
import 'profile_screen.dart';
import '../../l10n/tr.dart';

class TalentShell extends StatefulWidget {
  const TalentShell({super.key});
  @override
  State<TalentShell> createState() => _TalentShellState();
}

class _TalentShellState extends State<TalentShell> {
  int _i = 0;

  void goTo(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onNavigate: goTo),
      const PathsScreen(),
      const OpportunitiesScreen(),
      const CommunityScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _i, children: pages)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                backgroundColor: const Color(0xFF1E2F5C),
                indicatorColor: Colors.white12,
                iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
                    color: s.contains(WidgetState.selected)
                        ? Colors.white
                        : Colors.white60)),
                labelTextStyle: WidgetStateProperty.all(
                    const TextStyle(color: Colors.white, fontSize: 11)),
              ),
              child: NavigationBar(
                height: 68,
                selectedIndex: _i,
                onDestinationSelected: goTo,
                destinations: [
                  NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: tr('الرئيسية', 'Home')),
                  NavigationDestination(
                      icon: Icon(Icons.route_outlined),
                      selectedIcon: Icon(Icons.route),
                      label: tr('مساري', 'My Path')),
                  NavigationDestination(
                      icon: Icon(Icons.emoji_events_outlined),
                      selectedIcon: Icon(Icons.emoji_events),
                      label: tr('الفرص', 'Opportunities')),
                  NavigationDestination(
                      icon: Icon(Icons.groups_outlined),
                      selectedIcon: Icon(Icons.groups),
                      label: tr('المجتمع', 'Community')),
                  NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: tr('ملفي', 'Profile')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
