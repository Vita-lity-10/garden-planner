import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/page_header.dart';
import '../../providers/profile_provider.dart';
import 'photo_preview_screen.dart';

/// Фото профілю (FR-10, FR-11): вибрати нове або видалити поточне.
class PhotoScreen extends StatelessWidget {
  const PhotoScreen({super.key});

  Future<void> _removePhoto(BuildContext context) async {
    final profile = context.read<ProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await profile.updatePhoto(null);
    messenger.showSnackBar(
      SnackBar(content: Text(ok ? 'Фото видалено' : (profile.error ?? 'Помилка'))),
    );
  }

  Widget _currentPhoto(String? url) {
    return Container(
      height: 260,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: url == null
          ? const Icon(Icons.person_outline, size: 80, color: AppColors.textMuted)
          : ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    const Icon(Icons.person_outline, size: 80),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profile, _) {
        return AppScaffold(
          children: [
            const PageHeader(title: 'Фото профілю'),
            _currentPhoto(profile.photoUrl),
            const SizedBox(height: 16),
            MenuRow(
              icon: Icons.image_outlined,
              title: 'Вибрати фото',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PhotoPreviewScreen()),
                );
              },
            ),
            if (profile.hasPhoto)
              MenuRow(
                icon: Icons.delete_outline,
                title: 'Видалити поточне фото',
                subtitle: 'Буде встановлено стандартний аватар.',
                isDestructive: true,
                onTap: () => _removePhoto(context),
              ),
          ],
        );
      },
    );
  }
}