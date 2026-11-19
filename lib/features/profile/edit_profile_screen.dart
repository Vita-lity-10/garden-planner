import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/garden_store.dart';

/// Редагування імені (FR-08). Пошта показується лише для перегляду.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _store = GardenStore.instance;
  late final TextEditingController _nameController =
      TextEditingController(text: _store.userName);
  late final TextEditingController _emailController =
      TextEditingController(text: _store.userEmail);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onSavePressed() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      _store.userName = name;
      _store.refresh();
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Профіль оновлено')));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentTab: 4,
      children: [
        const PageHeader(title: 'Редагувати профіль'),
        Align(
          alignment: Alignment.centerLeft,
          child: UserAvatar(hasPhoto: _store.hasPhoto, size: 70),
        ),
        const SizedBox(height: 14),
        const Text(
          'Оновіть ім’я, яке бачите у своєму садовому щоденнику.',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Ім’я *', controller: _nameController),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Електронна пошта',
          controller: _emailController,
          readOnly: true,
          suffixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted),
          helper: 'Пошта облікового запису · лише для перегляду.',
        ),
        const SizedBox(height: 20),
        PrimaryButton(text: 'Зберегти', onPressed: _onSavePressed),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Скасувати',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
