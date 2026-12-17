import 'package:eventradar/src/cartoon_style.dart';
import 'package:eventradar/src/appearance.dart';
import 'package:eventradar/src/events.dart';
import 'package:eventradar/src/event_sheets.dart';
import 'package:eventradar/src/location_source.dart';
import 'package:eventradar/src/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _LocationUnavailable implements LocationSource {
  const _LocationUnavailable();

  @override
  Future<RadarLocation> locate({bool requestPermission = false}) async =>
      const RadarLocation(LocationState.denied);

  @override
  Stream<RadarLocation> watch() => const Stream.empty();
}

void main() {
  test(
    'city and proximity filter events with different coordinate coverage',
    () async {
      final events = await const SampleEventRepository().upcoming(
        after: DateTime.utc(2026),
      );
      expect(filterEvents(events, city: '  mARIBOR '), hasLength(3));
      expect(filterEvents(events, city: 'Celje'), isEmpty);
      expect(filterEvents(events, near: mariborCenter), hasLength(2));
      final features = eventFeatures(events)['features'] as List;
      expect(features, hasLength(2));
      expect(features.first['geometry']['coordinates'], [15.646, 46.557]);

      final record = RadarEvent.fromRow({
        'id': 42,
        'title': 'Sample event',
        'starts_at': '2027-01-15T19:45:00+01:00',
        'latitude': 999,
        'longitude': 15.646,
        'source_url': 'javascript:alert(1)',
      });
      expect(record.point, isNull);
      expect(record.sourceUrl, isNull);
      final appearance = AppearanceStore();
      addTearDown(appearance.dispose);
      final style = buildCartoonStyle(palette: appearance.palette);
      expect(
        (style['layers'] as List)
            .where((layer) => layer['id'] == eventLayerId)
            .single['source'],
        eventSourceId,
      );
    },
  );

  testWidgets('development map opens details for an event without a marker', (
    tester,
  ) async {
    final appearance = AppearanceStore();
    addTearDown(appearance.dispose);
    await tester.binding.setSurfaceSize(const Size(430, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      AppearanceScope(
        store: appearance,
        child: const MaterialApp(
          home: RadarMapScreen.preview(
            locationSource: _LocationUnavailable(),
            loadTiles: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dogodki'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maribor').last);
    await tester.pumpAndSettle();
    final tile = find.widgetWithText(ListTile, 'Testna delavnica');
    await tester.scrollUntilVisible(
      tile,
      100,
      scrollable: find
          .descendant(
            of: find.byType(EventListSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsSheet), findsOneWidget);
    expect(find.text('Sintetični testni dogodek'), findsOneWidget);
    expect(find.text('Odpri originalno objavo'), findsNothing);
  });
}
