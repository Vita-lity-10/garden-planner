import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Допоміжний віджет для запуску на комп’ютері або в браузері.
/// На телефоні нічого не змінює, а на великому екрані показує застосунок
/// у вузькому «вікні телефона», щоб скриншоти виглядали як на Android.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const double _phoneWidth = 412;
  static const double _phoneHeight = 892;

  bool get _isPhone =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Widget build(BuildContext context) {
    if (_isPhone) return child;

    final media = MediaQuery.of(context);
    if (media.size.width <= _phoneWidth + 40) return child;

    final availableHeight = media.size.height - 32;
    final height =
        availableHeight < _phoneHeight ? availableHeight : _phoneHeight;
    final phoneSize = Size(_phoneWidth, height);

    return ColoredBox(
      color: const Color(0xFF1E1E1E),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: SizedBox(
            width: phoneSize.width,
            height: phoneSize.height,
            child: MediaQuery(
              data: media.copyWith(size: phoneSize),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
