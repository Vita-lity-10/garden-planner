import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/garden_store.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'photo_screen.dart';
import '../../data/repositories/auth_repository.dart';

/// Профіль користувача (FR-07) із діями керування обліковим записом.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Вийти з облікового запису?',
      outro: 'Ваші дані залишаться в хмарі, і ви зможете увійти знову.',
      confirmText: 'Вийти',
      isDanger: false,
    );

    // Після await перевіряємо, що екран ще існує.
   if (confirmed && context.mounted) {
      await authRepository.signOut();
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true)
          .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final store = GardenStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return AppScaffold(
          children: [
            const PageHeader(title: 'Мій профіль'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  UserAvatar(hasPhoto: store.hasPhoto, size: 70),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.userName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          store.userEmail,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            MenuRow(
              icon: Icons.edit_outlined,
              title: 'Редагувати ім’я',
              onTap: () => _open(context, const EditProfileScreen()),
            ),
            MenuRow(
              icon: Icons.image_outlined,
              title: 'Змінити фото',
              onTap: () => _open(context, const PhotoScreen()),
            ),
            MenuRow(
              icon: Icons.lock_outline,
              title: 'Змінити пароль',
              onTap: () => _open(context, const ChangePasswordScreen()),
            ),
            MenuRow(
              icon: Icons.logout,
              title: 'Вийти з облікового запису',
              isDestructive: true,
              onTap: () => _logout(context),
            ),
          ],
        );
      },
    );
  }
}
