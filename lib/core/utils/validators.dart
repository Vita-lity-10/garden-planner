/// Правила перевірки полів для Form (використовуються у validator).
class Validators {
  static final _emailRegExp = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _letterRegExp = RegExp(r'\p{L}', unicode: true);
  static final _digitRegExp = RegExp(r'\d');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Вкажіть ім’я';
    if (v.length < 2) return 'Ім’я має містити щонайменше 2 символи';
    if (v.length > 50) return 'Ім’я занадто довге (максимум 50 символів)';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Вкажіть електронну пошту';
    if (!_emailRegExp.hasMatch(v)) return 'Некоректний формат пошти';
    return null;
  }

  /// Для входу достатньо, щоб поле не було порожнім.
  static String? required(String? value, {String message = 'Заповніть поле'}) {
    if (value == null || value.isEmpty) return message;
    return null;
  }

  /// Для реєстрації та нового пароля: 8+ символів, літера та цифра.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Придумайте пароль';
    if (v.length < 8) return 'Щонайменше 8 символів';
    if (!_letterRegExp.hasMatch(v)) return 'Додайте хоча б одну літеру';
    if (!_digitRegExp.hasMatch(v)) return 'Додайте хоча б одну цифру';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Повторіть пароль';
    if (value != original) return 'Паролі не збігаються';
    return null;
  }
}