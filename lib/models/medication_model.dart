enum ScheduleTime { morning, afternoon, evening, night }

extension ScheduleTimeLabel on ScheduleTime {
  String get label {
    switch (this) {
      case ScheduleTime.morning:
        return 'Morning';
      case ScheduleTime.afternoon:
        return 'Afternoon';
      case ScheduleTime.evening:
        return 'Evening';
      case ScheduleTime.night:
        return 'Night';
    }
  }
}

class MedicationModel {
  final String id;
  final String userId;
  final String name;
  final ScheduleTime scheduleTime;
  final bool active;

  const MedicationModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.scheduleTime,
    this.active = true,
  });

  factory MedicationModel.fromMap(String id, Map<String, dynamic> map) {
    return MedicationModel(
      id: id,
      userId: map['userId'] as String,
      name: map['name'] as String,
      scheduleTime: ScheduleTime.values.firstWhere(
        (e) => e.name == map['scheduleTime'],
        orElse: () => ScheduleTime.morning,
      ),
      active: (map['active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'scheduleTime': scheduleTime.name,
      'active': active,
    };
  }

  MedicationModel copyWith({bool? active}) {
    return MedicationModel(
      id: id,
      userId: userId,
      name: name,
      scheduleTime: scheduleTime,
      active: active ?? this.active,
    );
  }
}
