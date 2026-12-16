import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'location_source.dart';
import 'profile_store.dart';
import 'visuals.dart';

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
  final _map = MapController();
  static const _previewCenter = LatLng(46.0569, 14.5058);
  RadarLocation _location = const RadarLocation(LocationState.needsPermission);
  bool _locating = false;
  bool _mapReady = false;
  bool _tileError = false;
  int _tileRevision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _locate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _map.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_locating) _locate();
  }

  Future<void> _locate({bool requestPermission = false}) async {
    if (_locating) return;
    setState(() => _locating = true);
    final result = await widget.locationSource.locate(
      requestPermission: requestPermission,
    );
    if (!mounted) return;
    setState(() {
      _location = result;
      _locating = false;
    });
    if (result.point != null && _mapReady) _map.move(result.point!, 15.4);
  }

  void _locationAction() {
    if (_location.state == LocationState.deniedForever) {
      Geolocator.openAppSettings();
    } else if (_location.state == LocationState.disabled) {
      Geolocator.openLocationSettings();
    } else {
      _locate(requestPermission: true);
    }
  }

  void _zoom(double delta) => _map.move(
    _map.camera.center,
    (_map.camera.zoom + delta).clamp(3.0, 19.0),
  );

  Future<void> _openLink(String url) async {
    if (!await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        ) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Povezave ni mogoče odpreti.')),
      );
    }
  }

  void _profileSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: RadarColors.surface,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 4, 26, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stickman(tone: widget.profile.tone, size: 78),
              const SizedBox(height: 13),
              Text(
                widget.profile.username,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.profile.tone == AvatarTone.blue
                    ? 'Moder signal'
                    : 'Rožnat signal',
                style: TextStyle(color: RadarColors.tone(widget.profile.tone)),
              ),
              const SizedBox(height: 10),
              const Text(
                'Profil je shranjen na tej napravi.',
                style: TextStyle(color: RadarColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 24),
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
                        const SnackBar(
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
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _previewCenter,
                initialZoom: 14.3,
                minZoom: 3,
                maxZoom: 19,
                backgroundColor: const Color(0xFF0D1423),
                onMapReady: () {
                  _mapReady = true;
                  if (_location.point != null) {
                    _map.move(_location.point!, 15.4);
                  }
                },
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                if (widget.loadTiles)
                  ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      -.15945,
                      -.5364,
                      -.05415,
                      0,
                      211,
                      -.15945,
                      -.5364,
                      -.05415,
                      0,
                      220,
                      -.14882,
                      -.50064,
                      -.05054,
                      0,
                      224,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]),
                    child: TileLayer(
                      key: ValueKey(_tileRevision),
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'si.eventradar.eventradar',
                      maxNativeZoom: 19,
                      errorTileCallback: (_, _, _) {
                        if (!_tileError && mounted) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) setState(() => _tileError = true);
                          });
                        }
                      },
                    ),
                  ),
                if (ready && _location.point != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _location.point!,
                        width: 90,
                        height: 90,
                        child: Semantics(
                          label: 'Moja lokacija',
                          child: SignalDot(color: accent),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const Positioned(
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
                      RadarColors.background,
                      Color(0xE6080A14),
                      Color(0x00080A14),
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
                      const Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Brand(compact: true),
                        ),
                      ),
                      const SizedBox(width: 20),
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
                              color: const Color(0xFF161A2A),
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
                          ready ? 'POVEZAN S SVOJIM SVETOM' : 'RAZIŠČI OKOLICO',
                          color: accent,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Tvoj radar.',
                          style: TextStyle(
                            fontSize: 37,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ready ? accent : RadarColors.muted,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              ready ? 'Ti si tukaj' : 'Predogled · Ljubljana',
                              style: const TextStyle(
                                color: RadarColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_tileError)
                  Positioned(
                    top: 204,
                    left: 22,
                    right: 22,
                    child: GlassPanel(
                      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Zemljevid ni dosegljiv. Preveri povezavo.',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Ponovno naloži zemljevid',
                            icon: const Icon(Icons.refresh_rounded),
                            onPressed: () => setState(() {
                              _tileError = false;
                              _tileRevision++;
                            }),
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
                      const SizedBox(height: 9),
                      RoundControl(
                        icon: Icons.remove_rounded,
                        label: 'Pomanjšaj zemljevid',
                        onPressed: () => _zoom(-1),
                      ),
                      const SizedBox(height: 16),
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
                    accent: accent,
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
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.profile.username,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _locating ? 'Iščem tvoj signal …' : message,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      height: 1.5,
                                      color: RadarColors.muted,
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
                        const SizedBox(height: 17),
                        NeonButton(
                          label: action,
                          color: accent,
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => _openLink(
                          'https://www.openstreetmap.org/copyright',
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFB3B7C7),
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        child: const Text(
                          '© OpenStreetMap contributors',
                          style: TextStyle(fontSize: 10),
                        ),
                      ),
                    ],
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

class SignalDot extends StatelessWidget {
  const SignalDot({super.key, required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: .24),
            color.withValues(alpha: .04),
            Colors.transparent,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 47,
        height: 47,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: .35)),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 19,
          height: 19,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: .8), blurRadius: 18),
            ],
          ),
        ),
      ),
    ),
  );
}
