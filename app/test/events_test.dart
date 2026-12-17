import 'dart:async';

import 'package:eventradar/src/cartoon_style.dart';
import 'package:eventradar/src/appearance.dart';
import 'package:eventradar/src/events.dart';
import 'package:eventradar/src/event_sheets.dart';
import 'package:eventradar/src/location_source.dart';
import 'package:eventradar/src/map_screen.dart';
import 'package:eventradar/src/cartoon_map.dart';
import 'package:latlong2/latlong.dart';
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

class _DelayedLocation implements LocationSource {
  final first = Completer<RadarLocation>();
  final updates = StreamController<RadarLocation>.broadcast();
  @override
  Future<RadarLocation> locate({bool requestPermission = false}) =>
      first.future;
  @override
  Stream<RadarLocation> watch() => updates.stream;
}

void main() {
  testWidgets('spoof survives delayed GPS and reset restores device position', (
    tester,
  ) async {
    final location = _DelayedLocation();
    final appearance = AppearanceStore();
    addTearDown(appearance.dispose);
    addTearDown(location.updates.close);
    await tester.binding.setSurfaceSize(const Size(430, 920));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      AppearanceScope(
        store: appearance,
        child: MaterialApp(
          home: RadarMapScreen.preview(
            locationSource: location,
            loadTiles: false,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Testna lokacija'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maribor').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CartoonMap>(find.byType(CartoonMap)).location,
      mariborCenter,
    );
    location.first.complete(
      const RadarLocation(LocationState.ready, LatLng(46.0514, 14.5060)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<CartoonMap>(find.byType(CartoonMap)).location,
      mariborCenter,
    );
    expect(find.text('Testna lokacija · Maribor'), findsOneWidget);
    await tester.tap(find.byTooltip('Testna lokacija'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('test-latitude')), '999');
    await tester.tap(find.text('Uporabi testno lokacijo'));
    await tester.pumpAndSettle();
    expect(find.text('Vnesi veljavni koordinati.'), findsOneWidget);
    await tester.tap(find.text('Uporabi GPS naprave'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CartoonMap>(find.byType(CartoonMap)).location,
      const LatLng(46.0514, 14.5060),
    );
    expect(location.updates.hasListener, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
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
    expect(find.byKey(const Key('selected-event-title')), findsOneWidget);
    expect(find.text('Sintetični testni dogodek'), findsOneWidget);
    expect(find.text('Odpri originalno objavo'), findsNothing);
    await tester.tapAt(const Offset(210, 350));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('selected-event-title')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
