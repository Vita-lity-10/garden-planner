import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../data/garden_store.dart';
import 'photo_preview_screen.dart';

/// Фото профілю (FR-10, FR-11): вибрати нове або видалити поточне.
class PhotoScreen extends StatelessWidget {
  const PhotoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = GardenStore.instance;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return AppScaffold(
          currentTab: 4,
          children: [
            const PageHeader(title: 'Фото профілю'),
            AppImage(
              asset: store.hasPhoto ? AppAssets.portrait : '',
              height: 260,
              fallbackIcon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            MenuRow(
              icon: Icons.image_outlined,
              title: 'Вибрати фото',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PhotoPreviewScreen(),
                  ),
                );
              },
            ),
            if (store.hasPhoto)
              MenuRow(
                icon: Icons.delete_outline,
                title: 'Видалити поточне фото',
                subtitle: 'Буде встановлено стандартний аватар.',
                isDestructive: true,
                onTap: () {
                  store.hasPhoto = false;
                  store.refresh();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Фото видалено')),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
