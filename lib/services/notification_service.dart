import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/medication_model.dart';
import '../utils/constants.dart';
import '../utils/date_helpers.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings);
  }

  Future<bool> requestPermissions() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    bool granted = false;
    if (ios != null) {
      granted = await ios.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    if (android != null) {
      final result = await android.requestNotificationsPermission();
      granted = result ?? false;
    }
    return granted;
  }

  /// Schedules a daily-repeating primary notification for [med].
  Future<void> scheduleDaily(MedicationModel med, String petName) async {
    final id = _primaryId(med.id);
    final now = DateTime.now();
    final base = slotBaseTime(med.scheduleTime, now);
    var scheduled = tz.TZDateTime.from(base, tz.local);
    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      '$petName is thinking of you!',
      'Time for your ${med.name} 🌿',
      scheduled,
      _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Cancels the daily primary notification for [medId].
  Future<void> cancelPrimary(String medId) async {
    await _plugin.cancel(_primaryId(medId));
  }

  /// Reschedules nudge notifications for all active medications.
  /// Call on every app open.
  Future<void> rescheduleNudges({
    required List<MedicationModel> medications,
    required String petName,
    required Set<String> takenMedIds,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    for (final med in medications) {
      final nudgeId = _nudgeId(med.id);
      await _plugin.cancel(nudgeId);

      if (takenMedIds.contains(med.id)) continue;

      final base = slotBaseTime(
          med.scheduleTime, DateTime.now());
      final nudgeTime = tz.TZDateTime.from(
          base.add(Duration(minutes: kNudgeOffsetMinutes)), tz.local);

      if (nudgeTime.isBefore(now)) continue;

      await _plugin.zonedSchedule(
        nudgeId,
        '$petName is a little worried…',
        'Still time for your ${med.name} — $petName needs you! 🐾',
        nudgeTime,
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  /// Cancel nudge for a specific medication (called when dose is taken).
  Future<void> cancelNudge(String medId) async {
    await _plugin.cancel(_nudgeId(medId));
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  int _primaryId(String medId) => medId.hashCode & 0x7FFFFFFF;
  int _nudgeId(String medId) =>
      (_primaryId(medId) + kNudgeIdOffset) & 0x7FFFFFFF;

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'medipet_channel',
        'MediPet Reminders',
        channelDescription: 'Medication reminders from MediPet',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }
}
