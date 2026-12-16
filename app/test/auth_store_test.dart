import 'dart:async';

import 'package:eventradar/src/auth_config.dart';
import 'package:eventradar/src/profile_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'old preferences cannot grant access without backend configuration',
    () async {
      SharedPreferences.setMockInitialValues({
        'activeProfile': 'Tilen',
        'profiles': '[{"username":"Tilen","tone":"blue"}]',
      });
      final store = ProfileStore();
      expect(store.activeProfile, isNull);
      expect(
        (await store.signIn('tilen@example.com', testPassword)).succeeded,
        isFalse,
      );
      expect(store.activeProfile, isNull);
      store.dispose();
    },
  );
  test('missing or privileged API configuration is rejected', () {
    expect(const AuthConfig.environment().valid, isFalse);
    for (final config in [
      const AuthConfig(
        url: 'http://example.supabase.co',
        publishableKey: 'sb_publishable_testtesttesttest',
      ),
      const AuthConfig(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_secret_do_not_use',
      ),
      const AuthConfig(
        url: 'https://user:password@example.supabase.co',
        publishableKey: 'sb_publishable_testtesttesttest',
      ),
    ]) {
      expect(config.valid, isFalse);
    }
    expect(
      const AuthConfig(
        url: 'https://example.supabase.co',
        publishableKey: 'sb_publishable_testtesttesttest',
      ).valid,
      isTrue,
    );
  });
  test(
    'long passphrases work; short, whitespace and over-72-byte passwords fail',
    () {
      expect(AuthRules.password(testPassword), isNull);
      for (final password in ['short', ' ' * 20, 'a' * 73, '😀' * 20]) {
        expect(AuthRules.password(password), isNotNull);
      }
      expect(AuthRules.password('ž' * 36), isNull);
      expect(AuthRules.password('ž' * 37), isNotNull);
    },
  );
  test('signup validates before contacting backend and confirmation grants no session', () async {
    final api = FakeAuthApi();
    final store = ProfileStore(api: api);
    await store.ready;
    expect(
      (await store.create('Tilen', 'not-an-email', testPassword)).succeeded,
      isFalse,
    );
    expect(
      (await store.create('Tilen', testProfile.email, 'short')).succeeded,
      isFalse,
    );
    expect(api.signUpCalls, 0);
    expect(
      (await store.create('Tilen', testProfile.email, testPassword)).succeeded,
      isTrue,
    );
    expect(store.activeProfile, isNull);
    store.dispose();
    await api.dispose();
  });
  test('failed restore cannot trust a cached profile', () async {
    final api = FakeAuthApi(profile: testProfile)..failRestore = true;
    final store = ProfileStore(api: api);
    await store.ready;
    expect(store.activeProfile, isNull);
    expect(store.error, isNotNull);
    store.dispose();
    await api.dispose();
  });
  test('recovery requires a verified code; unknown routes and implicit tokens are ignored', () async {
    final api = FakeAuthApi();
    final store = ProfileStore(api: api);
    await store.ready;
    for (final url in [
      'https://evil.example/auth?code=stolen',
      'si.eventradar://other/recovery?code=x',
      'si.eventradar://auth/callback#access_token=forged',
      'si.eventradar://auth/unknown?code=x',
    ]) {
      await store.completeRedirect(Uri.parse(url));
    }
    expect(api.exchangeCalls, 0);
    expect(store.activeProfile, isNull);
    expect((await store.updatePassword(testPassword)).succeeded, isFalse);
    await store.completeRedirect(
      Uri.parse('si.eventradar://auth/recovery?code=verified-code'),
    );
    expect(store.recovering, isTrue);
    expect(store.activeProfile, isNull);
    expect(api.pending, isTrue);
    expect((await store.updatePassword(testPassword)).succeeded, isTrue);
    expect(store.activeProfile?.id, testProfile.id);
    expect(api.pending, isFalse);
    store.dispose();
    await api.dispose();
  });
  test('restarting during password recovery keeps the map gated', () async {
    final api = FakeAuthApi(profile: testProfile, pending: true);
    final store = ProfileStore(api: api);
    await store.ready;
    expect(store.recovering, isTrue);
    expect(store.activeProfile, isNull);
    await store.signOut();
    expect(api.pending, isFalse);
    expect(store.activeProfile, isNull);
    store.dispose();
    await api.dispose();
  });
  test('sign-out invalidates a delayed restore', () async {
    final completer = Completer<RadarProfile?>();
    final api = DelayedRestore(completer.future);
    final store = ProfileStore(api: api);
    await Future<void>.delayed(Duration.zero);
    await store.signOut();
    completer.complete(testProfile);
    await store.ready;
    expect(store.activeProfile, isNull);
    store.dispose();
    await api.dispose();
  });
  test('an OAuth exchange cannot expose an intermediate SDK session before verification', () async {
    final result = Completer<RadarProfile?>();
    final api = DelayedExchange(result.future);
    final store = ProfileStore(api: api);
    await store.ready;
    final callback = store.completeRedirect(
      Uri.parse('si.eventradar://auth/callback?code=one-time'),
    );
    api.events.add(const AuthUpdate(AuthEventKind.signedIn, testProfile));
    expect(store.activeProfile, isNull);
    result.completeError(const AuthFailure('Invalid server session'));
    await callback;
    expect(store.activeProfile, isNull);
    expect(store.error, isNotNull);
    store.dispose();
    await api.dispose();
  });
}

class DelayedRestore extends FakeAuthApi {
  DelayedRestore(this.result);
  final Future<RadarProfile?> result;
  @override
  Future<RadarProfile?> restore() => result;
}

class DelayedExchange extends FakeAuthApi {
  DelayedExchange(this.result);
  final Future<RadarProfile?> result;
  @override
  Future<RadarProfile?> exchangeCode(String code) => result;
}
