import '../models/dose_log_model.dart';
import '../models/medication_model.dart';
import '../models/pet_state.dart';
import '../utils/constants.dart';
import '../utils/date_helpers.dart';

/// Pure functions for health and streak calculations.
class HealthCalculator {
  /// Derive [PetState] from a health value.
  static PetState deriveState(double health) {
    if (health >= kHappyThreshold) return PetState.happy;
    if (health >= kSadThreshold) return PetState.sad;
    return PetState.sick;
  }

  /// Apply a dose taken: health +10, capped at 100.
  static double onDoseTaken(double currentHealth) {
    return (currentHealth + kHealthGainPerDose).clamp(kHealthFloor, kHealthCap);
  }

  /// Clamp health to valid range.
  static double applyDecay(double currentHealth, int missedCount) {
    return (currentHealth - missedCount * kHealthDecayPerMiss)
        .clamp(kHealthFloor, kHealthCap);
  }

  /// Count missed doses since [lastOpenedAt] up to [now].
  ///
  /// A dose is "missed" when:
  ///   - The window closing time is in the past (window is closed).
  ///   - No matching [DoseLogModel] exists for that medication + day + slot.
  static int countMissedDoses({
    required DateTime lastOpenedAt,
    required DateTime now,
    required List<MedicationModel> medications,
    required List<DoseLogModel> logs,
  }) {
    int missed = 0;
    final days = daysBetween(lastOpenedAt, now);

    for (final day in days) {
      for (final med in medications) {
        final windowEnd = closingTimeOf(med.scheduleTime, day);
        // Window not yet closed — skip.
        if (windowEnd.isAfter(now)) continue;

        final logExists = logs.any((log) =>
            log.medicationId == med.id &&
            isSameDay(log.scheduledAt, day) &&
            log.scheduleTime == med.scheduleTime);

        if (!logExists) missed++;
      }
    }
    return missed;
  }

  /// Determine whether streak should increment, stay, or reset.
  ///
  /// Returns the new streak value.
  /// - Increments if at least one dose was logged on [yesterday].
  /// - Resets to 0 if zero doses were logged on [yesterday].
  /// - Unchanged if [yesterday] is the same as [lastOpenedAt] date (already counted).
  static int updateStreak({
    required int currentStreak,
    required DateTime lastOpenedAt,
    required DateTime now,
    required List<DoseLogModel> logs,
  }) {
    final yesterday = now.subtract(const Duration(days: 1));
    // If last opened today (already incremented), don't double-count.
    if (isSameDay(lastOpenedAt, now)) return currentStreak;

    // Walk each day between lastOpenedAt and yesterday
    final days = daysBetween(lastOpenedAt, yesterday);
    int streak = currentStreak;
    for (final day in days) {
      final tookAny = logs.any((log) => isSameDay(log.scheduledAt, day));
      if (tookAny) {
        streak++;
      } else {
        streak = 0;
      }
    }
    return streak;
  }
}
