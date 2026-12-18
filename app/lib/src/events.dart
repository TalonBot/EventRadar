import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const mariborCenter = LatLng(46.558, 15.646);
const eventGracePeriod = Duration(hours: 1);

class RadarEvent {
  const RadarEvent({
    required this.id,
    required this.title,
    required this.startsAt,
    this.venueLocalStart,
    this.endsAt,
    this.venue,
    this.address,
    this.city,
    this.category,
    this.point,
    this.sourceUrl,
    this.coordinateSource,
    this.isSample = false,
  });

  factory RadarEvent.fromRow(Map<String, dynamic> row) {
    final latitude = (row['latitude'] as num?)?.toDouble();
    final longitude = (row['longitude'] as num?)?.toDouble();
    final url = Uri.tryParse(row['source_url'] as String? ?? '');
    return RadarEvent(
      id: row['id'].toString(),
      title: row['title'] as String,
      startsAt: DateTime.parse(row['starts_at'] as String),
      venueLocalStart: DateTime.tryParse(
        row['venue_local_start'] as String? ?? '',
      ),
      endsAt: DateTime.tryParse(row['ends_at'] as String? ?? ''),
      venue: row['venue'] as String?,
      address: row['address'] as String?,
      city: row['city'] as String?,
      category: row['category'] as String?,
      point:
          latitude != null &&
              longitude != null &&
              latitude.abs() <= 90 &&
              longitude.abs() <= 180
          ? LatLng(latitude, longitude)
          : null,
      sourceUrl: url != null && url.scheme == 'https' && url.host.isNotEmpty
          ? url
          : null,
      coordinateSource: row['coordinate_source'] as String?,
    );
  }

  final String id;
  final String title;
  final DateTime startsAt;
  final DateTime? venueLocalStart;
  final DateTime? endsAt;
  final String? venue;
  final String? address;
  final String? city;
  final String? category;
  final LatLng? point;
  final Uri? sourceUrl;
  final String? coordinateSource;
  final bool isSample;

  DateTime get visibilityEndsAt => startsAt.add(eventGracePeriod);
  bool isVisibleAt(DateTime instant) => visibilityEndsAt.isAfter(instant);

  Map<String, dynamic> toRow() => {
    'id': id,
    'title': title,
    'starts_at': startsAt.toIso8601String(),
    'venue': venue,
    'address': address,
    'city': city,
    'category': category,
    'latitude': point?.latitude,
    'longitude': point?.longitude,
    'coordinate_source': coordinateSource,
    'source_url': sourceUrl?.toString(),
  };
}

abstract interface class EventRepository {
  /// [after] is the current instant; retain starts within the arrival grace.
  Future<List<RadarEvent>> upcoming({required DateTime after});
}

class SupabaseEventRepository implements EventRepository {
  const SupabaseEventRepository(this.client);

  final SupabaseClient client;

  @override
  Future<List<RadarEvent>> upcoming({required DateTime after}) async {
    final rows = await client
        .from('published_events')
        .select(
          'id,title,starts_at,ends_at,venue,address,city,category,latitude,longitude,source_url',
        )
        .gt(
          'starts_at',
          after.subtract(eventGracePeriod).toUtc().toIso8601String(),
        )
        .order('starts_at', ascending: true)
        .order('id', ascending: true)
        .limit(200);
    return rows.map(RadarEvent.fromRow).toList(growable: false);
  }
}

class SampleEventRepository implements EventRepository {
  const SampleEventRepository();

  @override
  Future<List<RadarEvent>> upcoming({required DateTime after}) async => [
    RadarEvent(
      id: 'preview-1',
      title: 'Testni koncert ob Dravi',
      startsAt: after.add(const Duration(days: 1)),
      venue: 'Testno prizorišče A',
      city: 'Maribor',
      category: 'Glasba',
      point: const LatLng(46.557, 15.646),
      isSample: true,
    ),
    RadarEvent(
      id: 'preview-2',
      title: 'Testna razstava v središču',
      startsAt: after.add(const Duration(days: 2)),
      venue: 'Testno prizorišče B',
      city: 'Maribor',
      category: 'Kultura',
      point: const LatLng(46.5584, 15.6463),
      isSample: true,
    ),
    RadarEvent(
      id: 'preview-3',
      title: 'Testna delavnica',
      startsAt: after.add(const Duration(days: 3)),
      city: 'Maribor',
      isSample: true,
    ),
  ];
}

List<RadarEvent> filterEvents(
  Iterable<RadarEvent> events, {
  String city = '',
  LatLng? near,
}) {
  final query = city.trim().toLowerCase();
  const distance = Distance();
  return events
      .where((event) {
        final point = event.point;
        return (query.isEmpty ||
                (event.city?.toLowerCase().contains(query) ?? false)) &&
            (near == null || (point != null && distance(near, point) <= 15000));
      })
      .toList(growable: false);
}

Map<String, dynamic> eventFeatures(Iterable<RadarEvent> events) => {
  'type': 'FeatureCollection',
  'features': [
    for (final event in events)
      if (event.point case final point?)
        {
          'type': 'Feature',
          'id': event.id,
          'geometry': {
            'type': 'Point',
            'coordinates': [point.longitude, point.latitude],
          },
          'properties': {'eventId': event.id},
        },
  ],
};
