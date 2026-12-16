import 'dart:async';

import 'package:app_links/app_links.dart';

import 'profile_store.dart';

/// Only our two code-based PKCE callbacks are forwarded to authentication.
class AuthLinks {
  AuthLinks(this.store);
  final ProfileStore store;
  final _links = AppLinks();
  final _seen = <Uri>[];
  StreamSubscription<Uri>? _subscription;
  Future<void> start() async {
    _subscription = _links.uriLinkStream.listen(
      _receive,
      onError: (Object _) {},
    );
    final initial = await _links.getInitialLink();
    if (initial != null) _receive(initial);
  }

  void _receive(Uri uri) {
    if (!AuthRules.acceptsCallback(uri) || _seen.contains(uri)) return;
    _seen.add(uri);
    if (_seen.length > 32) _seen.removeAt(0);
    unawaited(store.completeRedirect(uri));
  }

  Future<void> dispose() async => _subscription?.cancel();
}
