import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import '../../core/constants/app_assets.dart';
import '../../core/navigation/tab_navigation.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/user_sync.dart';


/// Екран входу (FR-02): вхід через Firebase Auth (email + пароль).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    if (_isLoading) return; // захист від повторного натискання
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await authRepository.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      await FirebaseAnalytics.instance.logLogin(loginMethod: 'email');
      applyUserToStore(authRepository.currentUser!);
      TabNavigation.reset();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.main);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      children: [
        const PageHeader(title: 'Раді бачити вас знову'),
        const AppImage(
          asset: AppAssets.gardenLogin,
          height: 170,
          fallbackIcon: Icons.yard_outlined,
        ),
        const SizedBox(height: 16),
        const Text(
          'Увійдіть, щоб повернутися до свого саду та запланованих робіт.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: 'Електронна пошта *',
                hint: 'name@example.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Пароль *',
                hint: 'Ваш пароль',
                controller: _passwordController,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    Validators.required(v, message: 'Введіть пароль'),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          InfoBanner(type: BannerType.error, message: _error!),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          text: _isLoading ? 'Зачекайте…' : 'Увійти',
          onPressed: _isLoading ? null : _onLoginPressed,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Забули пароль?',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Ще немає облікового запису?',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          text: 'Зареєструватися',
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.register),
        ),
      ],
    );
  }
}