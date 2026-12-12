import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation/tab_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_screen.dart';
import '../plants/plants_screen.dart';
import '../plots/plots_screen.dart';
import '../profile/profile_screen.dart';
import '../tasks/tasks_screen.dart';
import '../../core/widgets/app_bottom_bar.dart';


class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  
  final List<GlobalKey<NavigatorState>> _navigatorKeys =
      List.generate(5, (_) => GlobalKey<NavigatorState>());

  // Початкові екрани розділів
  static const List<Widget> _roots = [
    HomeScreen(),
    PlotsScreen(),
    PlantsScreen(),
    TasksScreen(),
    ProfileScreen(),
  ];

  
  void _onBackPressed() {
    final index = TabNavigation.currentIndex.value;
    final navigator = _navigatorKeys[index].currentState;

    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    } else if (index != AppTabs.home) {
      TabNavigation.goTo(AppTabs.home);
    } else {
      SystemNavigator.pop();
    }
  }

  void _onTabSelected(int index) {
    if (index == TabNavigation.currentIndex.value) {
      // Повторний дотик до активного розділу повертає на його початок.
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
    } else {
      TabNavigation.goTo(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onBackPressed();
      },
      child: Material(
        color: AppColors.background,
        child: ValueListenableBuilder<int>(
          valueListenable: TabNavigation.currentIndex,
          builder: (context, index, _) {
            return Column(
              children: [
                Expanded(
                  child: MediaQuery.removePadding(
                   context: context,
                   removeBottom: true,
                  // IndexedStack зберігає стан кожного розділу при перемиканні.
                   child: IndexedStack(
                    index: index,
                    children: [
                      for (var i = 0; i < _roots.length; i++)
                        HeroControllerScope.none(
                          child: Navigator(
                            key: _navigatorKeys[i],
                            onGenerateRoute: (settings) => MaterialPageRoute(
                              builder: (_) => _roots[i],
                              settings: settings,
                            ),
                          ),
                        ),
                    ],
                  ),
                  ),
                ),
                AppBottomBar(currentIndex: index, onTap: _onTabSelected),
              ],
            );
          },
        ),
      ),
    );
  }
}
