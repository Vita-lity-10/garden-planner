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
import '../../providers/settings_provider.dart';
import '../../providers/profile_provider.dart';

/// Екран входу (FR-02): стан керується через AuthProvider.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _remember = false;

  @override
  void initState() {
    super.initState();
    // read() у initState дозволений: він не підписується на зміни.
    final settings = context.read<SettingsProvider>();
    _remember = settings.rememberEmail;
    _emailController.text = settings.lastEmail ?? '';
    context.read<AuthProvider>().resetError();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final settings = context.read<SettingsProvider>();

    final ok = await auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!ok || !mounted) return;
    
    context.read<ProfileProvider>().load();

    await settings.saveEmail(
      remember: _remember,
      email: _emailController.text.trim(),
    );
    TabNavigation.reset();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.main);
  }

  @override
  Widget build(BuildContext context) {
    // watch() підписує екран: при notifyListeners() build виконається знову.
    final auth = context.watch<AuthProvider>();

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
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Запам’ятати пошту'),
          value: _remember,
          onChanged: (v) => setState(() => _remember = v ?? false),
        ),
        if (auth.error != null) ...[
          const SizedBox(height: 6),
          InfoBanner(type: BannerType.error, message: auth.error!),
        ],
        const SizedBox(height: 14),
        PrimaryButton(
          text: auth.isLoading ? 'Зачекайте…' : 'Увійти',
          onPressed: auth.isLoading ? null : _onLoginPressed,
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