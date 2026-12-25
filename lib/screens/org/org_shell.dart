import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'applications_screen.dart';
import 'my_opportunities_screen.dart';
import 'talent_search_screen.dart';
import '../../l10n/tr.dart';

/// Dashboard for trainers, schools and organizations.
class OrgShell extends StatefulWidget {
  const OrgShell({super.key});
  @override
  State<OrgShell> createState() => _OrgShellState();
}

class _OrgShellState extends State<OrgShell> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final u = app.user!;
    final pages = const [
      MyOpportunitiesScreen(),
      ApplicationsScreen(),
      TalentSearchScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(td(u.displayName)),
        actions: [
          IconButton(
            tooltip: tr('تسجيل الخروج', 'Log out'),
            icon: const Icon(Icons.logout),
            onPressed: () => app.logout(),
          ),
        ],
      ),
      body: Column(children: [
        if (!u.verified)
          Padding(
            padding: EdgeInsets.all(12),
            child: RoleBanner(
              text: tr(
                  'حسابك قيد المراجعة من الإدارة. لا يمكنك نشر الفرص أو عرض ملفات المواهب حتى يتم التحقق.',
                  'Your account is under review. You cannot publish opportunities or view talent profiles until it is verified.'),
              color: Colors.orange,
              icon: Icons.hourglass_top,
            ),
          ),
        Expanded(child: IndexedStack(index: _i, children: pages)),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (i) => setState(() => _i = i),
        destinations: [
          NavigationDestination(
              icon: Icon(Icons.campaign_outlined),
              selectedIcon: Icon(Icons.campaign),
              label: tr('فرصي', 'My posts')),
          NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: tr('التقديمات', 'Applications')),
          NavigationDestination(
              icon: Icon(Icons.search),
              selectedIcon: Icon(Icons.manage_search),
              label: tr('المواهب', 'Talents')),
        ],
      ),
    );
  }
}
