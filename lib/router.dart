import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/add_medications_screen.dart';
import 'screens/onboarding/pet_name_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final user = ref.read(userProvider);

      // Still loading auth
      if (auth.isLoading || user.isLoading) return null;

      final isAuthenticated = auth.valueOrNull != null;
      final hasCompletedOnboarding =
          user.valueOrNull?.petName?.isNotEmpty ?? false;

      final onOnboarding = state.matchedLocation.startsWith('/onboarding');

      if (!isAuthenticated) return null; // auth in progress
      if (!hasCompletedOnboarding && !onOnboarding) return '/onboarding/name';
      if (hasCompletedOnboarding && onOnboarding) return '/home';

      return null;
    },
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/onboarding/name',
        builder: (context, state) => const PetNameScreen(),
      ),
      GoRoute(
        path: '/onboarding/medications',
        builder: (context, state) => const AddMedicationsScreen(),
      ),
    ],
  );
});
