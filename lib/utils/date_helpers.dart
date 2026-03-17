import '../models/medication_model.dart';

/// Returns true if two DateTimes fall on the same calendar day (local time).
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Returns a DateTime representing midnight (00:00:00) of the given day.
DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

/// Returns the window-closing DateTime for a given [slot] on calendar [day].
/// Night slot closes at 07:59:59 of the *next* day.
DateTime closingTimeOf(ScheduleTime slot, DateTime day) {
  switch (slot) {
    case ScheduleTime.morning:
      return DateTime(day.year, day.month, day.day, 12, 59, 59);
    case ScheduleTime.afternoon:
      return DateTime(day.year, day.month, day.day, 17, 59, 59);
    case ScheduleTime.evening:
      return DateTime(day.year, day.month, day.day, 20, 59, 59);
    case ScheduleTime.night:
      final nextDay = day.add(const Duration(days: 1));
      return DateTime(nextDay.year, nextDay.month, nextDay.day, 7, 59, 59);
  }
}

/// Returns the base notification time for a slot on [day].
DateTime slotBaseTime(ScheduleTime slot, DateTime day) {
  switch (slot) {
    case ScheduleTime.morning:
      return DateTime(day.year, day.month, day.day, 8, 0);
    case ScheduleTime.afternoon:
      return DateTime(day.year, day.month, day.day, 13, 0);
    case ScheduleTime.evening:
      return DateTime(day.year, day.month, day.day, 18, 0);
    case ScheduleTime.night:
      return DateTime(day.year, day.month, day.day, 21, 0);
  }
}

/// Returns a list of calendar days (as Date-only DateTimes) between [from] and
/// [to] inclusive. If [from] == [to] (same day), returns a single-element list.
List<DateTime> daysBetween(DateTime from, DateTime to) {
  final start = startOfDay(from);
  final end = startOfDay(to);
  final days = <DateTime>[];
  var cursor = start;
  while (!cursor.isAfter(end)) {
    days.add(cursor);
    cursor = cursor.add(const Duration(days: 1));
  }
  return days;
}
