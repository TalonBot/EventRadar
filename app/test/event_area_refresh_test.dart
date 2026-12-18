import 'package:eventradar/src/appearance.dart';
import 'package:eventradar/src/cartoon_map.dart';
import 'package:eventradar/src/event_area.dart';
import 'package:eventradar/src/event_refresh.dart';
import 'package:eventradar/src/events.dart';
import 'package:eventradar/src/location_source.dart';
import 'package:eventradar/src/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoGps extends LocationSource {
  const _NoGps();
  @override
  Future<RadarLocation> locate({bool requestPermission = false}) async =>
      const RadarLocation(LocationState.denied);
}

class _Source implements EventRepository {
  _Source({this.records});
  final List<RadarEvent>? records;
  int calls = 0;
  @override
  Future<List<RadarEvent>> upcoming({required DateTime after}) async {
    calls++;
    return records ??
        [
          RadarEvent(
            id: 'stable-id',
            title: 'Različica $calls',
            city: 'Maribor',
            startsAt: after.add(const Duration(days: 1)),
            point: mariborCenter,
          ),
        ];
  }
}

void main() {
  testWidgets(
    'arrival grace expires the marker and selected card without a new scrape',
    (tester) async {
      var now = DateTime.utc(2026, 12, 18, 19, 59);
      final event = RadarEvent(
        id: 'arrival',
        title: 'Že začeti dogodek',
        city: 'Maribor',
        startsAt: now.subtract(const Duration(minutes: 59)),
        point: mariborCenter,
      );
      final source = _Source(records: [event]);
      final appearance = AppearanceStore();
      addTearDown(appearance.dispose);
      await tester.binding.setSurfaceSize(const Size(430, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        AppearanceScope(
          store: appearance,
          child: MaterialApp(
            home: RadarMapScreen.preview(
              locationSource: const _NoGps(),
              loadTiles: false,
              eventRepository: source,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      CartoonMap map() => tester.widget<CartoonMap>(find.byType(CartoonMap));
      expect(map().events, [event]);
      map().onEventTap!(event);
      await tester.pumpAndSettle();
      now = now.add(const Duration(seconds: 59));
      await tester.pump(const Duration(seconds: 59));
      expect(map().events, [event]);
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(map().events, isEmpty);
      expect(find.byKey(const Key('selected-event-title')), findsNothing);
      expect(source.calls, 1);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  test(
    'coverage chooses known cities/countries without guessing foreign coverage',
    () {
      const ljubljana = EventMapBounds(46.04, 14.49, 46.07, 14.53);
      const graz = EventMapBounds(47.05, 15.40, 47.09, 15.47);
      expect(
        eventAreaRegistry.covering(mariborEventArea.bounds).single.id,
        'SI/maribor',
      );
      expect(eventAreaRegistry.covering(ljubljana), isEmpty);
      expect(eventAreaRegistry.covering(graz), isEmpty);
      final world = eventAreaRegistry.covering(
        const EventMapBounds(-85, -180, 85, 180),
      );
      expect(eventAreaRegistry.byCountry(world).keys, ['SI']);
      expect(eventAreaRegistry.byCountry(world)['SI']!.map((a) => a.city), [
        'Maribor',
      ]);
      expect(
        const EventMapBounds(
          -10,
          170,
          10,
          -170,
        ).intersects(const EventMapBounds(-1, 175, 1, 179)),
        isTrue,
      );
      expect(
        const EventMapBounds(
          -10,
          170,
          10,
          -170,
        ).intersects(const EventMapBounds(-1, -179, 1, -175)),
        isTrue,
      );
      expect(
        const EventMapBounds(
          -10,
          170,
          10,
          -170,
        ).intersects(mariborEventArea.bounds),
        isFalse,
      );
      expect(
        EventMapBounds(double.nan, 0, 0, 0).intersects(mariborEventArea.bounds),
        isFalse,
      );
    },
  );

  test('refresh locks requests, honours source freshness and increases failure delay', () {
    final now = DateTime.utc(2026, 12, 18);
    final refresh = EventRefreshSchedule();
    expect(refresh.begin(now), isTrue);
    expect(refresh.begin(now), isFalse);
    refresh.succeeded(
      now,
      fetchedAt: now.subtract(const Duration(minutes: 20)),
    );
    expect(refresh.due(now.add(const Duration(minutes: 9))), isFalse);
    expect(refresh.begin(now.add(const Duration(minutes: 10))), isTrue);
    refresh.failed(now);
    expect(refresh.nextCheckAt, now.add(const Duration(minutes: 5)));
    refresh.failed(now);
    expect(refresh.nextCheckAt, now.add(const Duration(minutes: 10)));
    refresh.failed(now, retryNotBefore: now.add(const Duration(hours: 1)));
    expect(refresh.nextCheckAt, now.add(const Duration(hours: 1)));
    refresh.succeeded(now);
    expect(refresh.failures, 0);
    expect(refresh.nextCheckAt, now.add(eventRefreshInterval));
  });

  testWidgets(
    'camera area wins over cached source; no scans outside coverage or while paused',
    (tester) async {
      final source = _Source();
      final appearance = AppearanceStore();
      addTearDown(appearance.dispose);
      var now = DateTime.utc(2026, 12, 18);
      await tester.binding.setSurfaceSize(const Size(430, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        AppearanceScope(
          store: appearance,
          child: MaterialApp(
            home: RadarMapScreen.preview(
              locationSource: const _NoGps(),
              loadTiles: false,
              eventRepository: source,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(source.calls, 1);
      CartoonMap map() => tester.widget<CartoonMap>(find.byType(CartoonMap));
      expect(map().events, hasLength(1));
      map().onViewSettled!(const EventMapBounds(46.04, 14.49, 46.07, 14.53));
      await tester.pump(const Duration(milliseconds: 450));
      expect(map().events, isEmpty);
      expect(find.byKey(const Key('events-uncovered')), findsOneWidget);
      expect(find.text('Ni vira'), findsOneWidget);
      now = now.add(const Duration(minutes: 31));
      await tester.pump(const Duration(minutes: 31));
      expect(source.calls, 1);
      map().onViewSettled!(mariborEventArea.bounds);
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();
      expect(source.calls, 2);
      expect(map().events.single.title, 'Različica 2');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      now = now.add(const Duration(hours: 1));
      await tester.pump(const Duration(hours: 1));
      expect(source.calls, 2);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(source.calls, 3);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'foreground auto-refresh replaces records and updates the selected event',
    (tester) async {
      final source = _Source();
      final appearance = AppearanceStore();
      addTearDown(appearance.dispose);
      var now = DateTime.utc(2026, 12, 18);
      await tester.binding.setSurfaceSize(const Size(430, 920));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        AppearanceScope(
          store: appearance,
          child: MaterialApp(
            home: RadarMapScreen.preview(
              locationSource: const _NoGps(),
              loadTiles: false,
              eventRepository: source,
              clock: () => now,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final map = tester.widget<CartoonMap>(find.byType(CartoonMap));
      map.onEventTap!(map.events.single);
      await tester.pumpAndSettle();
      expect(find.text('Različica 1'), findsOneWidget);
      now = now.add(const Duration(minutes: 31));
      await tester.pump(const Duration(minutes: 31));
      await tester.pumpAndSettle();
      expect(source.calls, 2);
      expect(find.text('Različica 1'), findsNothing);
      expect(find.text('Različica 2'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
