import 'dart:convert';

import 'package:eventradar/src/auth_config.dart';
import 'package:eventradar/src/profile_store.dart';
import 'package:eventradar/src/secure_auth_storage.dart';
import 'package:eventradar/src/supabase_auth_api.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> user({bool confirmed = true}) => {
  'id': 'server-id',
  'aud': 'authenticated',
  'role': 'authenticated',
  'email': 'tilen@example.com',
  'created_at': '2026-12-16T00:00:00Z',
  if (confirmed) 'email_confirmed_at': '2026-12-16T00:00:00Z',
  'app_metadata': {'provider': 'email'},
  'user_metadata': {'username': 'Tilen'},
};
String token() {
  String encode(Map<String, dynamic> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode({'sub': 'server-id', 'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600})}.test-signature';
}

Map<String, dynamic> session({bool confirmed = true}) => {
  'access_token': token(),
  'refresh_token': 'test-refresh-token',
  'token_type': 'bearer',
  'expires_in': 3600,
  'user': user(confirmed: confirmed),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SecureAuthStorage storage;
  late SupabaseClient client;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage = SecureAuthStorage('tests');
  });
  tearDown(() async {
    await client.dispose();
  });
  SupabaseAuthApi create(Future<http.Response> Function(http.Request) handler) {
    client = SupabaseClient(
      'https://example.supabase.co',
      'sb_publishable_testtesttesttest',
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.pkce,
        pkceAsyncStorage: storage,
      ),
      httpClient: MockClient(handler),
    );
    return SupabaseAuthApi(client, storage);
  }

  test('password sign-in uses HTTPS server token grant; wrong password never creates a session', () async {
    final api = create((request) async {
      expect(request.url.scheme, 'https');
      expect(request.url.path, '/auth/v1/token');
      expect(request.url.queryParameters['grant_type'], 'password');
      expect(jsonDecode(request.body)['password'], 'incorrect');
      return http.Response(
        jsonEncode({
          'code': 'invalid_credentials',
          'msg': 'Private server details',
        }),
        400,
      );
    });
    await expectLater(
      api.signIn('tilen@example.com', 'incorrect'),
      throwsA(
        isA<AuthFailure>().having(
          (e) => e.message,
          'message',
          isNot(contains('Private')),
        ),
      ),
    );
    expect(client.auth.currentSession, isNull);
  });
  test('signup creates PKCE challenge and waits for confirmation', () async {
    final api = create((request) async {
      expect(request.url.path, '/auth/v1/signup');
      expect(request.url.queryParameters['redirect_to'], AuthConfig.callback);
      final body = jsonDecode(request.body);
      expect(body['code_challenge_method'], 's256');
      expect(body['code_challenge'], isNotEmpty);
      expect(body['data'], {'username': 'Tilen'});
      return http.Response(jsonEncode(user(confirmed: false)), 200);
    });
    expect(
      await api.signUp(
        'tilen@example.com',
        'correct horse battery staple',
        'Tilen',
      ),
      isNull,
    );
    expect(client.auth.currentSession, isNull);
  });
  test('unconfirmed users do not become app profiles even if server returns a token', () async {
    final api = create(
      (_) async => http.Response(jsonEncode(session(confirmed: false)), 200),
    );
    expect(
      await api.signIn('tilen@example.com', 'correct horse battery staple'),
      isNull,
    );
  });
  test(
    'restore checks the user with the server, not just stored session metadata',
    () async {
      var fetchedUser = false;
      final api = create((request) async {
        if (request.url.path == '/auth/v1/user') {
          fetchedUser = true;
          return http.Response(
            jsonEncode({'code': 'session_not_found', 'msg': 'Session revoked'}),
            401,
          );
        }
        return http.Response(jsonEncode(session()), 200);
      });
      expect(
        (await api.signIn(
          'tilen@example.com',
          'correct horse battery staple',
        ))?.id,
        'server-id',
      );
      await expectLater(api.restore(), throwsA(isA<AuthFailure>()));
      expect(fetchedUser, isTrue);
    },
  );
  test('Google authorization URL contains PKCE and exact callback without client secret', () async {
    create((_) async => http.Response('{}', 200));
    final result = await client.auth.getOAuthSignInUrl(
      provider: OAuthProvider.google,
      redirectTo: AuthConfig.callback,
    );
    final uri = Uri.parse(result.url);
    expect(uri.queryParameters['provider'], 'google');
    expect(uri.queryParameters['redirect_to'], AuthConfig.callback);
    expect(uri.queryParameters['code_challenge_method'], 's256');
    expect(uri.queryParameters['code_challenge'], isNotEmpty);
    expect(uri.queryParameters.containsKey('client_secret'), isFalse);
  });
  test(
    'session, recovery flag and PKCE use project-scoped secure storage',
    () async {
      create((_) async => http.Response('{}', 200));
      await storage.persistSession('test-session');
      await storage.setItem(key: 'verifier', value: 'test-verifier');
      await storage.setRecoveryPending(true);
      expect(await storage.accessToken(), 'test-session');
      expect(await storage.getItem(key: 'verifier'), 'test-verifier');
      expect(await storage.readRecoveryPending(), isTrue);
      expect(await SecureAuthStorage('another-project').accessToken(), isNull);
      await storage.removePersistedSession();
      expect(await storage.hasAccessToken(), isFalse);
    },
  );
}
