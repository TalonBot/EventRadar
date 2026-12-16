import 'package:eventradar/main.dart';
import 'package:eventradar/src/auth_screen.dart';
import 'package:eventradar/src/cartoon_map.dart';
import 'package:eventradar/src/location_source.dart';
import 'package:eventradar/src/map_screen.dart';
import 'package:eventradar/src/profile_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'support/fake_auth_api.dart';

class TestLocation extends LocationSource {
  const TestLocation(this.result);
  final RadarLocation result;
  @override
  Future<RadarLocation> locate({bool requestPermission = false}) async =>
      result;
}

void main() {
  late FakeAuthApi api;
  late ProfileStore store;
  setUp(() async {
    api = FakeAuthApi();
    store = ProfileStore(api: api);
    await store.ready;
  });
  tearDown(() async {
    store.dispose();
    await api.dispose();
  });
  Future<void> start(WidgetTester tester) => tester.pumpWidget(
    EventRadarApp(
      store: store,
      loadMapTiles: false,
      locationSource: const TestLocation(
        RadarLocation(LocationState.ready, LatLng(46.0569, 14.5058)),
      ),
    ),
  );
  Future<void> tap(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'login requires server-accepted password; rejection never opens the map',
    (tester) async {
      await start(tester);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('email')), testProfile.email);
      await tester.enterText(find.byKey(const Key('password')), 'incorrect');
      await tap(tester, 'submit');
      expect(find.byType(RadarMapScreen), findsNothing);
      expect(
        find.text('Prijava ni uspela. Preveri e-pošto in geslo.'),
        findsOneWidget,
      );
      await tester.enterText(find.byKey(const Key('password')), testPassword);
      await tap(tester, 'submit');
      expect(find.byType(RadarMapScreen), findsOneWidget);
      expect(
        tester.widget<CartoonMap>(find.byType(CartoonMap)).location,
        const LatLng(46.0569, 14.5058),
      );
      await store.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(AuthScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'signup validates confirmation and waits for email instead of granting access',
    (tester) async {
      await start(tester);
      await tester.pumpAndSettle();
      await tap(tester, 'switch-auth');
      await tester.enterText(find.byKey(const Key('username')), 'Tilen');
      await tester.enterText(find.byKey(const Key('email')), testProfile.email);
      await tester.enterText(find.byKey(const Key('password')), testPassword);
      await tester.enterText(
        find.byKey(const Key('confirm-password')),
        'different password',
      );
      await tap(tester, 'submit');
      expect(find.text('Gesli se ne ujemata.'), findsOneWidget);
      expect(api.signUpCalls, 0);
      await tester.enterText(
        find.byKey(const Key('confirm-password')),
        testPassword,
      );
      await tap(tester, 'submit');
      expect(api.signUpCalls, 1);
      expect(store.activeProfile, isNull);
      expect(find.byKey(const Key('resend-confirmation')), findsOneWidget);
      expect(find.byType(RadarMapScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Google opens OAuth but does not create a session by opening a browser',
    (tester) async {
      await start(tester);
      await tester.pumpAndSettle();
      await tap(tester, 'google-signin');
      expect(api.googleOpened, isTrue);
      expect(store.activeProfile, isNull);
      expect(find.byType(RadarMapScreen), findsNothing);
    },
  );

  testWidgets('forgot password sends generic notice and does not sign in', (
    tester,
  ) async {
    await start(tester);
    await tester.pumpAndSettle();
    await tap(tester, 'forgot-password');
    await tester.enterText(find.byKey(const Key('email')), testProfile.email);
    await tap(tester, 'submit');
    expect(api.resetCalls, 1);
    expect(store.activeProfile, isNull);
    expect(find.textContaining('Če je naslov primeren'), findsOneWidget);
  });

  testWidgets('recovery session shows new password form, never the map', (
    tester,
  ) async {
    await start(tester);
    await tester.pumpAndSettle();
    await store.completeRedirect(
      Uri.parse('si.eventradar://auth/recovery?code=one-time-code'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Shrani novo geslo'), findsOneWidget);
    expect(find.byType(RadarMapScreen), findsNothing);
    await tester.enterText(find.byKey(const Key('password')), testPassword);
    await tester.enterText(
      find.byKey(const Key('confirm-password')),
      testPassword,
    );
    await tap(tester, 'submit');
    expect(find.byType(RadarMapScreen), findsOneWidget);
  });

  testWidgets('missing configuration cannot authenticate', (tester) async {
    final unavailable = ProfileStore();
    await tester.pumpWidget(
      EventRadarApp(store: unavailable, loadMapTiles: false),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'submit');
    expect(find.textContaining('Prijava še ni povezana'), findsOneWidget);
    expect(find.byType(RadarMapScreen), findsNothing);
    unavailable.dispose();
  });

  testWidgets('password is concealed initially and can be revealed', (
    tester,
  ) async {
    await start(tester);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('password')),
              matching: find.byType(TextField),
            ),
          )
          .obscureText,
      isTrue,
    );
    await tap(tester, 'toggle-password');
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('password')),
              matching: find.byType(TextField),
            ),
          )
          .obscureText,
      isFalse,
    );
  });

  testWidgets(
    'Android initial zero viewport and small large-text signup do not overflow',
    (tester) async {
      tester.view.physicalSize = Size.zero;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await start(tester);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(320, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await tap(tester, 'switch-auth');
      await tap(tester, 'submit');
      expect(find.text('Uporabi vsaj 3 znake.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
