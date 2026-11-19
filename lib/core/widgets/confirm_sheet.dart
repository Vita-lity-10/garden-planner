import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'danger_button.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

/// Нижнє вікно підтвердження (видалення, вихід).
/// Повертає true, якщо користувач підтвердив дію.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String confirmText,
  String? intro, // текст перед рожевим блоком
  List<String> points = const [], // рядки в рожевому блоці
  bool showBullets = true,
  String? outro, // текст після блоку
  String? note, // дрібний сірий текст
  bool isDanger = true,
  IconData? confirmIcon,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(title, style: Theme.of(sheetContext).textTheme.titleLarge),
              if (intro != null) ...[
                const SizedBox(height: 12),
                Text(intro, style: const TextStyle(fontSize: 14)),
              ],
              if (points.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final point in points)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            showBullets ? '• $point' : point,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (outro != null) ...[
                const SizedBox(height: 14),
                Text(outro, style: const TextStyle(fontSize: 14)),
              ],
              if (note != null) ...[
                const SizedBox(height: 10),
                Text(
                  note,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (isDanger)
                DangerButton(
                  text: confirmText,
                  icon: confirmIcon,
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                )
              else
                PrimaryButton(
                  text: confirmText,
                  icon: confirmIcon,
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                ),
              const SizedBox(height: 12),
              SecondaryButton(
                text: 'Скасувати',
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
            ],
          ),
        ),
      );
    },
  );

  return result ?? false;
}
