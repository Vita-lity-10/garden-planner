import 'package:firebase_auth/firebase_auth.dart';

/// Помилка з уже готовим повідомленням для користувача.
class AuthException implements Exception {
  final String message;
  final bool requiresRecentLogin;
  const AuthException(this.message, {this.requiresRecentLogin = false});

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Потік стану входу: User? (null = не увійшов). Саме він відновлює сеанс.
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (name != null && name.trim().isNotEmpty) {
        await cred.user?.updateDisplayName(name.trim());
        await cred.user?.reload();
      }
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset({required String email}) async {
  try {
    await _auth.sendPasswordResetEmail(email: email.trim());
  } on FirebaseAuthException catch (e) {
    if (e.code == 'user-not-found') return; // не розкриваємо, чи є такий акаунт
    throw _mapError(e);
  }
}

  Future<void> changePassword({
  required String currentPassword,
  required String newPassword,
}) async {
  final user = _auth.currentUser;
  if (user == null || user.email == null) {
    throw const AuthException('Сеанс завершено. Увійдіть знову',
        requiresRecentLogin: true);
  }
  try {
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  } on FirebaseAuthException catch (e) {
    if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
      throw const AuthException('Поточний пароль невірний');
    }
    throw _mapError(e);
  }
}

   Future<void> updatePhotoUrl(String? url) async {
    try {
      await _auth.currentUser?.updatePhotoURL(url);
      await _auth.currentUser?.reload();
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> updateName(String name) async {
  try {
    await _auth.currentUser?.updateDisplayName(name.trim());
  } on FirebaseAuthException catch (e) {
    throw _mapError(e);
  }
}



  Future<void> reloadUser() async {
    try {
      await _auth.currentUser?.reload();
    } on FirebaseAuthException catch (e) {
      throw _mapError(e);
    }
  }

  AuthException _mapError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return const AuthException('Некоректна адреса електронної пошти');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthException('Невірна пошта або пароль');
      case 'email-already-in-use':
        return const AuthException('Акаунт з такою поштою вже існує');
      case 'weak-password':
        return const AuthException('Пароль занадто слабкий (мінімум 6 символів)');
      case 'user-disabled':
        return const AuthException('Цей акаунт заблоковано');
      case 'too-many-requests':
        return const AuthException('Забагато спроб. Спробуйте пізніше');
      case 'network-request-failed':
        return const AuthException('Немає з’єднання з інтернетом');
      case 'requires-recent-login':
        return const AuthException(
          'Для цієї дії потрібно увійти повторно',
          requiresRecentLogin: true,
        );
      default:
        return AuthException('Помилка: ${e.message ?? e.code}');
    }
  }
}


final authRepository = AuthRepository();