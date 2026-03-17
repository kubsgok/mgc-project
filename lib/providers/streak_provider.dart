import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_provider.dart';

final streakProvider = Provider<int>((ref) {
  final userAsync = ref.watch(userProvider);
  return userAsync.when(
    data: (user) => user?.currentStreak ?? 0,
    loading: () => 0,
    error: (_, __) => 0,
  );
});
