import 'package:flutter/foundation.dart';

import '../data/repositories/auth_repository.dart';

/// Базовий клас для провайдерів, які роблять асинхронні запити.
/// Зберігає стан запиту: завантаження, помилка, потреба повторного входу.
abstract class RequestNotifier extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _requiresRecentLogin = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get requiresRecentLogin => _requiresRecentLogin;

  /// Скидає помилку БЕЗ notifyListeners: викликається в initState екрана.
  void resetError() {
    _error = null;
    _requiresRecentLogin = false;
  }

  /// Виконує запит: вмикає завантаження, ловить AuthException, вимикає завантаження.
  /// Повертає true, якщо запит успішний.
  @protected
  Future<bool> run(Future<void> Function() action) async {
    if (_isLoading) return false; // захист від повторного надсилання
    _isLoading = true;
    _error = null;
    _requiresRecentLogin = false;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _requiresRecentLogin = e.requiresRecentLogin;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}