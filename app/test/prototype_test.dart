import 'package:eventradar/main.dart';
import 'package:eventradar/src/location_source.dart';
import 'package:eventradar/src/map_screen.dart';
import 'package:eventradar/src/profile_store.dart';
import 'package:eventradar/src/appearance.dart';
import 'package:eventradar/src/cartoon_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestLocation extends LocationSource {
  const TestLocation(this.result);
  final RadarLocation result;
  @override
  Future<RadarLocation> locate({bool requestPermission = false}) async =>
      result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences preferences;
  late ProfileStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    store = ProfileStore(preferences);
  });

  test(
    'profiles retain color and session; sign-out preserves profile',
    () async {
      expect(await store.create('  Žan_01  ', AvatarTone.pink), isNull);
      final restored = ProfileStore(preferences);
      expect(restored.activeProfile?.username, 'Žan_01');
      expect(restored.activeProfile?.tone, AvatarTone.pink);
      await restored.signOut();
      expect(ProfileStore(preferences).activeProfile, isNull);
      expect(await restored.signIn('žAN_01'), isNull);
      expect(restored.activeProfile?.tone, AvatarTone.pink);
      expect(await restored.create('ŽAN_01', AvatarTone.blue), isNotNull);
    },
  );

  test('invalid and unknown usernames cannot create a session', () async {
    for (final name in ['', 'ab', 'ime z razmikom', 'x' * 21]) {
      expect(await store.create(name, AvatarTone.blue), isNotNull);
      expect(store.activeProfile, isNull);
    }
    expect(await store.signIn('neobstojeci'), isNotNull);
    expect(store.activeProfile, isNull);
  });

  testWidgets('Android initial zero viewport waits for a valid layout', (
    tester,
  ) async {
    tester.view.physicalSize = Size.zero;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(EventRadarApp(store: store, loadMapTiles: false));
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.text('Tvoj svet.\nTvoj utrip.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final tone in AvatarTone.values) {
    testWidgets(
      'signup reaches map with themed signal (${tone.name} legacy case)',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          EventRadarApp(
            store: store,
            loadMapTiles: false,
            locationSource: const TestLocation(
              RadarLocation(LocationState.ready, LatLng(46.0569, 14.5058)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Tvoj svet.\nTvoj utrip.'), findsOneWidget);
        await tester.ensureVisible(find.byKey(const Key('switch-auth')));
        await tester.tap(find.byKey(const Key('switch-auth')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('username')),
          'Radar_${tone.name}',
        );
        expect(find.byKey(const Key('theme-avatar')), findsOneWidget);
        expect(find.byKey(const Key('avatar-blue')), findsNothing);
        expect(find.byKey(const Key('avatar-pink')), findsNothing);
        await tester.ensureVisible(find.byKey(const Key('submit')));
        await tester.tap(find.byKey(const Key('submit')));
        await tester.pumpAndSettle();
        expect(find.byType(RadarMapScreen), findsOneWidget);
        expect(store.activeProfile?.username, 'Radar_${tone.name}');
        expect(
          tester.widget<CartoonMap>(find.byType(CartoonMap)).locationColor,
          const RadarPalette(RadarThemeId.violet).signal,
        );
        expect(find.text('Ti si tukaj'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await store.signOut();
        await tester.pumpAndSettle();
        expect(find.text('Tvoj svet.\nTvoj utrip.'), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('username')),
          'Radar_${tone.name}',
        );
        await tester.ensureVisible(find.byKey(const Key('submit')));
        await tester.tap(find.byKey(const Key('submit')));
        await tester.pumpAndSettle();
        expect(find.byType(RadarMapScreen), findsOneWidget);
      },
    );
  }

  testWidgets(
    'returning profile skips login; denied location shows no false dot',
    (tester) async {
      await store.create('Tilen', AvatarTone.blue);
      await tester.pumpWidget(
        EventRadarApp(
          store: ProfileStore(preferences),
          loadMapTiles: false,
          locationSource: const TestLocation(
            RadarLocation(LocationState.denied),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tvoj svet.'), findsOneWidget);
      expect(find.text('Predogled · Ljubljana'), findsOneWidget);
      expect(
        tester.widget<CartoonMap>(find.byType(CartoonMap)).location,
        isNull,
      );
      expect(find.text('Dovoli lokacijo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'small screen and large text can scroll signup without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(EventRadarApp(store: store, loadMapTiles: false));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('switch-auth')));
      await tester.tap(find.byKey(const Key('switch-auth')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('username')), 'ab');
      await tester.ensureVisible(find.byKey(const Key('submit')));
      await tester.tap(find.byKey(const Key('submit')));
      await tester.pumpAndSettle();
      expect(find.text('Uporabi vsaj 3 znake.'), findsOneWidget);
      expect(store.activeProfile, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}
