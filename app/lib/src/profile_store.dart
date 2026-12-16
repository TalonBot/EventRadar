import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Legacy profile field, retained to read existing local accounts.
// The visible character and location signal now follow RadarPalette.signal.
enum AvatarTone { blue, pink }

@immutable
class RadarProfile {
  const RadarProfile({required this.username, required this.tone});
  final String username;
  final AvatarTone tone;
  Map<String, String> toJson() => {'username': username, 'tone': tone.name};
}

/// Local prototype profiles. This is intentionally not an authentication layer.
class ProfileStore extends ChangeNotifier {
  ProfileStore(this._preferences) {
    try {
      final saved = jsonDecode(_preferences.getString('profiles') ?? '[]');
      for (final entry in saved as List) {
        final username = entry['username'] as String;
        final tone = AvatarTone.values.byName(entry['tone'] as String);
        _profiles.add(RadarProfile(username: username, tone: tone));
      }
    } on Object {
      _profiles.clear();
    }
    final active = _preferences.getString('activeProfile');
    _activeProfile = _find(active ?? '');
  }

  final SharedPreferences _preferences;
  final List<RadarProfile> _profiles = [];
  RadarProfile? _activeProfile;
  RadarProfile? get activeProfile => _activeProfile;

  RadarProfile? _find(String username) {
    for (final profile in _profiles) {
      if (profile.username.toLowerCase() == username.toLowerCase()) {
        return profile;
      }
    }
    return null;
  }

  static String? validateUsername(String? input) {
    final name = input?.trim() ?? '';
    if (name.isEmpty) return 'Vpiši uporabniško ime.';
    if (name.length < 3) return 'Uporabi vsaj 3 znake.';
    if (name.length > 20) return 'Uporabi največ 20 znakov.';
    if (!RegExp(r'^[a-zA-Z0-9čšžČŠŽ._-]+$').hasMatch(name)) {
      return 'Uporabi črke, številke, piko, _ ali -.';
    }
    return null;
  }

  Future<String?> create(
    String username, [
    AvatarTone tone = AvatarTone.blue,
  ]) async {
    username = username.trim();
    final invalid = validateUsername(username);
    if (invalid != null) return invalid;
    if (_find(username) != null) return 'To ime že ima profil. Prijavi se.';
    final profile = RadarProfile(username: username, tone: tone);
    final updated = [..._profiles, profile];
    if (!await _preferences.setString(
      'profiles',
      jsonEncode(updated.map((p) => p.toJson()).toList()),
    )) {
      return 'Profila ni bilo mogoče shraniti. Poskusi znova.';
    }
    _profiles.add(profile);
    return _activate(profile);
  }

  Future<String?> signIn(String username) async {
    final profile = _find(username.trim());
    if (profile == null) {
      return 'Tega profila še ni na tej napravi. Ustvari račun.';
    }
    return _activate(profile);
  }

  Future<String?> _activate(RadarProfile profile) async {
    if (!await _preferences.setString('activeProfile', profile.username)) {
      return 'Prijava se ni shranila. Poskusi znova.';
    }
    _activeProfile = profile;
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    if (!await _preferences.remove('activeProfile')) {
      throw StateError('Odjava ni uspela. Poskusi znova.');
    }
    _activeProfile = null;
    notifyListeners();
  }
}
