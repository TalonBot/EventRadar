import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'location_source.dart';
import 'profile_store.dart';
import 'visuals.dart';
import 'appearance.dart';
import 'cartoon_map.dart';

class RadarMapScreen extends StatefulWidget {
  const RadarMapScreen({
    super.key,
    required this.profile,
    required this.store,
    required this.locationSource,
    this.loadTiles = true,
  });
  final RadarProfile profile;
  final ProfileStore store;
  final LocationSource locationSource;
  final bool loadTiles;
  @override
  State<RadarMapScreen> createState() => _RadarMapScreenState();
}

class _RadarMapScreenState extends State<RadarMapScreen>
    with WidgetsBindingObserver {
  final _map = CartoonMapController();
  RadarLocation _location = RadarLocation(LocationState.needsPermission);
  bool _locating = false;
  bool _followUser = true;
  bool _foreground = true;
  StreamSubscription<RadarLocation>? _positionSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _locate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionSubscription?.cancel();
    _map.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      if (!_locating) _locate();
    }
    if (state == AppLifecycleState.paused) {
      _foreground = false;
      _positionSubscription?.cancel();
      _positionSubscription = null;
    }
  }

  Future<void> _locate({bool requestPermission = false}) async {
    if (_locating) return;
    setState(() => _locating = true);
    final result = await widget.locationSource.locate(
      requestPermission: requestPermission,
    );
    if (!mounted) return;
    if (!_foreground) {
      setState(() => _locating = false);
      return;
    }
    setState(() {
      _location = result;
      _locating = false;
    });
    if (result.point != null && _followUser) _map.centerOn(result.point!);
    if (result.state == LocationState.ready && _positionSubscription == null) {
      _positionSubscription = widget.locationSource.watch().listen(
        (fix) {
          if (!mounted) return;
          setState(() => _location = fix);
          if (_followUser && fix.point != null) _map.centerOn(fix.point!);
        },
        onError: (Object error) {
          if (mounted) {
            setState(
              () => _location = const RadarLocation(LocationState.unavailable),
            );
          }
        },
      );
    }
  }

  void _locationAction() {
    _followUser = true;
    if (_location.state == LocationState.deniedForever) {
      Geolocator.openAppSettings();
    } else if (_location.state == LocationState.disabled) {
      Geolocator.openLocationSettings();
    } else {
      _locate(requestPermission: true);
    }
  }

  void _zoom(double delta) => _map.zoom(delta);

  Future<void> _openLink(String url) async {
    if (!await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        ) &&
        mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Povezave ni mogoče odpreti.')));
    }
  }

  void _profileSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.palette.surface,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(26, 4, 26, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stickman(tone: widget.profile.tone, size: 78),
              SizedBox(height: 13),
              Text(
                widget.profile.username,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 5),
              Text(
                widget.profile.tone == AvatarTone.blue
                    ? 'Moder signal'
                    : 'Rožnat signal',
                style: TextStyle(color: RadarColors.tone(widget.profile.tone)),
              ),
              SizedBox(height: 10),
              Text(
                'Profil je shranjen na tej napravi.',
                style: TextStyle(color: context.palette.muted, fontSize: 12),
              ),
              SizedBox(height: 24),
              NeonButton(
                label: 'Odjavi se',
                icon: Icons.logout_rounded,
                onPressed: () async {
                  Navigator.pop(sheetContext);
                  try {
                    await widget.store.signOut();
                  } on Object {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Odjava ni uspela. Poskusi znova.'),
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = RadarColors.tone(widget.profile.tone);
    final ready = _location.state == LocationState.ready;
    final (message, action) = switch (_location.state) {
      LocationState.ready => (
        'Tvoj signal je na zemljevidu.',
        'Osveži mojo lokacijo',
      ),
      LocationState.needsPermission => (
        'Dovoli lokacijo in poišči svoj signal.',
        'Pokaži mojo lokacijo',
      ),
      LocationState.denied => (
        'Lokacija je izključena. Zemljevid lahko še vedno raziskuješ.',
        'Dovoli lokacijo',
      ),
      LocationState.deniedForever => (
        'Dostop do lokacije omogoči v nastavitvah aplikacije.',
        'Odpri nastavitve',
      ),
      LocationState.disabled => (
        'Za svoj signal vključi lokacijo naprave.',
        'Vključi lokacijo',
      ),
      LocationState.unavailable => (
        'Lokacije še ni mogoče določiti. Poskusi znova.',
        'Poskusi znova',
      ),
    };
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CartoonMap(
              controller: _map,
              palette: context.palette,
              location: ready ? _location.point : null,
              locationColor: accent,
              nativeEnabled: widget.loadTiles,
              onUserGesture: () => _followUser = false,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 265,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.palette.background,
                      context.palette.background.withValues(alpha: .88),
                      context.palette.background.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: 15,
                  left: 22,
                  right: 22,
                  child: Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Brand(compact: true),
                        ),
                      ),
                      ThemePickerButton(),
                      SizedBox(width: 8),
                      Semantics(
                        label: 'Odpri profil',
                        button: true,
                        child: InkWell(
                          onTap: _profileSheet,
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: context.palette.surface,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: accent.withValues(alpha: .5),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Stickman(
                              tone: widget.profile.tone,
                              size: 31,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 91,
                  left: 26,
                  right: 26,
                  child: IgnorePointer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(
                          'TVOJE MESTO V NOVI DIMENZIJI',
                          color: context.palette.accent,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Tvoj svet.',
                          style: TextStyle(
                            fontSize: 37,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.6,
                          ),
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ready ? accent : context.palette.muted,
                              ),
                            ),
                            SizedBox(width: 7),
                            Text(
                              ready ? 'Ti si tukaj' : 'Predogled · Ljubljana',
                              style: TextStyle(
                                color: context.palette.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 220,
                  left: 22,
                  child: ListenableBuilder(
                    listenable: _map,
                    builder: (context, _) => Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: context.palette.surface,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: context.palette.line),
                          ),
                          child: TextButton(
                            key: Key('map-perspective'),
                            onPressed: _map.togglePerspective,
                            child: Text(
                              _map.is3D ? '3D' : '2D',
                              style: TextStyle(
                                color: context.palette.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        RoundControl(
                          icon: Icons.explore_outlined,
                          label: 'Usmeri proti severu',
                          onPressed: _map.north,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 22,
                  bottom: 252,
                  child: Column(
                    children: [
                      RoundControl(
                        icon: Icons.add_rounded,
                        label: 'Povečaj zemljevid',
                        onPressed: () => _zoom(1),
                      ),
                      SizedBox(height: 9),
                      RoundControl(
                        icon: Icons.remove_rounded,
                        label: 'Pomanjšaj zemljevid',
                        onPressed: () => _zoom(-1),
                      ),
                      SizedBox(height: 16),
                      RoundControl(
                        icon: Icons.my_location_rounded,
                        label: 'Centriraj mojo lokacijo',
                        color: accent,
                        onPressed: _locating ? null : _locationAction,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 37,
                  child: GlassPanel(
                    accent: context.palette.accent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: .07),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Stickman(
                                tone: widget.profile.tone,
                                size: 36,
                              ),
                            ),
                            SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.profile.username,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    _locating ? 'Iščem tvoj signal …' : message,
                                    style: TextStyle(
                                      fontSize: 11,
                                      height: 1.5,
                                      color: context.palette.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (ready)
                              Icon(
                                Icons.sensors_rounded,
                                color: accent,
                                size: 25,
                              ),
                          ],
                        ),
                        SizedBox(height: 17),
                        NeonButton(
                          label: action,
                          color: context.palette.accent,
                          icon: Icons.near_me_rounded,
                          busy: _locating,
                          onPressed: _locationAction,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 15,
                  right: 15,
                  bottom: 0,
                  child: Center(
                    child: TextButton(
                      onPressed: () =>
                          _openLink('https://openfreemap.org/quick_start/'),
                      style: TextButton.styleFrom(
                        foregroundColor: context.palette.muted,
                        minimumSize: Size(0, 32),
                        padding: EdgeInsets.symmetric(horizontal: 6),
                      ),
                      child: Text(
                        '© OpenStreetMap contributors · OpenMapTiles · OpenFreeMap',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 9),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
