/// A replaceable source of the current time.
///
/// Production wires [SystemClock]; tests wire a controlled clock so
/// time-dependent behavior is deterministic.
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
