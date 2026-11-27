/// Importance of a Task. `none` is the default; [Priority.values] order is
/// also the sort order (urgent highest).
enum Priority { none, low, medium, high, urgent }

/// A local calendar date and wall-clock time, independent of time zone.
///
/// Persisted as entered by the user (never as a bare UTC instant) so a Task
/// due at 9:00 stays due at 9:00 local time across time-zone changes. The
/// platform trigger instant is derived from the current device zone at
/// scheduling time.
final class LocalDueDateTime {
  const LocalDueDateTime({
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
  });

  /// Parses the persisted `yyyy-MM-ddTHH:mm` representation.
  factory LocalDueDateTime.parse(String stored) {
    final date = DateTime.parse(stored); // local wall-clock fields
    return LocalDueDateTime(
      year: date.year,
      month: date.month,
      day: date.day,
      hour: date.hour,
      minute: date.minute,
    );
  }

  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;

  /// The persisted `yyyy-MM-ddTHH:mm` representation.
  @override
  String toString() {
    String two(int v) => v.toString().padLeft(2, '0');
    return '$year-${two(month)}-${two(day)}T${two(hour)}:${two(minute)}';
  }

  /// Resolves this wall-clock value against the device's current time zone.
  DateTime toLocalDateTime() => DateTime(year, month, day, hour, minute);

  @override
  bool operator ==(Object other) =>
      other is LocalDueDateTime &&
      other.year == year &&
      other.month == month &&
      other.day == day &&
      other.hour == hour &&
      other.minute == minute;

  @override
  int get hashCode => Object.hash(year, month, day, hour, minute);
}

/// A single captured unit of work.
final class Task {
  const Task({
    required this.id,
    required this.title,
    required this.priority,
    required this.isCompleted,
    required this.createdAt,
    this.description,
    this.due,
    this.categoryId,
    this.completedAt,
  });

  final int id;
  final String title;
  final String? description;

  /// Null unless the user explicitly chose a Due date/time.
  final LocalDueDateTime? due;
  final Priority priority;

  /// Null when the Task lives in Inbox.
  final int? categoryId;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;
}
