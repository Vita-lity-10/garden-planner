import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';


/// Екран реєстрації (FR-01): Form + AuthProvider.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AuthProvider>().resetError();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onRegisterPressed() async {
    if (!_formKey.currentState!.validate()) return;

    final ok = await context.read<AuthProvider>().signUp(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (!ok || !mounted) return;
    
    context.read<ProfileProvider>().load(isNewAccount: true);

    TabNavigation.reset();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Consumer перебудовує лише свій фрагмент (банер і кнопку), а не весь екран.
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
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: 'Ім’я *',
                hint: 'Ваше ім’я',
                controller: _nameController,
                validator: Validators.name,
              ),
              const SizedBox(height: 14),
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
                hint: 'Придумайте пароль',
                helper: 'Щонайменше 8 символів, літера та цифра.',
                controller: _passwordController,
                isPassword: true,
                validator: Validators.newPassword,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Підтвердьте пароль *',
                hint: 'Повторіть пароль',
                controller: _confirmController,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    Validators.confirmPassword(v, _passwordController.text),
              ),
            ],
          ),
        ),
        Consumer<AuthProvider>(
          builder: (context, auth, _) => Column(
            children: [
              if (auth.error != null) ...[
                const SizedBox(height: 14),
                InfoBanner(type: BannerType.error, message: auth.error!),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                text: auth.isLoading ? 'Зачекайте…' : 'Зареєструватися',
                onPressed: auth.isLoading ? null : _onRegisterPressed,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Вже є обліковий запис? Увійти',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}