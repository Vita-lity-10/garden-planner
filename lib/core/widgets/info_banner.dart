import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum BannerType { success, error }

/// Кольорове повідомлення для користувача (успіх або помилка).
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.type = BannerType.success,
    this.onTap,
  });

  final String message;
  final BannerType type;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isError = type == BannerType.error;

    return Material(
      color: isError ? AppColors.errorLight : AppColors.greenLight,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                size: 20,
                color: isError ? AppColors.error : AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 14,
                    color: isError ? AppColors.error : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
