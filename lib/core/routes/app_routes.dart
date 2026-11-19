/// Назви маршрутів (екранів) в одному місці.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // П’ять розділів нижньої панелі навігації.
  static const String home = '/home';
  static const String plots = '/plots';
  static const String plants = '/plants';
  static const String tasks = '/tasks';
  static const String profile = '/profile';

  /// Порядок збігається з порядком кнопок нижньої панелі.
  static const List<String> tabs = [home, plots, plants, tasks, profile];
}
