import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Круглий аватар користувача. Без фото показує стандартний значок.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, this.photoUrl, this.size = 80});

  final String? photoUrl;
  final double size;

  Widget _defaultAvatar() {
    return Container(
      color: AppColors.errorLight,
      child: Icon(Icons.person_outline, size: size * 0.5, color: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textDark),
      ),
      child: ClipOval(
        child: url != null
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _defaultAvatar(),
              )
            : _defaultAvatar(),
      ),
    );
  }
}