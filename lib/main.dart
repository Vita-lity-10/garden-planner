import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/phone_frame.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/home/home_screen.dart';
import 'features/plants/plants_screen.dart';
import 'features/plots/plots_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/tasks/tasks_screen.dart';

void main() {
  runApp(const GardenPlannerApp());
}

class GardenPlannerApp extends StatelessWidget {
  const GardenPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Garden Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // На комп’ютері або в браузері показуємо застосунок у «вікні телефона».
      builder: (context, child) => PhoneFrame(child: child!),
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.register: (_) => const RegisterScreen(),
        AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.plots: (_) => const PlotsScreen(),
        AppRoutes.plants: (_) => const PlantsScreen(),
        AppRoutes.tasks: (_) => const TasksScreen(),
        AppRoutes.profile: (_) => const ProfileScreen(),
      },
    );
  }
}
