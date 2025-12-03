import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/challenges_tab.dart';
import 'tabs/achievements_tab.dart';
import 'tabs/ranking_tab.dart';
import 'settings_screen.dart';
import 'package:ekolia/l10n/app_localizations.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;
  final _tabs = const [
    DashboardTab(),
    ChallengesTab(),
    AchievementsTab(),
    RankingTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final s = AppLocalizations.of(context);
    String titleText;
    if (user != null) {
      final name = user.isGuest ? (s?.guest ?? 'Invitado') : (user.firstName.isNotEmpty ? user.firstName : user.email);
      titleText = s?.helloUser(name) ?? '¡Hola $name!';
    } else {
      titleText = s?.appTitle ?? 'Ekolia';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(child: Text(s?.appTitle ?? 'Ekolia')),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(s?.settings ?? 'Ajustes'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              },
            )
          ],
        ),
      ),
      body: _tabs[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.dashboard_outlined), label: s?.dashboard ?? 'Dashboard'),
          NavigationDestination(icon: const Icon(Icons.flag_outlined), label: s?.challenges ?? 'Retos'),
          NavigationDestination(icon: const Icon(Icons.emoji_events_outlined), label: s?.achievements ?? 'Logros'),
          NavigationDestination(icon: const Icon(Icons.leaderboard_outlined), label: s?.ranking ?? 'Ranking'),
        ],
      ),
    );
  }
}
