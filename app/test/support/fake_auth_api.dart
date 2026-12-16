import 'dart:async';

import 'package:eventradar/src/profile_store.dart';

const testProfile = RadarProfile(
  id: 'server-user-id',
  username: 'Tilen',
  email: 'tilen@example.com',
);
const testPassword = 'correct horse battery staple';

/// Test-only server double. Never imported by production code.
class FakeAuthApi implements AuthApi {
  FakeAuthApi({this.profile, this.pending = false});
  RadarProfile? profile;
  bool pending;
  bool confirmationRequired = true;
  bool googleOpened = false;
  bool failRestore = false;
  String? submittedPassword;
  int signInCalls = 0, resetCalls = 0, signUpCalls = 0, exchangeCalls = 0;
  final events = StreamController<AuthUpdate>.broadcast(sync: true);
  @override
  Stream<AuthUpdate> get changes => events.stream;
  @override
  Future<RadarProfile?> restore() async {
    if (failRestore) throw const AuthFailure('No verified session');
    return profile;
  }

  @override
  Future<RadarProfile?> signIn(String email, String password) async {
    signInCalls++;
    submittedPassword = password;
    if (password != testPassword) {
      throw const AuthFailure('Prijava ni uspela. Preveri e-pošto in geslo.');
    }
    profile = testProfile;
    events.add(AuthUpdate(AuthEventKind.signedIn, profile));
    return profile;
  }

  @override
  Future<RadarProfile?> signUp(
    String email,
    String password,
    String username,
  ) async {
    signUpCalls++;
    submittedPassword = password;
    return confirmationRequired ? null : testProfile;
  }

  @override
  Future<void> signOut() async {
    profile = null;
    events.add(const AuthUpdate(AuthEventKind.signedOut, null));
  }

  @override
  Future<bool> signInWithGoogle() async {
    googleOpened = true;
    return true;
  }

  @override
  Future<void> sendReset(String email) async {
    resetCalls++;
  }

  @override
  Future<void> resendConfirmation(String email) async {}
  @override
  Future<void> updatePassword(String password) async {
    submittedPassword = password;
  }

  @override
  Future<RadarProfile?> exchangeCode(String code) async {
    exchangeCalls++;
    return testProfile;
  }

  @override
  Future<bool> readRecoveryPending() async => pending;
  @override
  Future<void> setRecoveryPending(bool value) async {
    pending = value;
  }

  Future<void> dispose() => events.close();
}
