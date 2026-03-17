import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';
import 'firestore_provider.dart';

final userProvider = StreamProvider<UserModel?>((ref) {
  final auth = ref.watch(authProvider);
  final firestore = ref.watch(firestoreServiceProvider);
  return auth.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return firestore.userStream(user.uid);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});
