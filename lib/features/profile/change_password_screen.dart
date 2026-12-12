import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/repositories/auth_repository.dart';

/// Заміна пароля (FR-09) через Firebase Auth.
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
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSavePressed() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await authRepository.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Пароль успішно змінено')),
      );
    } on AuthException catch (e) {
      if (e.requiresRecentLogin) {
        // Потрібен повторний вхід: виходимо й відправляємо на екран входу.
        await authRepository.signOut();
        if (!mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context, rootNavigator: true)
            .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        messenger.showSnackBar(SnackBar(content: Text(e.message)));
      } else if (mounted) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        if (_error != null) ...[
          const SizedBox(height: 14),
          InfoBanner(type: BannerType.error, message: _error!),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          text: _isLoading ? 'Зберігаємо…' : 'Зберегти пароль',
          onPressed: _isLoading ? null : _onSavePressed,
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