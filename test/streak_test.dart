import 'package:flutter_test/flutter_test.dart';
import 'package:medipet/models/dose_log_model.dart';
import 'package:medipet/models/medication_model.dart';
import 'package:medipet/services/health_calculator.dart';

DoseLogModel _logOn(DateTime day) => DoseLogModel(
      id: 'log_${day.millisecondsSinceEpoch}',
      medicationId: 'med1',
      userId: 'user1',
      scheduledAt: day,
      takenAt: day,
      scheduleTime: ScheduleTime.morning,
      onTime: true,
    );

void main() {
  group('HealthCalculator.updateStreak', () {
    final now = DateTime(2026, 3, 16, 10, 0); // Fixed "now" for tests

    test('increments streak when dose taken yesterday', () {
      final yesterday = now.subtract(const Duration(days: 1));
      final logs = [_logOn(yesterday)];
      final result = HealthCalculator.updateStreak(
        currentStreak: 3,
        lastOpenedAt: yesterday,
        now: now,
        logs: logs,
      );
      expect(result, 4);
    });

    test('resets streak to 0 when no dose taken yesterday', () {
      final yesterday = now.subtract(const Duration(days: 1));
      final result = HealthCalculator.updateStreak(
        currentStreak: 5,
        lastOpenedAt: yesterday,
        now: now,
        logs: [],
      );
      expect(result, 0);
    });

    test('does not change streak when lastOpenedAt is today', () {
      final result = HealthCalculator.updateStreak(
        currentStreak: 7,
        lastOpenedAt: now,
        now: now,
        logs: [],
      );
      expect(result, 7);
    });

    test('handles multiple missed days — streak resets', () {
      final threeDaysAgo = now.subtract(const Duration(days: 3));
      // No logs → all days are misses → streak resets
      final result = HealthCalculator.updateStreak(
        currentStreak: 10,
        lastOpenedAt: threeDaysAgo,
        now: now,
        logs: [],
      );
      expect(result, 0);
    });

    test('accumulates streak over consecutive days with logs', () {
      final threeDaysAgo = now.subtract(const Duration(days: 3));
      final logs = [
        _logOn(threeDaysAgo),
        _logOn(threeDaysAgo.add(const Duration(days: 1))),
        _logOn(threeDaysAgo.add(const Duration(days: 2))), // yesterday
      ];
      final result = HealthCalculator.updateStreak(
        currentStreak: 1,
        lastOpenedAt: threeDaysAgo,
        now: now,
        logs: logs,
      );
      // 3 days with logs → streak +3
      expect(result, 4);
    });

    test('resets mid-streak if a day was missed', () {
      final threeDaysAgo = now.subtract(const Duration(days: 3));
      // Take on threeDaysAgo, miss twoDaysAgo, take yesterday
      final twoDaysAgo = now.subtract(const Duration(days: 2));
      final yesterday = now.subtract(const Duration(days: 1));
      final logs = [
        _logOn(threeDaysAgo),
        _logOn(yesterday), // twoDaysAgo is missed
      ];
      final _ = twoDaysAgo; // silence unused warning
      final result = HealthCalculator.updateStreak(
        currentStreak: 5,
        lastOpenedAt: threeDaysAgo,
        now: now,
        logs: logs,
      );
      // threeDaysAgo: +1 → 6; twoDaysAgo: miss → 0; yesterday: +1 → 1
      expect(result, 1);
    });
  });
}
