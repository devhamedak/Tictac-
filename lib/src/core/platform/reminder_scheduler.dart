/// Boundary over the platform's notification scheduling.
///
/// At most one platform Reminder exists per Active Task, derived from its
/// Due date/time. The Android implementation (alarm manager, notification
/// channels, exact-alarm fallback) is wired in production; tests observe a
/// fake.
abstract interface class ReminderScheduler {
  Future<void> scheduleTaskReminder(int taskId, DateTime triggerAt);
  Future<void> cancelTaskReminder(int taskId);
}

/// Placeholder used until the Reminders feature lands. No Task can have a
/// Due date/time yet, so there is nothing to schedule.
final class NoOpReminderScheduler implements ReminderScheduler {
  const NoOpReminderScheduler();

  @override
  Future<void> scheduleTaskReminder(int taskId, DateTime triggerAt) async {}

  @override
  Future<void> cancelTaskReminder(int taskId) async {}
}
