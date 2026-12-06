import 'package:flutter/material.dart';
import 'package:kanban/features/activities/domain/activity_repository.dart';
import 'package:kanban/features/profile/presentation/pages/profile_page.dart';
import 'package:kanban/features/project/presentation/pages/kanban_board_page.dart';
import 'package:kanban/features/project/presentation/pages/project_page.dart';
import 'package:provider/provider.dart';

import '../../features/home/presentation/pages/home_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _onDestinationSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final activityRepository = context.read<ActivityRepository>();
    final tabs = [
      HomePage(onOpenProject: () => _onDestinationSelected(1)),
      ProjectPage(repository: activityRepository),
      KanbanBoardPage(
        repository: activityRepository,
        isSelected: _selectedIndex == 2,
      ),
      const ProfilePage(),
    ];

    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _onDestinationSelected(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: tabs),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onDestinationSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Projeto',
            ),
            NavigationDestination(
              icon: Icon(Icons.view_kanban_outlined),
              selectedIcon: Icon(Icons.view_kanban),
              label: 'Quadro',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
