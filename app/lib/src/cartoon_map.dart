import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' as geo;
import 'package:maplibre_gl/maplibre_gl.dart' as ml;

import 'appearance.dart';
import 'building_units.dart';
import 'cartoon_style.dart';
import 'events.dart';
import 'event_area.dart';
import 'visuals.dart';

const cartoonPreviewCenter = geo.LatLng(46.0514, 14.5060);

class CartoonMapController extends ChangeNotifier {
  ml.MapLibreMapController? _native;
  ml.CameraPosition? _lastCamera;
  geo.LatLng? _requestedCenter;
  bool _is3D = true;
  bool _disposed = false;
  bool get is3D => _is3D;
  ml.CameraPosition get camera =>
      _native?.cameraPosition ??
      _lastCamera ??
      ml.CameraPosition(
        target: ml.LatLng(
          _requestedCenter?.latitude ?? cartoonPreviewCenter.latitude,
          _requestedCenter?.longitude ?? cartoonPreviewCenter.longitude,
        ),
        zoom: 16.7,
        tilt: _is3D ? 55 : 0,
        bearing: -25,
      );

  void attach(ml.MapLibreMapController controller) {
    _native = controller;
  }

  void detach(ml.MapLibreMapController? controller) {
    if (_native == controller) {
      _lastCamera = _native?.cameraPosition ?? _lastCamera;
      _native = null;
    }
  }

  Future<void> _animate(ml.CameraPosition position) async {
    _lastCamera = position;
    if (_disposed || _native == null) return;
    try {
      await _native!.animateCamera(
        ml.CameraUpdate.newCameraPosition(position),
        duration: const Duration(milliseconds: 650),
      );
    } on PlatformException {
      /* The platform view may have just been replaced. */
    }
  }

  Future<void> centerOn(geo.LatLng point) {
    _requestedCenter = point;
    final old = camera;
    return _animate(
      ml.CameraPosition(
        target: ml.LatLng(point.latitude, point.longitude),
        zoom: old.zoom < 16.7 ? 16.7 : old.zoom,
        tilt: _is3D ? 55 : 0,
        bearing: old.bearing,
      ),
    );
  }

  Future<void> zoom(double delta) {
    final old = camera;
    return _animate(
      ml.CameraPosition(
        target: old.target,
        zoom: (old.zoom + delta).clamp(2, 19.5),
        tilt: old.tilt,
        bearing: old.bearing,
      ),
    );
  }

  Future<void> togglePerspective() async {
    _is3D = !_is3D;
    notifyListeners();
    final old = camera;
    await _animate(
      ml.CameraPosition(
        target: old.target,
        zoom: old.zoom,
        tilt: _is3D ? 55 : 0,
        bearing: old.bearing,
      ),
    );
  }

  Future<void> north() {
    final old = camera;
    return _animate(
      ml.CameraPosition(
        target: old.target,
        zoom: old.zoom,
        tilt: old.tilt,
        bearing: 0,
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _native = null;
    super.dispose();
  }
}

class CartoonMap extends StatefulWidget {
  const CartoonMap({
    super.key,
    required this.controller,
    required this.palette,
    required this.location,
    required this.locationColor,
    this.nativeEnabled = true,
    this.onUserGesture,
    this.followLocationOnCreate = true,
    this.events = const [],
    this.onEventTap,
    this.onMapTap,
    this.onEventGroupTap,
    this.onViewSettled,
  });
  final CartoonMapController controller;
  final RadarPalette palette;
  final geo.LatLng? location;
  final Color locationColor;
  final bool nativeEnabled;
  final VoidCallback? onUserGesture;
  final bool followLocationOnCreate;
  final List<RadarEvent> events;
  final ValueChanged<RadarEvent>? onEventTap;
  final VoidCallback? onMapTap;
  final ValueChanged<List<RadarEvent>>? onEventGroupTap;
  final ValueChanged<EventMapBounds>? onViewSettled;
  @override
  State<CartoonMap> createState() => _CartoonMapState();
}

class _CartoonMapState extends State<CartoonMap> {
  http.Client? _client;
  Future<Map<String, dynamic>>? _metadata;
  Map<String, dynamic>? _source;
  ml.MapLibreMapController? _native;
  Timer? _watchdog;
  bool _styleLoaded = false;
  bool _rendered = false;
  bool _timedOut = false;
  int _revision = 0;
  late String _styleString;
  final _buildingUnits = BuildingUnitIndex();
  final _appliedUnits = <String, int>{};
  bool _syncingUnits = false;
  bool _unitsAgain = false;
  int _styleGeneration = 0;
  int _viewRevision = 0;

  Future<void> _reportView() async {
    final native = _native;
    if (native == null || widget.onViewSettled == null) return;
    final revision = ++_viewRevision;
    try {
      final bounds = await native.getVisibleRegion();
      if (!mounted || native != _native || revision != _viewRevision) return;
      final viewport = EventMapBounds(
        bounds.southwest.latitude,
        bounds.southwest.longitude,
        bounds.northeast.latitude,
        bounds.northeast.longitude,
      );
      if (viewport.valid) widget.onViewSettled!(viewport);
    } on PlatformException {
      // The next camera idle supplies the current native viewport.
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.nativeEnabled) _start();
  }

  void _start() {
    _metadata = _fetchMetadata();
    _styleLoaded = false;
    _rendered = false;
    _timedOut = false;
    _watchdog?.cancel();
    _watchdog = Timer(const Duration(seconds: 25), () {
      if (mounted && !_rendered) setState(() => _timedOut = true);
    });
  }

  Future<Map<String, dynamic>> _fetchMetadata() async {
    final response = await (_client ??= http.Client())
        .get(
          Uri.parse(cartoonTileJsonUrl),
          headers: {'User-Agent': 'EventRadar/1.0 (Android visual prototype)'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw const FormatException('Vira zemljevida ni mogoče naložiti.');
    }
    final source = jsonDecode(response.body) as Map<String, dynamic>;
    final tiles = source['tiles'];
    if (tiles is! List ||
        tiles.isEmpty ||
        tiles.any((url) => url is! String || !url.startsWith('https://'))) {
      throw const FormatException('Neveljaven vir zemljevida.');
    }
    _source = source;
    _rebuildStyle();
    return source;
  }

  void _rebuildStyle() {
    _styleGeneration++;
    _styleString = jsonEncode(
      buildCartoonStyle(palette: widget.palette, tileJson: _source),
    );
  }

  @override
  void reassemble() {
    super.reassemble();
    if (_source != null) {
      final previous = _styleString;
      _rebuildStyle();
      if (previous != _styleString) _styleLoaded = false;
    }
  }

  @override
  void didUpdateWidget(covariant CartoonMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.palette.id != widget.palette.id && _source != null) {
      _styleLoaded = false;
      _rebuildStyle();
    } else if (oldWidget.location != widget.location ||
        oldWidget.locationColor != widget.locationColor) {
      unawaited(_syncLocation());
    }
    if (oldWidget.events != widget.events) unawaited(_syncEvents());
  }

  Future<void> _syncEvents() async {
    final native = _native;
    if (!_styleLoaded || native == null) return;
    try {
      await native.setGeoJsonSource(
        eventSourceId,
        eventFeatures(widget.events),
      );
    } on PlatformException {
      // The next style load uses the latest event data.
    }
  }

  Future<void> _onMapClick(Point<double> position, ml.LatLng _) async {
    final native = _native;
    if (!_styleLoaded ||
        native == null ||
        widget.onEventTap == null ||
        widget.events.isEmpty) {
      widget.onMapTap?.call();
      return;
    }
    final generation = _styleGeneration;
    try {
      final hits = await native.queryRenderedFeaturesInRect(
        Rect.fromCenter(
          center: Offset(position.x, position.y),
          width: 28,
          height: 28,
        ),
        [eventLayerId],
        null,
      );
      if (!mounted || generation != _styleGeneration) return;
      final ids = hits
          .map((hit) => (hit as Map)['properties']?['eventId'])
          .toSet();
      var matches = widget.events
          .where((event) => ids.contains(event.id))
          .toList();
      // Some native pitched-map renderers omit overlapping circle features
      // from rendered-feature queries. Project actual venue positions instead
      // of shifting coordinates or inventing separate locations for each event.
      if (matches.isEmpty) {
        final distances = <String, double>{};
        for (final event in widget.events) {
          final point = event.point;
          if (point == null) continue;
          final key = '${point.latitude},${point.longitude}';
          if (!distances.containsKey(key)) {
            final screen = await native.toScreenLocation(
              ml.LatLng(point.latitude, point.longitude),
            );
            distances[key] = sqrt(
              pow(screen.x - position.x, 2) + pow(screen.y - position.y, 2),
            );
          }
        }
        if (!mounted || generation != _styleGeneration) return;
        final nearest =
            distances.entries.where((entry) => entry.value <= 22).toList()
              ..sort((a, b) => a.value.compareTo(b.value));
        if (nearest.isNotEmpty) {
          matches = widget.events
              .where(
                (event) =>
                    event.point != null &&
                    '${event.point!.latitude},${event.point!.longitude}' ==
                        nearest.first.key,
              )
              .toList();
        }
      }
      if (matches.isEmpty) {
        widget.onMapTap?.call();
      } else if (matches.length > 1 && widget.onEventGroupTap != null) {
        widget.onEventGroupTap!(matches);
      } else {
        widget.onEventTap?.call(matches.first);
      }
    } on PlatformException {
      // The map style may have changed during the click.
    }
  }

  Future<void> _syncLocation() async {
    final native = _native;
    if (!_styleLoaded || native == null) return;
    try {
      await native.setGeoJsonSource(
        locationSourceId,
        locationFeatures(widget.location, widget.locationColor),
      );
    } on PlatformException {
      // A newer style load will synchronize the latest fix in its callback.
    }
  }

  Future<void> _onStyleLoaded() async {
    if (!mounted) return;
    _styleLoaded = true;
    _appliedUnits.clear();
    await _syncLocation();
    await _syncEvents();
  }

  Future<void> _syncBuildingUnits() async {
    final native = _native;
    if (!mounted || !_styleLoaded || native == null) return;
    if ((native.cameraPosition?.zoom ?? 0) < 13) return;
    if (_syncingUnits) {
      _unitsAgain = true;
      return;
    }
    _syncingUnits = true;
    final generation = _styleGeneration;
    try {
      final features = await native.querySourceFeatures(
        cartoonSourceId,
        'building',
        null,
      );
      if (!mounted || generation != _styleGeneration) return;
      final units = await compute(resolveBuildingUnitBatch, (
        features,
        _buildingUnits.owners,
      ));
      if (!mounted || generation != _styleGeneration) return;
      _buildingUnits.remember(units);
      if (_appliedUnits.isEmpty) {
        final grouped = units.entries
            .where((entry) => entry.key != entry.value.toString())
            .length;
        debugPrint(
          'Building identities: ${units.length} parts; $grouped use shared outlines.',
        );
      }
      for (final unit in units.entries) {
        if (!mounted || generation != _styleGeneration || !_styleLoaded) return;
        if (_appliedUnits[unit.key] == unit.value) continue;
        if (unit.key == unit.value.toString()) {
          _appliedUnits[unit.key] = unit.value;
          continue;
        }
        await native.setFeatureState(cartoonSourceId, unit.key, {
          'building-unit': unit.value,
        }, sourceLayer: 'building');
        _appliedUnits[unit.key] = unit.value;
      }
    } on PlatformException catch (error) {
      debugPrint('Building identity synchronization: ${error.code}');
    } finally {
      _syncingUnits = false;
      if (_unitsAgain && mounted) {
        _unitsAgain = false;
        unawaited(_syncBuildingUnits());
      }
    }
  }

  void _onRendered() {
    unawaited(_syncBuildingUnits());
    if (!mounted || !_styleLoaded || _rendered) return;
    _watchdog?.cancel();
    setState(() {
      _rendered = true;
      _timedOut = false;
    });
  }

  void _retry() {
    widget.controller.detach(_native);
    _native = null;
    setState(() {
      _revision++;
      _start();
    });
  }

  @override
  void dispose() {
    widget.controller.detach(_native);
    _watchdog?.cancel();
    _client?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.nativeEnabled) {
      // Widget tests deliberately avoid native views and network traffic.
      return GestureDetector(
        key: const Key('map-background'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.onMapTap,
        child: ColoredBox(
          color: widget.palette.background,
          child: widget.location == null
              ? null
              : Semantics(
                  label: 'Moja lokacija',
                  child: Center(
                    child: Icon(
                      Icons.fiber_manual_record,
                      color: widget.locationColor,
                    ),
                  ),
                ),
        ),
      );
    }
    return FutureBuilder<Map<String, dynamic>>(
      future: _metadata,
      builder: (context, snapshot) {
        final error = snapshot.hasError || _timedOut;
        return Stack(
          children: [
            if (snapshot.hasData)
              Positioned.fill(
                child: ml.MapLibreMap(
                  key: ValueKey(_revision),
                  styleString: _styleString,
                  initialCameraPosition: widget.controller.camera,
                  minMaxZoomPreference: const ml.MinMaxZoomPreference(2, 19.5),
                  trackCameraPosition: true,
                  compassEnabled: false,
                  attributionEnabled: false,
                  annotationOrder: const [],
                  featureTapsTriggersMapClick: true,
                  onMapClick: _onMapClick,
                  androidView: const ml.AndroidMapView(
                    surface: ml.AndroidMapSurface.textureView,
                  ),
                  onMapCreated: (controller) {
                    _native = controller;
                    widget.controller.attach(controller);
                    if (widget.followLocationOnCreate &&
                        widget.location != null) {
                      widget.controller.centerOn(widget.location!);
                    }
                  },
                  onStyleLoadedCallback: _onStyleLoaded,
                  onMapIdle: _onRendered,
                  onCameraIdle: () => unawaited(_reportView()),
                  onCameraMoveStarted: (reason) {
                    _viewRevision++;
                    if (reason == ml.CameraMoveReason.gesture) {
                      widget.onUserGesture?.call();
                    }
                  },
                ),
              ),
            if (error)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 198,
                left: 20,
                right: 20,
                child: GlassPanel(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '3D zemljevid ni dosegljiv. Preveri povezavo.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ponovno naloži zemljevid',
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            if (!_rendered && !error)
              Center(
                child: IgnorePointer(
                  child: GlassPanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: widget.palette.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Gradim tvoj svet …',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
