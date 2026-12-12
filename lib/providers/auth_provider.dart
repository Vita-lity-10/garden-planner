import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/garden_store.dart';
import '../data/repositories/auth_repository.dart';
import '../data/user_sync.dart';
import 'request_notifier.dart';

/// Стан реєстрації, входу, виходу та відновлення пароля (3.1).
class AuthProvider extends RequestNotifier {
  AuthProvider(this._repo);

  final AuthRepository _repo;

  User? get user => _repo.currentUser;
  bool get isLoggedIn => _repo.currentUser != null;

  Future<bool> signIn({required String email, required String password}) {
    return run(() async {
      await _repo.signIn(email: email, password: password);
      await FirebaseAnalytics.instance.logLogin(loginMethod: 'email');
      applyUserToStore(_repo.currentUser!);
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return run(() async {
      await _repo.signUp(email: email, password: password, name: name);
      await FirebaseAnalytics.instance.logSignUp(signUpMethod: 'email');
      GardenStore.instance.startNewAccount(name.trim(), email.trim());
    });
  }

  Future<bool> sendPasswordReset({required String email}) {
    return run(() => _repo.sendPasswordReset(email: email));
  }

  Future<void> signOut() async {
    await _repo.signOut();
    notifyListeners();
  }
}