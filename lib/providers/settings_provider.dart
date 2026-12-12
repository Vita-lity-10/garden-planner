import 'package:flutter/foundation.dart';

import '../data/local/settings_storage.dart';

/// Налаштування застосунку, що зберігаються на пристрої (пункт 4).
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final SettingsStorage _storage;

  bool get rememberEmail => _storage.rememberEmail;
  String? get lastEmail => _storage.lastEmail;

  /// Запам'ятовує пошту (або очищає її, якщо remember == false).
  Future<void> saveEmail({required bool remember, required String email}) async {
    await _storage.setRememberEmail(remember);
    await _storage.setLastEmail(remember ? email : null);
    notifyListeners();
  }
}