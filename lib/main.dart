import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/notification_provider.dart';
import 'router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Timezone init (required for zonedSchedule)
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Singapore'));

  // Firebase init
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: MediPetApp()));
}

class MediPetApp extends ConsumerWidget {
  const MediPetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ensure anonymous auth on first launch
    ref.listen(authProvider, (prev, next) {
      if (next.valueOrNull == null && !next.isLoading) {
        ensureAnonymousAuth();
      }
    });

    // Init notification service once
    ref.read(notificationServiceProvider).init();

    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'MediPet',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
