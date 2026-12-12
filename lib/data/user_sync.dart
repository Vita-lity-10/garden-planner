import 'package:firebase_auth/firebase_auth.dart';

import 'garden_store.dart';

/// Підставляє дані поточного користувача Firebase у GardenStore.
void applyUserToStore(User user) {
  final store = GardenStore.instance;
  final email = user.email ?? '';
  final displayName = user.displayName?.trim() ?? '';
  final name = displayName.isNotEmpty ? displayName : email.split('@').first;

  store.loadDemoData(); // дані ділянок поки що демонстраційні (до Firestore)
  store.userName = name;
  store.greetingName = name.split(' ').first;
  store.userEmail = email;
  store.photoUrl = user.photoURL;
  store.refresh();
}