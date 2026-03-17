class UserModel {
  final String id;
  final String? petName;
  final double petHealth;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastOpenedAt;

  const UserModel({
    required this.id,
    this.petName,
    this.petHealth = 80,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastOpenedAt,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      petName: map['petName'] as String?,
      petHealth: (map['petHealth'] as num?)?.toDouble() ?? 80,
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (map['longestStreak'] as num?)?.toInt() ?? 0,
      lastOpenedAt: map['lastOpenedAt'] != null
          ? (map['lastOpenedAt'] as dynamic).toDate() as DateTime
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'petName': petName,
      'petHealth': petHealth,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastOpenedAt': lastOpenedAt,
    };
  }

  UserModel copyWith({
    String? petName,
    double? petHealth,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastOpenedAt,
  }) {
    return UserModel(
      id: id,
      petName: petName ?? this.petName,
      petHealth: petHealth ?? this.petHealth,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
    );
  }
}
