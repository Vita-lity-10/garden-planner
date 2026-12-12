import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/user_avatar.dart';
import '../../providers/profile_provider.dart';

/// Редагування імені (FR-08). Пошта показується лише для перегляду.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    profile.resetError();
    _nameController = TextEditingController(text: profile.name);
    _emailController = TextEditingController(text: profile.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSavePressed() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final ok =
        await context.read<ProfileProvider>().updateName(_nameController.text);
    if (!ok || !mounted) return;

    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Профіль оновлено')));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();

    return AppScaffold(
      children: [
        const PageHeader(title: 'Редагувати профіль'),
        Align(
          alignment: Alignment.centerLeft,
          child: UserAvatar(photoUrl: profile.photoUrl, size: 70),
        ),
        const SizedBox(height: 14),
        const Text(
          'Оновіть ім’я, яке бачите у своєму садовому щоденнику.',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: AppTextField(
            label: 'Ім’я *',
            controller: _nameController,
            validator: Validators.name,
          ),
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Електронна пошта',
          controller: _emailController,
          readOnly: true,
          suffixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted),
          helper: 'Пошта облікового запису · лише для перегляду.',
        ),
        if (profile.error != null) ...[
          const SizedBox(height: 14),
          InfoBanner(type: BannerType.error, message: profile.error!),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          text: profile.isLoading ? 'Зберігаємо…' : 'Зберегти',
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