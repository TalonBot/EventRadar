import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

@immutable
class RadarProfile {
  const RadarProfile({
    required this.id,
    required this.username,
    required this.email,
  });
  final String id, username, email;
}

enum AuthEventKind { signedIn, signedOut, recovery, refreshed }

class AuthUpdate {
  const AuthUpdate(this.kind, this.profile);
  final AuthEventKind kind;
  final RadarProfile? profile;
}

/// Only verified server sessions may supply profiles. No local account fallback.
abstract interface class AuthApi {
  Stream<AuthUpdate> get changes;
  Future<RadarProfile?> restore();
  Future<RadarProfile?> signIn(String email, String password);
  Future<RadarProfile?> signUp(String email, String password, String username);
  Future<void> signOut();
  Future<bool> signInWithGoogle();
  Future<void> sendReset(String email);
  Future<void> resendConfirmation(String email);
  Future<void> updatePassword(String password);
  Future<RadarProfile?> exchangeCode(String code);
  Future<bool> readRecoveryPending();
  Future<void> setRecoveryPending(bool value);
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

class AuthResult {
  const AuthResult({this.error, this.message});
  final String? error, message;
  bool get succeeded => error == null;
}

abstract final class AuthRules {
  static const minimumPasswordLength = 15;
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Vpiši e-poštni naslov.';
    if (email.length > 254 ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Vpiši veljaven e-poštni naslov.';
    }
    return null;
  }

  static String? username(String? value) {
    final name = value?.trim() ?? '';
    if (name.length < 3) return 'Uporabi vsaj 3 znake.';
    if (name.length > 20) return 'Uporabi največ 20 znakov.';
    if (!RegExp(r'^[a-zA-Z0-9čšžČŠŽ._-]+$').hasMatch(name)) {
      return 'Uporabi črke, številke, piko, _ ali -.';
    }
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.runes.length < minimumPasswordLength) {
      return 'Uporabi vsaj 15 znakov.';
    }
    if (utf8.encode(password).length > 72) {
      return 'Geslo lahko vsebuje največ 72 bajtov UTF-8.';
    }
    if (password.trim().isEmpty) {
      return 'Geslo ne sme vsebovati samo presledkov.';
    }
    return null;
  }

  static bool acceptsCallback(Uri uri) =>
      uri.scheme == 'si.eventradar' &&
      uri.host == 'auth' &&
      uri.userInfo.isEmpty &&
      !uri.hasPort &&
      uri.fragment.isEmpty &&
      (uri.path == '/callback' || uri.path == '/recovery');
}

class ProfileStore extends ChangeNotifier {
  ProfileStore({AuthApi? api, this.setupMessage}) : _api = api {
    if (api == null) return;
    _restoring = true;
    _subscription = api.changes.listen(
      _onAuthUpdate,
      onError: (Object _) {
        _error = 'Prijava je potekla ali povezava ni uspela. Prijavi se znova.';
        _profile = null;
        _notify();
      },
    );
    ready = _restore();
  }
  final AuthApi? _api;
  final String? setupMessage;
  StreamSubscription<AuthUpdate>? _subscription;
  Future<void> ready = Future.value();
  RadarProfile? _profile;
  bool _restoring = false,
      _recovering = false,
      _disposed = false,
      _busy = false;
  bool _redirecting = false;
  int _revision = 0;
  String? _error;
  String? get error => _error;
  bool get configured => _api != null;
  bool get restoring => _restoring;
  bool get recovering => _recovering;
  bool get busy => _busy;
  RadarProfile? get activeProfile =>
      _recovering || _restoring || _redirecting ? null : _profile;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _restore() async {
    final revision = _revision;
    try {
      final pending = await _api!.readRecoveryPending();
      final profile = await _api.restore();
      if (_disposed || revision != _revision) return;
      _recovering = pending && profile != null;
      _profile = profile;
    } on Object {
      if (revision == _revision) {
        _profile = null;
        _error = 'Seje ni bilo mogoče preveriti. Prijavi se znova.';
      }
    } finally {
      _restoring = false;
      _notify();
    }
  }

  void _onAuthUpdate(AuthUpdate event) {
    if (_redirecting && event.kind != AuthEventKind.signedOut) {
      if (event.kind == AuthEventKind.recovery) _recovering = true;
      return;
    }
    // A background refresh must not bypass verification of a restored session.
    if (_restoring && event.kind == AuthEventKind.refreshed) return;
    _revision++;
    _profile = event.profile;
    if (event.kind == AuthEventKind.signedOut) {
      _recovering = false;
    } else if (event.kind == AuthEventKind.recovery) {
      _recovering = true;
    }
    _restoring = false;
    _error = null;
    _notify();
  }

  Future<AuthResult> _run(
    Future<AuthResult> Function(AuthApi api) action,
  ) async {
    if (_api == null) {
      return const AuthResult(error: 'Prijava še ni povezana s strežnikom.');
    }
    if (_busy || _restoring) {
      return const AuthResult(error: 'Počakaj, da se trenutni korak zaključi.');
    }
    _busy = true;
    _error = null;
    _notify();
    try {
      return await action(_api);
    } on AuthFailure catch (error) {
      return AuthResult(error: error.message);
    } on Object {
      return const AuthResult(
        error: 'Povezava ni uspela. Preveri internet in poskusi znova.',
      );
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<AuthResult> signIn(String email, String password) {
    final invalid = AuthRules.email(email);
    if (invalid != null) return Future.value(AuthResult(error: invalid));
    if (password.isEmpty) {
      return Future.value(const AuthResult(error: 'Vpiši geslo.'));
    }
    return _run((api) async {
      final profile = await api.signIn(email.trim(), password);
      if (profile == null) {
        return const AuthResult(
          error: 'Prijava ni uspela. Preveri podatke in potrdi e-pošto.',
        );
      }
      await api.setRecoveryPending(false);
      _recovering = false;
      _profile = profile;
      return const AuthResult();
    });
  }

  Future<AuthResult> create(String username, String email, String password) {
    final invalid =
        AuthRules.username(username) ??
        AuthRules.email(email) ??
        AuthRules.password(password);
    if (invalid != null) return Future.value(AuthResult(error: invalid));
    return _run((api) async {
      _profile = await api.signUp(email.trim(), password, username.trim());
      return const AuthResult(
        message: 'Preveri e-pošto in potrdi račun. Če račun že obstaja, se prijavi ali ponastavi geslo.',
      );
    });
  }

  Future<AuthResult> signInWithGoogle() => _run((api) async {
    if (!await api.signInWithGoogle()) {
      return const AuthResult(
        error: 'Brskalnika ni bilo mogoče odpreti. Poskusi znova.',
      );
    }
    return const AuthResult(
      message:
          'Nadaljuj prijavo v brskalniku. Po potrditvi se vrneš v EventRadar.',
    );
  });
  Future<AuthResult> sendReset(String email) =>
      _emailAction(email, (api) => api.sendReset(email.trim()));
  Future<AuthResult> resendConfirmation(String email) =>
      _emailAction(email, (api) => api.resendConfirmation(email.trim()));
  Future<AuthResult> _emailAction(
    String email,
    Future<void> Function(AuthApi) action,
  ) {
    final invalid = AuthRules.email(email);
    if (invalid != null) return Future.value(AuthResult(error: invalid));
    return _run((api) async {
      await action(api);
      return const AuthResult(
        message: 'Če je naslov primeren za ta korak, prejmeš povezavo po e-pošti. Preveri tudi neželeno pošto.',
      );
    });
  }

  Future<AuthResult> updatePassword(String password) {
    final invalid = AuthRules.password(password);
    if (invalid != null) return Future.value(AuthResult(error: invalid));
    if (!_recovering || _profile == null) {
      return Future.value(
        const AuthResult(
          error: 'Odpri veljavno povezavo za ponastavitev gesla iz e-pošte.',
        ),
      );
    }
    return _run((api) async {
      await api.updatePassword(password);
      await api.setRecoveryPending(false);
      _recovering = false;
      return const AuthResult(message: 'Geslo je posodobljeno.');
    });
  }

  Future<void> signOut() async {
    if (_api == null) return;
    await _api.signOut();
    await _api.setRecoveryPending(false);
    _revision++;
    _profile = null;
    _recovering = false;
    _notify();
  }

  Future<void> completeRedirect(Uri uri) async {
    if (_api == null || _redirecting || !AuthRules.acceptsCallback(uri)) return;
    final code = uri.queryParameters['code'];
    if (code == null ||
        code.isEmpty ||
        uri.queryParameters.containsKey('error')) {
      _error = 'Povezava je neveljavna ali je potekla. Zahtevaj novo povezavo.';
      _notify();
      return;
    }
    final wasRecovering = _recovering;
    final isRecovery = uri.path == '/recovery';
    final revision = ++_revision;
    _redirecting = true;
    if (isRecovery) _recovering = true;
    _notify();
    try {
      final profile = await _api.exchangeCode(code);
      if (revision != _revision || _disposed) return;
      if (profile == null) {
        throw const AuthFailure('Računa ni bilo mogoče potrditi.');
      }
      _profile = profile;
      if (isRecovery || _recovering) {
        _recovering = true;
        await _api.setRecoveryPending(true);
      }
      _error = null;
    } on Object {
      _profile = null;
      _recovering = wasRecovering;
      _error = 'Povezava je neveljavna ali je potekla. Zahtevaj novo povezavo na tej napravi.';
    } finally {
      _redirecting = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
