import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_config.dart';
import 'profile_store.dart';
import 'secure_auth_storage.dart';

class SupabaseAuthApi implements AuthApi {
  SupabaseAuthApi(this.client, this.storage);
  final SupabaseClient client;
  final SecureAuthStorage storage;

  RadarProfile? _profile(User? user) {
    if (user == null || user.emailConfirmedAt == null || user.email == null) {
      return null;
    }
    final metadata = user.userMetadata ?? {};
    final candidate =
        metadata['username'] ?? metadata['full_name'] ?? metadata['name'];
    final name = candidate is String && candidate.trim().isNotEmpty
        ? candidate.trim()
        : user.email!.split('@').first;
    return RadarProfile(id: user.id, username: name, email: user.email!);
  }

  @override
  Stream<AuthUpdate> get changes => client.auth.onAuthStateChange
      .where((event) => event.event != AuthChangeEvent.initialSession)
      .asyncMap((event) async {
        if (event.event == AuthChangeEvent.signedOut) {
          return const AuthUpdate(AuthEventKind.signedOut, null);
        }
        final recovery = event.event == AuthChangeEvent.passwordRecovery;
        if (recovery) await storage.setRecoveryPending(true);
        final session = event.session;
        return AuthUpdate(
          recovery
              ? AuthEventKind.recovery
              : event.event == AuthChangeEvent.signedIn
              ? AuthEventKind.signedIn
              : AuthEventKind.refreshed,
          session == null || session.isExpired ? null : _profile(session.user),
        );
      });

  Future<T> _request<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthException catch (error) {
      throw AuthFailure(authErrorMessage(error));
    }
  }

  @override
  Future<RadarProfile?> restore() => _request(() async {
    final session = client.auth.currentSession;
    if (session == null) return null;
    if (session.isExpired) await client.auth.refreshSession();
    // Never trust the user record recovered from local storage alone.
    return _profile((await client.auth.getUser()).user);
  });
  @override
  Future<RadarProfile?> signIn(String email, String password) =>
      _request(() async {
        final response = await client.auth.signInWithPassword(
          email: email,
          password: password,
        );
        return response.session == null ? null : _profile(response.user);
      });
  @override
  Future<RadarProfile?> signUp(
    String email,
    String password,
    String username,
  ) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
        emailRedirectTo: AuthConfig.callback,
      );
      return response.session == null ? null : _profile(response.user);
    } on AuthException catch (error) {
      if (error.code == 'user_already_exists' || error.code == 'email_exists') {
        return null;
      }
      throw AuthFailure(authErrorMessage(error));
    }
  }

  @override
  Future<void> signOut() =>
      _request(() => client.auth.signOut(scope: SignOutScope.local));
  @override
  Future<bool> signInWithGoogle() => _request(
    () => client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: AuthConfig.callback,
      authScreenLaunchMode: LaunchMode.externalApplication,
      queryParams: {'prompt': 'select_account'},
    ),
  );
  @override
  Future<void> sendReset(String email) => _request(
    () => client.auth.resetPasswordForEmail(
      email,
      redirectTo: AuthConfig.recoveryCallback,
    ),
  );
  @override
  Future<void> resendConfirmation(String email) => _request(() async {
    await client.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: AuthConfig.callback,
    );
  });
  @override
  Future<void> updatePassword(String password) => _request(() async {
    await client.auth.updateUser(UserAttributes(password: password));
  });
  @override
  Future<RadarProfile?> exchangeCode(String code) => _request(() async {
    await client.auth.exchangeCodeForSession(code);
    return _profile((await client.auth.getUser()).user);
  });
  @override
  Future<bool> readRecoveryPending() => storage.readRecoveryPending();
  @override
  Future<void> setRecoveryPending(bool value) =>
      storage.setRecoveryPending(value);
}

String authErrorMessage(AuthException error) => switch (error.code) {
  'email_not_confirmed' => 'Pred prijavo potrdi svoj e-poštni naslov.',
  'invalid_credentials' ||
  'user_not_found' ||
  'email_exists' ||
  'user_already_exists' => 'Prijava ni uspela. Preveri e-pošto in geslo.',
  'weak_password' => 'Izberi daljše, neuporabljeno geslo z vsaj 15 znaki.',
  'same_password' => 'Novo geslo mora biti drugačno od prejšnjega.',
  'over_request_rate_limit' || 'over_email_send_rate_limit' =>
    'Preveč poskusov. Počakaj nekaj časa in poskusi znova.',
  'reauthentication_needed' || 'reauthentication_not_valid' =>
    'Povezava ni več veljavna. Zahtevaj novo povezavo za ponastavitev.',
  'provider_disabled' ||
  'validation_failed' => 'Ta način prijave trenutno ni na voljo.',
  _ =>
    error.statusCode == '429'
        ? 'Preveč poskusov. Poskusi pozneje.'
        : 'Prijava ni uspela. Poskusi znova.',
};
