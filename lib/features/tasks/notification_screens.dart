import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/detail_card.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../data/garden_store.dart';
import 'package:provider/provider.dart';

/// Запит дозволу на сповіщення (FR-35). Повертає true, якщо користувач дозволив.
/// Це заглушка: справжній системний запит буде додано разом із сповіщеннями.
Future<bool> askNotificationPermission(BuildContext context) async {
  final allowed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      icon: const Icon(Icons.notifications_none, color: AppColors.error),
      title: const Text(
        '«Garden Planner» хоче надсилати вам сповіщення',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18),
      ),
      content: const Text(
        'Сповіщення нагадають про заплановані садові роботи.',
        textAlign: TextAlign.center,
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Не зараз'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Дозволити'),
        ),
      ],
    ),
  );
  return allowed ?? false;
}

/// Екран «Сповіщення вимкнено» (E1 з FR-35).
/// Повертає true, якщо користувач вибрав «Зберегти без нагадування».
class NotificationDeniedScreen extends StatelessWidget {
  const NotificationDeniedScreen({
    super.key,
    required this.taskTitle,
    required this.taskDate,
    required this.placeText,
  });

  final String taskTitle;
  final DateTime taskDate;
  final String placeText; // «Овочева грядка · Томат Черрі»

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      children: [
        const PageHeader(title: 'Сповіщення вимкнено'),
        const InfoBanner(
          type: BannerType.error,
          message: 'Дозвіл на сповіщення відхилено. Нагадування не заплановано.',
        ),
        const SizedBox(height: 16),
        DetailCard(
          children: [
            Text(
              taskTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              '${Fmt.shortDate(taskDate)} · $placeText',
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.notifications_none, color: AppColors.textDark),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Нагадування недоступне', style: TextStyle(fontSize: 15)),
            ),
            Switch(value: false, onChanged: null),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Дозвольте сповіщення в налаштуваннях Android: Garden Planner → '
          'Сповіщення → Дозволити сповіщення.',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 16),
        SecondaryButton(
          text: 'Відкрити налаштування',
          onPressed: () {
            // Імітація: ніби користувач увімкнув сповіщення в налаштуваннях.
            context.read<GardenStore>().notificationsAllowed = true;
            final messenger = ScaffoldMessenger.of(context);
            Navigator.of(context).pop(false);
            messenger.showSnackBar(
              const SnackBar(
                content: Text('Імітація: дозвіл увімкнено. Збережіть завдання ще раз.'),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        const Text(
          'Або збережіть завдання зараз без нагадування. '
          'Воно залишиться у списку робіт.',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          text: 'Зберегти без нагадування',
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          text: 'Скасувати',
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
