import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dose_log_model.dart';
import '../models/medication_model.dart';
import '../utils/date_helpers.dart';
import 'dose_log_provider.dart';
import 'medication_provider.dart';

class DoseStatus {
  final MedicationModel medication;
  final bool taken;
  final DoseLogModel? log;

  const DoseStatus({
    required this.medication,
    required this.taken,
    this.log,
  });
}

final todayDosesProvider = Provider<List<DoseStatus>>((ref) {
  final medsAsync = ref.watch(medicationsProvider);
  final logsAsync = ref.watch(todayDoseLogsProvider);

  final meds = medsAsync.valueOrNull ?? [];
  final logs = logsAsync.valueOrNull ?? [];
  final today = DateTime.now();

  return meds.map((med) {
    final matchingLog = logs.cast<DoseLogModel?>().firstWhere(
          (l) =>
              l != null &&
              l.medicationId == med.id &&
              isSameDay(l.scheduledAt, today) &&
              l.scheduleTime == med.scheduleTime,
          orElse: () => null,
        );
    return DoseStatus(
      medication: med,
      taken: matchingLog != null,
      log: matchingLog,
    );
  }).toList();
});
