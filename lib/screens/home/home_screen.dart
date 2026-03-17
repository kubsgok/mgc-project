import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../models/dose_log_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dose_log_provider.dart';
import '../../providers/firestore_provider.dart';
import '../../providers/medication_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/pet_state_provider.dart';
import '../../providers/streak_provider.dart';
import '../../providers/today_doses_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/health_calculator.dart';
import '../../utils/date_helpers.dart';
import '../../widgets/dose_checklist.dart';
import '../../widgets/health_bar.dart';
import '../../widgets/pet_animation_widget.dart';
import '../../widgets/streak_badge.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  bool _triggerHappy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Run decay check after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _onAppOpen());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onAppOpen();
    }
  }

  Future<void> _onAppOpen() async {
    final auth = ref.read(authProvider).valueOrNull;
    if (auth == null) return;
    final user = ref.read(userProvider).valueOrNull;
    if (user == null) return;

    final firestore = ref.read(firestoreServiceProvider);
    final notifications = ref.read(notificationServiceProvider);
    final meds = ref.read(medicationsProvider).valueOrNull ?? [];
    final now = DateTime.now();

    // Fetch logs since lastOpenedAt for decay calculation
    final since = user.lastOpenedAt ?? now;
    final logs = await firestore.fetchRecentDoseLogs(auth.uid, since);

    int newStreak = user.currentStreak;
    double newHealth = user.petHealth;

    if (user.lastOpenedAt != null && !isSameDay(user.lastOpenedAt!, now)) {
      // Count missed doses
      final missed = HealthCalculator.countMissedDoses(
        lastOpenedAt: user.lastOpenedAt!,
        now: now,
        medications: meds,
        logs: logs,
      );
      newHealth = HealthCalculator.applyDecay(user.petHealth, missed);

      // Update streak
      newStreak = HealthCalculator.updateStreak(
        currentStreak: user.currentStreak,
        lastOpenedAt: user.lastOpenedAt!,
        now: now,
        logs: logs,
      );
    }

    final newLongest = newStreak > user.longestStreak ? newStreak : user.longestStreak;
    await firestore.updateHealthAndStreak(
        auth.uid, newHealth, newStreak, newLongest, now);

    // Reschedule nudges
    final todayLogs = ref.read(todayDoseLogsProvider).valueOrNull ?? [];
    final takenMedIds = todayLogs.map((l) => l.medicationId).toSet();
    final petName = user.petName ?? 'Your pet';
    await notifications.rescheduleNudges(
      medications: meds,
      petName: petName,
      takenMedIds: takenMedIds,
    );
  }

  Future<void> _onDoseTaken(DoseStatus dose) async {
    final auth = ref.read(authProvider).valueOrNull;
    if (auth == null) return;
    final user = ref.read(userProvider).valueOrNull;
    if (user == null) return;

    final firestore = ref.read(firestoreServiceProvider);
    final notifications = ref.read(notificationServiceProvider);
    final now = DateTime.now();

    // Write dose log (transaction prevents duplicates)
    const uuid = Uuid();
    await firestore.logDose(DoseLogModel(
      id: uuid.v4(),
      medicationId: dose.medication.id,
      userId: auth.uid,
      scheduledAt: now,
      takenAt: now,
      scheduleTime: dose.medication.scheduleTime,
      onTime: true,
    ));

    // Update health
    final newHealth = HealthCalculator.onDoseTaken(user.petHealth);
    await firestore.updateHealthAndStreak(
        auth.uid, newHealth, user.currentStreak, user.longestStreak);

    // Cancel nudge for this medication
    await notifications.cancelNudge(dose.medication.id);

    // Trigger happy animation briefly
    setState(() => _triggerHappy = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() => _triggerHappy = false);
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    final petState = ref.watch(petStateProvider);
    final streak = ref.watch(streakProvider);
    final doses = ref.watch(todayDosesProvider);
    final health = userAsync.valueOrNull?.petHealth ?? 80;
    final petName = userAsync.valueOrNull?.petName ?? 'Your pet';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    StreakBadge(streak: streak),
                    const Spacer(),
                    Text(
                      petName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: PetAnimationWidget(
                petState: petState,
                triggerHappy: _triggerHappy,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HealthBar(health: health),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  "Today's doses",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: DoseChecklist(
                  doses: doses,
                  onDoseTaken: _onDoseTaken,
                ),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
          ],
        ),
      ),
    );
  }
}
