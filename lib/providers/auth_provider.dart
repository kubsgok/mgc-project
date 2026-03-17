import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// Signs in anonymously if not already signed in.
Future<User> ensureAnonymousAuth() async {
  final auth = FirebaseAuth.instance;
  if (auth.currentUser != null) return auth.currentUser!;
  final credential = await auth.signInAnonymously();
  return credential.user!;
}
