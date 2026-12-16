import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Both refresh tokens and PKCE verifiers use platform encrypted storage.
class SecureAuthStorage extends LocalStorage implements GotrueAsyncStorage {
  SecureAuthStorage(this.namespace, {FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();
  final String namespace;
  final FlutterSecureStorage _storage;
  String _key(String key) => 'eventradar.auth.$namespace.$key';
  @override
  Future<void> initialize() async {}
  @override
  Future<String?> accessToken() => _storage.read(key: _key('session'));
  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;
  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key('session'), value: persistSessionString);
  @override
  Future<void> removePersistedSession() =>
      _storage.delete(key: _key('session'));
  @override
  Future<String?> getItem({required String key}) =>
      _storage.read(key: _key('pkce.$key'));
  @override
  Future<void> setItem({required String key, required String value}) =>
      _storage.write(key: _key('pkce.$key'), value: value);
  @override
  Future<void> removeItem({required String key}) =>
      _storage.delete(key: _key('pkce.$key'));
  Future<bool> readRecoveryPending() async =>
      await _storage.read(key: _key('recovery')) == 'true';
  Future<void> setRecoveryPending(bool value) => value
      ? _storage.write(key: _key('recovery'), value: 'true')
      : _storage.delete(key: _key('recovery'));
}
