import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/garden_store.dart';

/// Екран входу (FR-02). Без перевірки: «Увійти» просто відкриває головний екран.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _onLoginPressed(BuildContext context) {
    GardenStore.instance.loadDemoData(); // заглушка замість запиту до сервера
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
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
        const AppTextField(
          label: 'Електронна пошта *',
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        const AppTextField(
          label: 'Пароль *',
          hint: 'Ваш пароль',
          isPassword: true,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          text: 'Увійти',
          onPressed: () => _onLoginPressed(context),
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
