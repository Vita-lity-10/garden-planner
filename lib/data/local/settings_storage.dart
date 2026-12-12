import 'package:shared_preferences/shared_preferences.dart';

/// Збереження налаштувань на пристрої (пара «ключ-значення»).
/// Токен доступу тут НЕ зберігаємо: це робить сам Firebase.
class SettingsStorage {
  SettingsStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _kRememberEmail = 'remember_email';
  static const _kLastEmail = 'last_email';

  static Future<SettingsStorage> create() async {
    return SettingsStorage(await SharedPreferences.getInstance());
  }

  bool get rememberEmail => _prefs.getBool(_kRememberEmail) ?? false;
  String? get lastEmail => _prefs.getString(_kLastEmail);

  Future<void> setRememberEmail(bool value) =>
      _prefs.setBool(_kRememberEmail, value);

  Future<void> setLastEmail(String? email) {
    return email == null
        ? _prefs.remove(_kLastEmail)
        : _prefs.setString(_kLastEmail, email);
  }
}