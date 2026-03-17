import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/dose_log_model.dart';
import '../models/medication_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService(this._db);

  // ── Users ────────────────────────────────────────────────────────────────

  Future<void> createUser(String uid) async {
    final doc = _db.collection('users').doc(uid);
    final snap = await doc.get();
    if (!snap.exists) {
      await doc.set(UserModel(id: uid).toMap());
    }
  }

  Stream<UserModel?> userStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snap) =>
            snap.exists ? UserModel.fromMap(uid, snap.data()!) : null);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> fields) async {
    await _db.collection('users').doc(uid).update(fields);
  }

  Future<void> setPetName(String uid, String petName) async {
    await _db.collection('users').doc(uid).set(
      {'petName': petName},
      SetOptions(merge: true),
    );
  }

  Future<void> updateHealthAndStreak(
      String uid, double health, int currentStreak, int longestStreak,
      [DateTime? lastOpenedAt]) async {
    final data = <String, dynamic>{
      'petHealth': health,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
    };
    if (lastOpenedAt != null) data['lastOpenedAt'] = lastOpenedAt;
    await _db.collection('users').doc(uid).update(data);
  }

  // ── Medications ──────────────────────────────────────────────────────────

  Stream<List<MedicationModel>> medicationsStream(String uid) {
    return _db
        .collection('medications')
        .where('userId', isEqualTo: uid)
        .where('active', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => MedicationModel.fromMap(d.id, d.data()))
            .toList());
  }

  Future<String> addMedication(MedicationModel med) async {
    final ref = await _db.collection('medications').add(med.toMap());
    return ref.id;
  }

  Future<void> deactivateMedication(String medId) async {
    await _db.collection('medications').doc(medId).update({'active': false});
  }

  // ── Dose Logs ────────────────────────────────────────────────────────────

  Stream<List<DoseLogModel>> todayDoseLogsStream(String uid, DateTime today) {
    final startOfToday = DateTime(today.year, today.month, today.day);
    return _db
        .collection('doseLogs')
        .where('userId', isEqualTo: uid)
        .where('scheduledAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
        .orderBy('scheduledAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => DoseLogModel.fromMap(d.id, d.data()))
            .toList());
  }

  /// Fetch all dose logs for a user (used for streak/decay calculations).
  Future<List<DoseLogModel>> fetchRecentDoseLogs(
      String uid, DateTime since) async {
    final snap = await _db
        .collection('doseLogs')
        .where('userId', isEqualTo: uid)
        .where('scheduledAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .get();
    return snap.docs
        .map((d) => DoseLogModel.fromMap(d.id, d.data()))
        .toList();
  }

  /// Log a dose taken. Uses a transaction to prevent duplicates.
  Future<void> logDose(DoseLogModel log) async {
    await _db.runTransaction((tx) async {
      // Check for existing log (same medication + same day + same slot)
      final existing = await _db
          .collection('doseLogs')
          .where('medicationId', isEqualTo: log.medicationId)
          .where('userId', isEqualTo: log.userId)
          .where('scheduleTime', isEqualTo: log.scheduleTime.name)
          .get();

      final alreadyLogged = existing.docs.any((d) {
        final data = d.data();
        final scheduled =
            (data['scheduledAt'] as Timestamp).toDate();
        return scheduled.year == log.scheduledAt.year &&
            scheduled.month == log.scheduledAt.month &&
            scheduled.day == log.scheduledAt.day;
      });

      if (!alreadyLogged) {
        final ref = _db.collection('doseLogs').doc();
        tx.set(ref, log.toMap());
      }
    });
  }
}
