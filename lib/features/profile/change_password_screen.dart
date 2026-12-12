import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';

/// Заміна пароля (FR-09): стан керується через ProfileProvider.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ProfileProvider>().resetError();
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSavePressed() async {
    if (!_formKey.currentState!.validate()) return;

    final profile = context.read<ProfileProvider>();
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final ok = await profile.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );
    if (!mounted) return;

    if (ok) {
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Пароль успішно змінено')),
      );
      return;
    }

    if (profile.requiresRecentLogin) {
      // Потрібен повторний вхід: виходимо й відправляємо на екран входу.
      final message = profile.error ?? 'Для цієї дії потрібно увійти повторно';
      await auth.signOut();
      profile.clear();
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true)
          .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();

    return AppScaffold(
      children: [
        const PageHeader(title: 'Змінити пароль'),
        const Text(
          'Спершу підтвердьте поточний пароль облікового запису.',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: 'Поточний пароль *',
                hint: 'Ваш поточний пароль',
                controller: _currentController,
                isPassword: true,
                validator: (v) =>
                    Validators.required(v, message: 'Введіть поточний пароль'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Новий пароль *',
                hint: 'Придумайте новий пароль',
                helper: 'Щонайменше 8 символів, літера та цифра.',
                controller: _newController,
                isPassword: true,
                validator: (v) {
                  final base = Validators.newPassword(v);
                  if (base != null) return base;
                  if (v == _currentController.text) {
                    return 'Новий пароль має відрізнятися від поточного';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Підтвердьте новий пароль *',
                hint: 'Повторіть новий пароль',
                controller: _confirmController,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    Validators.confirmPassword(v, _newController.text),
              ),
            ],
          ),
        ),
        if (profile.error != null) ...[
          const SizedBox(height: 14),
          InfoBanner(type: BannerType.error, message: profile.error!),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          text: profile.isLoading ? 'Зберігаємо…' : 'Зберегти пароль',
          onPressed: profile.isLoading ? null : _onSavePressed,
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Скасувати',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}