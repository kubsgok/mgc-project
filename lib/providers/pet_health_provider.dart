import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firestore_service.dart';
import '../services/health_calculator.dart';
import '../utils/constants.dart';
import 'firestore_provider.dart';

class PetHealthNotifier extends StateNotifier<double> {
  final FirestoreService _firestore;
  final String _uid;

  PetHealthNotifier(this._firestore, this._uid, double initialHealth)
      : super(initialHealth);

  /// Called on app open: compute and apply decay for missed doses.
  Future<void> applyDecayForMissedDoses(int missedCount) async {
    if (missedCount == 0) return;
    final newHealth = HealthCalculator.applyDecay(state, missedCount);
    state = newHealth;
    await _persistHealth();
  }

  /// Called when user checks off a dose.
  Future<void> onDoseTaken() async {
    state = HealthCalculator.onDoseTaken(state);
    await _persistHealth();
  }

  /// Overwrite health directly (e.g. when loading from Firestore on first launch).
  void setHealth(double health) {
    state = health.clamp(kHealthFloor, kHealthCap);
  }

  Future<void> _persistHealth() async {
    await _firestore.updateUser(_uid, {'petHealth': state});
  }
}

final petHealthProvider =
    StateNotifierProvider<PetHealthNotifier, double>((ref) {
  throw UnimplementedError(
      'petHealthProvider must be overridden with user context');
});

/// Family variant — keyed by (uid, initialHealth).
final petHealthNotifierProvider = StateNotifierProvider.family<
    PetHealthNotifier, double, ({String uid, double initialHealth})>(
  (ref, args) {
    final firestore = ref.watch(firestoreServiceProvider);
    return PetHealthNotifier(firestore, args.uid, args.initialHealth);
  },
);
