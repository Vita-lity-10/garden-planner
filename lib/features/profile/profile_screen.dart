import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/user_avatar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'photo_screen.dart';

/// Профіль користувача (FR-07): дані беремо з ProfileProvider.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final profile = context.read<ProfileProvider>();

    final confirmed = await showConfirmSheet(
      context,
      title: 'Вийти з облікового запису?',
      outro: 'Ваші дані залишаться в хмарі, і ви зможете увійти знову.',
      confirmText: 'Вийти',
      isDanger: false,
    );

    if (confirmed && context.mounted) {
      await auth.signOut();
      profile.clear();
      if (!context.mounted) return;
      // Екран входу лежить у кореневому Navigator, а не в навігаторі розділу.
      Navigator.of(context, rootNavigator: true)
          .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        return AppScaffold(
          children: [
            const PageHeader(title: 'Мій профіль'),
            if (profile.isLoading) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
            ],
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  UserAvatar(photoUrl: profile.photoUrl, size: 70),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.email,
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