import 'medication_model.dart';

class DoseLogModel {
  final String id;
  final String medicationId;
  final String userId;
  final DateTime scheduledAt;
  final DateTime? takenAt;
  final ScheduleTime scheduleTime;
  final bool onTime;

  const DoseLogModel({
    required this.id,
    required this.medicationId,
    required this.userId,
    required this.scheduledAt,
    this.takenAt,
    required this.scheduleTime,
    required this.onTime,
  });

  factory DoseLogModel.fromMap(String id, Map<String, dynamic> map) {
    return DoseLogModel(
      id: id,
      medicationId: map['medicationId'] as String,
      userId: map['userId'] as String,
      scheduledAt: (map['scheduledAt'] as dynamic).toDate() as DateTime,
      takenAt: map['takenAt'] != null
          ? (map['takenAt'] as dynamic).toDate() as DateTime
          : null,
      scheduleTime: ScheduleTime.values.firstWhere(
        (e) => e.name == map['scheduleTime'],
        orElse: () => ScheduleTime.morning,
      ),
      onTime: (map['onTime'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'medicationId': medicationId,
      'userId': userId,
      'scheduledAt': scheduledAt,
      'takenAt': takenAt,
      'scheduleTime': scheduleTime.name,
      'onTime': onTime,
    };
  }
}
