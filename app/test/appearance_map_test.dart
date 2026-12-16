import 'dart:async';
import 'dart:convert';

import 'package:eventradar/main.dart';
import 'package:eventradar/src/appearance.dart';
import 'package:eventradar/src/cartoon_map.dart';
import 'package:eventradar/src/cartoon_style.dart';
import 'package:eventradar/src/location_source.dart';
import 'package:eventradar/src/profile_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_api.dart';

class WalkingLocation extends LocationSource {
  WalkingLocation(this.updates);
  final StreamController<RadarLocation> updates;
  @override
  Future<RadarLocation> locate({bool requestPermission = false}) async =>
      const RadarLocation(LocationState.ready, LatLng(46.0514, 14.5060));
  @override
  Stream<RadarLocation> watch() => updates.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences preferences;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  test(
    'theme is restored independently of character and sign-in state',
    () async {
      final appearance = AppearanceStore(preferences);
      final profile = ProfileStore(api: FakeAuthApi(profile: testProfile));
      await profile.ready;
      await appearance.select(RadarThemeId.ocean);
      expect(AppearanceStore(preferences).selected, RadarThemeId.ocean);
      expect(profile.activeProfile?.id, testProfile.id);
      await profile.signOut();
      expect(AppearanceStore(preferences).selected, RadarThemeId.ocean);
    },
  );

  for (final id in RadarThemeId.values) {
    test(
      'world style for ${id.name} has global vector data, 3D geometry and identity marker',
      () {
        final style = buildCartoonStyle(
          palette: RadarPalette(id),
          location: const LatLng(46.0514, 14.5060),
        );
        expect(() => jsonEncode(style), returnsNormally);
        final sources = style['sources'] as Map;
        expect(sources[cartoonSourceId]['type'], 'vector');
        expect(sources[cartoonSourceId]['url'], cartoonTileJsonUrl);
        expect(sources[cartoonSourceId].containsKey('bounds'), isFalse);
        final layers = (style['layers'] as List).cast<Map>();
        expect(
          layers.map((layer) => layer['id']).toSet().length,
          layers.length,
        );
        expect(
          layers.where((layer) => layer['type'] == 'fill-extrusion').length,
          1,
        );
        expect(
          layers.every(
            (layer) =>
                layer['source'] == null || sources.containsKey(layer['source']),
          ),
          isTrue,
        );
        final feature = sources[locationSourceId]['data']['features'].single;
        expect(feature['geometry']['coordinates'], [14.5060, 46.0514]);
        expect(
          feature['properties']['color'],
          colorHex(RadarPalette(id).signal),
        );
        expect(RadarPalette(id).buildingWalls.toSet().length, greaterThan(3));
      },
    );
  }

  test('no location permission means no invented position in the style', () {
    final style = buildCartoonStyle(
      palette: const RadarPalette(RadarThemeId.violet),
    );
    expect(style['sources'][locationSourceId]['data']['features'], isEmpty);
  });

  testWidgets('theme picker recolors the app without losing username input', (
    tester,
  ) async {
    final store = ProfileStore(api: FakeAuthApi());
    final appearance = AppearanceStore(preferences);
    await tester.pumpWidget(
      EventRadarApp(store: store, appearance: appearance, loadMapTiles: false),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('email')), 'tilen@example.com');
    await tester.tap(find.byKey(const Key('theme-picker')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('theme-ocean')));
    await tester.tap(find.byKey(const Key('theme-ocean')));
    await tester.pumpAndSettle();
    expect(appearance.selected, RadarThemeId.ocean);
    final sheetContext = tester.element(find.byKey(const Key('theme-ocean')));
    expect(
      Theme.of(sheetContext).colorScheme.primary,
      const RadarPalette(RadarThemeId.ocean).accent,
    );
    Navigator.of(sheetContext).pop();
    await tester.pumpAndSettle();
    expect(find.text('tilen@example.com'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byKey(const Key('email'))))
          .colorScheme
          .primary,
      const RadarPalette(RadarThemeId.ocean).accent,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'walking updates marker; changing theme updates signal color and preserves camera mode',
    (tester) async {
      final profile = ProfileStore(api: FakeAuthApi(profile: testProfile));
      final appearance = AppearanceStore(preferences);
      await profile.ready;
      final updates = StreamController<RadarLocation>();
      addTearDown(updates.close);
      await tester.pumpWidget(
        EventRadarApp(
          store: profile,
          appearance: appearance,
          loadMapTiles: false,
          locationSource: WalkingLocation(updates),
        ),
      );
      await tester.pumpAndSettle();
      updates.add(
        const RadarLocation(LocationState.ready, LatLng(46.052, 14.508)),
      );
      await tester.pumpAndSettle();
      var map = tester.widget<CartoonMap>(find.byType(CartoonMap));
      expect(map.location, const LatLng(46.052, 14.508));
      expect(map.controller.is3D, isTrue);
      await tester.tap(find.byKey(const Key('map-perspective')));
      await tester.pumpAndSettle();
      expect(map.controller.is3D, isFalse);
      for (final id in RadarThemeId.values) {
        final previousColor = map.locationColor;
        await appearance.select(id);
        await tester.pumpAndSettle();
        map = tester.widget<CartoonMap>(find.byType(CartoonMap));
        expect(map.palette.id, id);
        expect(map.locationColor, RadarPalette(id).signal);
        if (id != RadarThemeId.violet) {
          expect(map.locationColor, isNot(previousColor));
        }
        expect(map.location, const LatLng(46.052, 14.508));
        expect(map.controller.is3D, isFalse);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'backgrounding stops walking updates and resume starts them again',
    (tester) async {
      final profile = ProfileStore(api: FakeAuthApi(profile: testProfile));
      await profile.ready;
      final updates = StreamController<RadarLocation>.broadcast();
      addTearDown(updates.close);
      await tester.pumpWidget(
        EventRadarApp(
          store: profile,
          loadMapTiles: false,
          locationSource: WalkingLocation(updates),
        ),
      );
      await tester.pumpAndSettle();
      expect(updates.hasListener, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();
      expect(updates.hasListener, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(updates.hasListener, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
