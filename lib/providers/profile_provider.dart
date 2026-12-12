import '../data/repositories/auth_repository.dart';
import 'request_notifier.dart';

/// Стан профілю користувача: завантаження й редагування (3.2).
class ProfileProvider extends RequestNotifier {
  ProfileProvider(this._repo);

  final AuthRepository _repo;

  String _name = '';
  String _email = '';
  String? _photoUrl;
  bool _showWelcome = false; // банер після реєстрації

  String get name => _name;
  String get email => _email;
  String? get photoUrl => _photoUrl;
  bool get showWelcome => _showWelcome;
  bool get hasPhoto => _photoUrl != null;

  /// Ім'я для привітання ОБЧИСЛЮЄТЬСЯ з імені, тому не може розсинхронізуватися.
  String get greetingName {
    final trimmed = _name.trim();
    return trimmed.isEmpty ? '' : trimmed.split(' ').first;
  }

  void _fillFromUser({required bool isNewAccount}) {
    final user = _repo.currentUser;
    if (user == null) {
      _clearFields();
      return;
    }
    final mail = user.email ?? '';
    final display = user.displayName?.trim() ?? '';
    _name = display.isNotEmpty ? display : mail.split('@').first;
    _email = mail;
    _photoUrl = user.photoURL;
    _showWelcome = isNewAccount;
  }

  void _clearFields() {
    _name = '';
    _email = '';
    _photoUrl = null;
    _showWelcome = false;
  }

  /// Завантаження профілю: спершу миттєво з кешу Firebase,
  /// потім оновлюємо з сервера (reload).
  Future<void> load({bool isNewAccount = false}) async {
    _fillFromUser(isNewAccount: isNewAccount);
    await run(() async {
      await _repo.reloadUser();
      _fillFromUser(isNewAccount: isNewAccount);
    });
  }

  Future<bool> updateName(String newName) {
    return run(() async {
      await _repo.updateName(newName);
      _name = newName.trim();
    });
  }

  /// url == null видаляє фото.
  Future<bool> updatePhoto(String? url) {
    return run(() async {
      await _repo.updatePhotoUrl(url);
      _photoUrl = url;
    });
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return run(() => _repo.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ));
  }

  /// Очищає профіль при виході з акаунта.
  void clear() {
    _clearFields();
    resetError();
    notifyListeners();
  }
}