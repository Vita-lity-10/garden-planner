import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/garden_store.dart';

/// Попередній перегляд нового фото (FR-10).
/// Вибір файлу з пристрою поки що замінено прикладом із папки assets.
class PhotoPreviewScreen extends StatelessWidget {
  const PhotoPreviewScreen({super.key});

  void _onConfirmPressed(BuildContext context) {
    final store = GardenStore.instance;
    store.hasPhoto = true;
    store.refresh();

    final messenger = ScaffoldMessenger.of(context);
    // Повертаємося до першого екрана (це розділ «Профіль»).
    Navigator.of(context).popUntil((route) => route.isFirst);
    messenger.showSnackBar(
      const SnackBar(content: Text('Фото профілю оновлено')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = GardenStore.instance;

    return AppScaffold(
      currentTab: 4,
      children: [
        const PageHeader(title: 'Фото профілю'),
        const AppImage(
          asset: AppAssets.portrait,
          height: 260,
          fallbackIcon: Icons.person_outline,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            UserAvatar(hasPhoto: store.hasPhoto, size: 40),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Поточне фото ще не змінено. Скасування збереже його.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          text: 'Підтвердити й зберегти фото',
          onPressed: () => _onConfirmPressed(context),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Скасувати',
          onPressed: () => Navigator.of(context).pop(),
        ),
        const SizedBox(height: 8),
        MenuRow(
          icon: Icons.image_outlined,
          title: 'Вибрати інше фото',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Вибір фото з пристрою буде додано пізніше'),
              ),
            );
          },
        ),
      ],
    );
  }
}
