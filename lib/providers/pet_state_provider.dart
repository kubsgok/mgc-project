import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pet_state.dart';
import '../services/health_calculator.dart';
import 'user_provider.dart';

final petStateProvider = Provider<PetState>((ref) {
  final userAsync = ref.watch(userProvider);
  return userAsync.when(
    data: (user) => HealthCalculator.deriveState(user?.petHealth ?? 80),
    loading: () => PetState.happy,
    error: (_, __) => PetState.happy,
  );
});
