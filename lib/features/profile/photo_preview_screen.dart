import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/garden_store.dart';
import '../../data/repositories/auth_repository.dart';

/// Вибір фото профілю (FR-10) із набору готових зображень (HTTPS-посилання).
class PhotoPreviewScreen extends StatefulWidget {
  const PhotoPreviewScreen({super.key});

  /// Готові зображення. Можна замінити на будь-які свої HTTPS-посилання.
  static const List<String> presetUrls = [
    'https://i.pravatar.cc/300?img=5',
    'https://i.pravatar.cc/300?img=12',
    'https://i.pravatar.cc/300?img=32',
    'https://i.pravatar.cc/300?img=47',
    'https://i.pravatar.cc/300?img=49',
    'https://i.pravatar.cc/300?img=68',
  ];

  @override
  State<PhotoPreviewScreen> createState() => _PhotoPreviewScreenState();
}

class _PhotoPreviewScreenState extends State<PhotoPreviewScreen> {
  String? _selected;
  bool _isSaving = false;

  Future<void> _onConfirmPressed() async {
    if (_selected == null || _isSaving) return;
    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await authRepository.updatePhotoUrl(_selected);
      final store = GardenStore.instance;
      store.photoUrl = _selected;
      store.refresh();
      if (!mounted) return;
      // Повертаємося до першого екрана (це розділ «Профіль»).
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger.showSnackBar(
        const SnackBar(content: Text('Фото профілю оновлено')),
      );
    } on AuthException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _preview() {
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: _selected == null
          ? const Center(
              child: Text(
                'Оберіть зображення нижче',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                _selected!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const Center(child: CircularProgressIndicator()),
                errorBuilder: (context, error, stack) => const Center(
                  child: Text('Не вдалося завантажити зображення'),
                ),
              ),
            ),
    );
  }

  Widget _option(String url) {
    final isSelected = url == _selected;
    return GestureDetector(
      onTap: () => setState(() => _selected = url),
      child: Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 3 : 1,
          ),
        ),
        child: ClipOval(
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) =>
                const Icon(Icons.broken_image_outlined),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      children: [
        const PageHeader(title: 'Фото профілю'),
        _preview(),
        const SizedBox(height: 16),
        const Text(
          'Виберіть фото зі списку:',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final url in PhotoPreviewScreen.presetUrls) _option(url),
          ],
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          text: _isSaving ? 'Зберігаємо…' : 'Підтвердити й зберегти фото',
          onPressed: (_selected == null || _isSaving) ? null : _onConfirmPressed,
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