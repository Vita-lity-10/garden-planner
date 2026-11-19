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

/// Екран реєстрації (FR-01). Без перевірки полів.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onRegisterPressed() {
    // Заглушка: створюємо порожній обліковий запис і відкриваємо головний екран.
    GardenStore.instance.startNewAccount(
      _nameController.text,
      _emailController.text,
    );
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      children: [
        const PageHeader(title: 'Ваш сад починається тут'),
        const AppImage(
          asset: AppAssets.gardenRegister,
          height: 112,
          fallbackIcon: Icons.yard_outlined,
        ),
        const SizedBox(height: 16),
        const Text(
          'Створіть обліковий запис, щоб планувати роботи у власному саду.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
        const SizedBox(height: 18),
        AppTextField(
          label: 'Ім’я *',
          hint: 'Ваше ім’я',
          controller: _nameController,
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Електронна пошта *',
          hint: 'name@example.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        const AppTextField(
          label: 'Пароль *',
          hint: 'Придумайте пароль',
          helper: 'Щонайменше 8 символів, літера та цифра.',
          isPassword: true,
        ),
        const SizedBox(height: 14),
        const AppTextField(
          label: 'Підтвердьте пароль *',
          hint: 'Повторіть пароль',
          isPassword: true,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 20),
        PrimaryButton(text: 'Зареєструватися', onPressed: _onRegisterPressed),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Вже є обліковий запис? Увійти',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
