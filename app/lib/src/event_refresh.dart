const eventRefreshInterval = Duration(minutes: 30);

/// One source scan at a time. Retry delay applies to both viewport changes and
/// timer ticks; moving a camera never resets the source's cooldown.
class EventRefreshSchedule {
  bool running = false;
  DateTime? nextCheckAt;
  int failures = 0;

  bool due(DateTime now) =>
      !running && (nextCheckAt == null || !now.isBefore(nextCheckAt!));
  bool begin(DateTime now) {
    if (!due(now)) return false;
    running = true;
    return true;
  }

  void succeeded(DateTime now, {DateTime? fetchedAt}) {
    running = false;
    failures = 0;
    final checked = fetchedAt != null && !fetchedAt.isAfter(now)
        ? fetchedAt
        : now;
    nextCheckAt = checked.add(eventRefreshInterval);
    if (!nextCheckAt!.isAfter(now)) nextCheckAt = now.add(eventRefreshInterval);
  }

  void failed(DateTime now, {DateTime? retryNotBefore}) {
    running = false;
    failures++;
    final minutes = switch (failures) {
      1 => 5,
      2 => 10,
      3 => 20,
      _ => 30,
    };
    nextCheckAt = now.add(Duration(minutes: minutes));
    if (retryNotBefore != null && retryNotBefore.isAfter(nextCheckAt!)) {
      nextCheckAt = retryNotBefore;
    }
  }
}
