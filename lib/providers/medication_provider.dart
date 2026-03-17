import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/medication_model.dart';
import 'auth_provider.dart';
import 'firestore_provider.dart';

final medicationsProvider = StreamProvider<List<MedicationModel>>((ref) {
  final auth = ref.watch(authProvider);
  final firestore = ref.watch(firestoreServiceProvider);
  return auth.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return firestore.medicationsStream(user.uid);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});
