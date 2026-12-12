import 'package:flutter/foundation.dart';

class AppTabs {
  AppTabs._();

  static const int home = 0;
  static const int plots = 1;
  static const int plants = 2;
  static const int tasks = 3;
  static const int profile = 4;
}


class TabNavigation {
  TabNavigation._();

  static final ValueNotifier<int> currentIndex = ValueNotifier<int>(AppTabs.home);

  static void goTo(int index) => currentIndex.value = index;

  static void reset() => currentIndex.value = AppTabs.home;
}
