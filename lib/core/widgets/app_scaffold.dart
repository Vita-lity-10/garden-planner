import 'package:flutter/material.dart';

import '../routes/app_routes.dart';

/// Каркас екрана: прокручуваний вміст + нижня панель навігації.
/// Якщо currentTab не вказано (екрани входу), панелі немає.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.children,
    this.currentTab,
  });

  final List<Widget> children;
  final int? currentTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: children,
        ),
      ),
      bottomNavigationBar: currentTab == null
          ? null
          : NavigationBar(
              selectedIndex: currentTab!,
              onDestinationSelected: (index) {
                // Перехід на корінь вибраного розділу.
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.tabs[index],
                  (route) => false,
                );
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Головна',
                ),
                NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view),
                  label: 'Ділянки',
                ),
                NavigationDestination(
                  icon: Icon(Icons.spa_outlined),
                  selectedIcon: Icon(Icons.spa),
                  label: 'Рослини',
                ),
                NavigationDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist),
                  label: 'Завдання',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Профіль',
                ),
              ],
            ),
    );
  }
}
