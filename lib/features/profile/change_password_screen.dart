import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';

/// Заміна пароля (FR-09). Поля не перевіряються, пароль нікуди не зберігається.
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  void _onSavePressed(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Пароль успішно змінено')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentTab: 4,
      children: [
        const PageHeader(title: 'Змінити пароль'),
        const Text(
          'Спершу підтвердьте поточний пароль облікового запису.',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        const AppTextField(
          label: 'Поточний пароль *',
          hint: 'Ваш поточний пароль',
          isPassword: true,
        ),
        const SizedBox(height: 14),
        const AppTextField(
          label: 'Новий пароль *',
          hint: 'Придумайте новий пароль',
          helper: 'Щонайменше 8 символів, літера та цифра.',
          isPassword: true,
        ),
        const SizedBox(height: 14),
        const AppTextField(
          label: 'Підтвердьте новий пароль *',
          hint: 'Повторіть новий пароль',
          isPassword: true,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          text: 'Зберегти пароль',
          onPressed: () => _onSavePressed(context),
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
