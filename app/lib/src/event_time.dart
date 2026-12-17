import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'events.dart';

final eventTimeZone = (() {
  tzdata.initializeTimeZones();
  return tz.getLocation('Europe/Ljubljana');
})();

DateTime venueTime(DateTime instant) =>
    tz.TZDateTime.from(instant, eventTimeZone);

DateTime listingStart(int year, int month, int day, int hour, int minute) {
  final value = tz.TZDateTime(eventTimeZone, year, month, day, hour, minute);
  bool same(DateTime t) =>
      t.year == year &&
      t.month == month &&
      t.day == day &&
      t.hour == hour &&
      t.minute == minute;
  if (!same(value) ||
      same(venueTime(value.add(const Duration(hours: 1)))) ||
      same(venueTime(value.subtract(const Duration(hours: 1))))) {
    throw const FormatException('Dvoumna ali neobstoječa krajevna ura.');
  }
  return value;
}

/// Inclusive calendar horizon: today through the chosen Ljubljana calendar day.
/// Increasing the horizon always retains earlier upcoming events.
List<RadarEvent> eventsThroughDay(
  Iterable<RadarEvent> events,
  DateTime now,
  int days,
) {
  final local = venueTime(now);
  final end = tz.TZDateTime(
    eventTimeZone,
    local.year,
    local.month,
    local.day + days + 1,
  );
  return events
      .where(
        (event) =>
            !event.startsAt.isBefore(now) && event.startsAt.isBefore(end),
      )
      .toList()
    ..sort((a, b) {
      final time = a.startsAt.compareTo(b.startsAt);
      return time != 0 ? time : a.id.compareTo(b.id);
    });
}

String horizonLabel(DateTime now, int days) {
  final local = venueTime(now);
  final end = tz.TZDateTime(
    eventTimeZone,
    local.year,
    local.month,
    local.day + days,
  );
  return '${end.day}. ${end.month}. ${end.year}';
}
