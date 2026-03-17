import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dose_log_model.dart';
import 'auth_provider.dart';
import 'firestore_provider.dart';

final todayDoseLogsProvider = StreamProvider<List<DoseLogModel>>((ref) {
  final auth = ref.watch(authProvider);
  final firestore = ref.watch(firestoreServiceProvider);
  final today = DateTime.now();
  return auth.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return firestore.todayDoseLogsStream(user.uid, today);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});
