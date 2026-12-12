import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../providers/profile_provider.dart';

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

  @override
  void initState() {
    super.initState();
    context.read<ProfileProvider>().resetError();
  }

  Future<void> _onConfirmPressed() async {
    if (_selected == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await context.read<ProfileProvider>().updatePhoto(_selected);
    if (!ok || !mounted) return;

    // Повертаємося до першого екрана (це розділ «Профіль»).
    Navigator.of(context).popUntil((route) => route.isFirst);
    messenger.showSnackBar(
      const SnackBar(content: Text('Фото профілю оновлено')),
    );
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
    final profile = context.watch<ProfileProvider>();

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
        if (profile.error != null) ...[
          const SizedBox(height: 14),
          InfoBanner(type: BannerType.error, message: profile.error!),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          text: profile.isLoading ? 'Зберігаємо…' : 'Підтвердити й зберегти фото',
          onPressed: (_selected == null || profile.isLoading)
              ? null
              : _onConfirmPressed,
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