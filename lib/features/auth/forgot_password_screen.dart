import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/info_banner.dart';
import '../../data/repositories/auth_repository.dart';


class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

  class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
    bool _isRequestSent = false;

    final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSendPressed() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await authRepository.sendPasswordReset(email: _emailController.text);
      if (mounted) setState(() => _isRequestSent = true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _bigIcon(IconData icon) {
    return Center(
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.textDark),
        ),
        child: Icon(icon, size: 36, color: AppColors.textDark),
      ),
    );
  }

  List<Widget> _buildForm() {
    return [
      _bigIcon(Icons.mail_outline),
      const SizedBox(height: 18),
      Center(
        child: Text(
          'Повернімо доступ',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Вкажіть електронну пошту. Ми надішлемо інструкцію для створення '
        'нового пароля, якщо для неї існує обліковий запис.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textMuted, fontSize: 14),
      ),
      const SizedBox(height: 28),
     Form(
        key: _formKey,
        child: AppTextField(
          label: 'Електронна пошта *',
          hint: 'name@example.com',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          validator: Validators.email,
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 14),
        InfoBanner(type: BannerType.error, message: _error!),
      ],
      const SizedBox(height: 16),
      PrimaryButton(
        text: _isLoading ? 'Надсилаємо…' : 'Надіслати інструкцію',
        onPressed: _isLoading ? null : _onSendPressed,
      ),
      const SizedBox(height: 12),
      SecondaryButton(
        text: 'Повернутися до входу',
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  List<Widget> _buildSentState() {
    return [
      _bigIcon(Icons.mark_email_read_outlined),
      const SizedBox(height: 18),
      Center(
        child: Text(
          'Запит прийнято',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Якщо для вказаної адреси є обліковий запис, ви отримаєте лист '
        'із посиланням для відновлення пароля.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textMuted, fontSize: 14),
      ),
      const SizedBox(height: 24),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Відкрийте лист і перейдіть за посиланням, щоб задати новий '
              'пароль. Посилання дійсне 1 годину.',
              style: TextStyle(fontSize: 14, color: AppColors.textDark),
            ),
            SizedBox(height: 10),
            Text(
              'Не бачите листа? Перевірте папку «Спам».',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      PrimaryButton(
        text: 'Повернутися до входу',
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      children: [
        PageHeader(title: _isRequestSent ? 'Перевірте пошту' : 'Забули пароль?'),
        ..._isRequestSent ? _buildSentState() : _buildForm(),
      ],
    );
  }
}
