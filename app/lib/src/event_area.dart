import 'package:latlong2/latlong.dart';

/// Geographic source coverage, not an administrative city/country boundary.
/// Longitude intervals may cross the antimeridian.
class EventMapBounds {
  const EventMapBounds(this.south, this.west, this.north, this.east);
  final double south, west, north, east;

  bool get valid =>
      [south, west, north, east].every((v) => v.isFinite) &&
      south >= -90 &&
      north <= 90 &&
      south <= north &&
      west >= -180 &&
      west <= 180 &&
      east >= -180 &&
      east <= 180;

  List<(double, double)> get _longitudes =>
      west <= east ? [(west, east)] : [(west, 180), (-180, east)];

  bool intersects(EventMapBounds other) =>
      valid &&
      other.valid &&
      south <= other.north &&
      north >= other.south &&
      _longitudes.any(
        (a) => other._longitudes.any((b) => a.$1 <= b.$2 && a.$2 >= b.$1),
      );

  bool contains(LatLng point) =>
      valid &&
      point.latitude >= south &&
      point.latitude <= north &&
      _longitudes.any(
        (i) => point.longitude >= i.$1 && point.longitude <= i.$2,
      );
}

class EventSourceArea {
  const EventSourceArea({
    required this.id,
    required this.city,
    required this.countryCode,
    required this.countryName,
    required this.bounds,
  });
  final String id, city, countryCode, countryName;
  final EventMapBounds bounds;
  String get label => '$city · $countryName';
}

// Approximate 15 km source-selection envelope. This does not claim that
// Mariborinfo supplies all events in Maribor or all of Slovenia.
const mariborEventArea = EventSourceArea(
  id: 'SI/maribor',
  city: 'Maribor',
  countryCode: 'SI',
  countryName: 'Slovenija',
  bounds: EventMapBounds(46.423, 15.451, 46.693, 15.841),
);

class EventAreaRegistry {
  const EventAreaRegistry(this.areas);
  final List<EventSourceArea> areas;
  List<EventSourceArea> covering(EventMapBounds viewport) =>
      areas.where((area) => area.bounds.intersects(viewport)).toList();
  Map<String, List<EventSourceArea>> byCountry(
    Iterable<EventSourceArea> selected,
  ) {
    final grouped = <String, List<EventSourceArea>>{};
    for (final area in selected) {
      (grouped[area.countryCode] ??= []).add(area);
    }
    return grouped;
  }
}

const eventAreaRegistry = EventAreaRegistry([mariborEventArea]);
