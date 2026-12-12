import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/phone_frame.dart';
import 'data/garden_store.dart';
import 'data/local/settings_storage.dart';
import 'data/repositories/auth_repository.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/main/main_shell.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/profile_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  final storage = await SettingsStorage.create(); // локальне сховище

  // Відновлення сеансу Firebase.
  final user = authRepository.currentUser;
    if (user != null) GardenStore.instance.loadData();

  runApp(
    // Провайдери стоять ВИЩЕ за MaterialApp, щоб їх бачили всі екрани.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ChangeNotifierProvider(create: (_) => ProfileProvider(authRepository)..load(),
        ),
        // Singleton створений поза Provider, тому .value (Provider його не знищить).
        ChangeNotifierProvider.value(value: GardenStore.instance),
      ],
      child: GardenPlannerApp(
        startRoute: user != null ? AppRoutes.main : AppRoutes.login,
      ),
    ),
  );
}

class GardenPlannerApp extends StatelessWidget {
  const GardenPlannerApp({super.key, required this.startRoute});

  final String startRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Garden Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) => PhoneFrame(child: child!),
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
      ],
      initialRoute: startRoute,
      routes: {
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.register: (_) => const RegisterScreen(),
        AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
        AppRoutes.main: (_) => const MainShell(),
      },
    );
  }
}