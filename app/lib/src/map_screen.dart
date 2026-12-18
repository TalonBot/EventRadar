import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'location_source.dart';
import 'profile_store.dart';
import 'visuals.dart';
import 'appearance.dart';
import 'cartoon_map.dart';
import 'event_sheets.dart';
import 'events.dart';
import 'event_time.dart';
import 'event_timeline.dart';
import 'mariborinfo_repository.dart';
import 'test_location_sheet.dart';
import 'event_area.dart';
import 'event_refresh.dart';

class RadarMapScreen extends StatefulWidget {
  const RadarMapScreen({
    super.key,
    required this.profile,
    required this.store,
    required this.locationSource,
    this.loadTiles = true,
    this.eventRepository,
    this.clock,
  }) : preview = false;

  const RadarMapScreen.preview({
    super.key,
    required this.locationSource,
    this.loadTiles = true,
    this.eventRepository = const SampleEventRepository(),
    this.clock,
  }) : profile = null,
       store = null,
       preview = true;

  final RadarProfile? profile;
  final ProfileStore? store;
  final LocationSource locationSource;
  final bool loadTiles;
  final EventRepository? eventRepository;
  final bool preview;
  final DateTime Function()? clock;
  @override
  State<RadarMapScreen> createState() => _RadarMapScreenState();
}

class _RadarMapScreenState extends State<RadarMapScreen>
    with WidgetsBindingObserver {
  final _map = CartoonMapController();
  RadarLocation _location = RadarLocation(LocationState.needsPermission);
  bool _locating = false;
  late bool _followUser = !widget.preview;
  bool _foreground = true;
  StreamSubscription<RadarLocation>? _positionSubscription;
  List<RadarEvent> _events = const [];
  bool _eventsLoading = false;
  bool _eventsFailed = false;
  bool _showingEventSheet = false;
  RadarEvent? _selectedEvent;
  int _horizonDays = 14;
  late DateTime _now = _currentTime;
  DateTime get _currentTime => widget.clock?.call() ?? DateTime.now();
  final _refresh = EventRefreshSchedule();
  Timer? _viewDebounce;
  EventMapBounds _viewport = mariborEventArea.bounds;
  bool get _hasCoverage => eventAreaRegistry.covering(_viewport).isNotEmpty;
  String get _areaLabel => _hasCoverage
      ? 'Viri: ${mariborEventArea.label}'
      : 'Drugo območje zemljevida';
  Timer? _clock;
  LatLng? _testPoint;
  String? _testLabel;
  int _locationGeneration = 0;
  List<RadarEvent> get _visibleEvents =>
      _hasCoverage ? eventsThroughDay(_events, _now, _horizonDays) : const [];
  String? get _sourceNote {
    final repo = widget.eventRepository;
    if (!_hasCoverage || repo is! MariborinfoEventRepository) return null;
    final fetched = repo.fetchedAt;
    return [
      if (repo.stale) 'Brez povezave · shranjeni podatki',
      if (fetched != null) 'Preverjeno ${eventDate(context, fetched)}',
      if (_refresh.nextCheckAt case final next?)
        'Naslednje preverjanje ${eventDate(context, next)}',
      if (repo.incomplete) 'Omejen zajem: prve 4 strani, koledar ni popoln.',
      if (repo.detailFailures > 0)
        'Nekateri termini so iz vidne ure koledarja.',
    ].join(' · ');
  }

  void _viewSettled(EventMapBounds bounds) {
    _viewDebounce?.cancel();
    _viewDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted && _foreground) _applyViewport(bounds);
    });
  }

  void _areaAt(LatLng point) => _applyViewport(
    EventMapBounds(
      point.latitude,
      point.longitude,
      point.latitude,
      point.longitude,
    ),
  );

  void _applyViewport(EventMapBounds bounds) {
    if (!bounds.valid) return;
    final before = _hasCoverage;
    _viewport = bounds;
    if (before != _hasCoverage) {
      setState(() {
        _selectedEvent = null;
        _now = _currentTime;
      });
    }
    if (_hasCoverage) unawaited(_loadEvents());
  }

  void _manualRefresh() {
    if (_refresh.due(_currentTime)) {
      unawaited(_loadEvents());
    } else if (_hasCoverage && !_eventsLoading) {
      final next = _refresh.nextCheckAt;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            next == null
                ? 'Preverjanje že poteka.'
                : 'Podatki so shranjeni. Naslednje preverjanje: ${eventDate(context, next)}.',
          ),
        ),
      );
    }
  }

  void _clearEvent() {
    if (_selectedEvent != null) setState(() => _selectedEvent = null);
  }

  void _setDays(int value) => setState(() {
    _horizonDays = value;
    if (!_visibleEvents.any((e) => e.id == _selectedEvent?.id)) {
      _selectedEvent = null;
    }
  });
  void _setTestPoint(LatLng? point, [String? label]) {
    _locationGeneration++;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    setState(() {
      _testPoint = point;
      _testLabel = label;
      _locating = false;
      _followUser = point != null;

      _location = point == null
          ? const RadarLocation(LocationState.needsPermission)
          : RadarLocation(LocationState.ready, point);
    });
    if (point != null) {
      _areaAt(point);
      _map.centerOn(point);
    } else {
      _locationAction();
    }
  }

  Future<void> _testLocationSheet() async {
    if (!kDebugMode) return;
    final result = await showModalBottomSheet<TestLocationChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.palette.surface,
      builder: (context) => TestLocationSheet(
        initial: _testPoint ?? _location.point ?? mariborCenter,
      ),
    );
    if (mounted && result != null) _setTestPoint(result.point, result.label);
  }

  Future<void> _chooseEvents(List<RadarEvent> events) async {
    final selected = await showModalBottomSheet<RadarEvent>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.palette.surface,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: 320,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Dogodki na tem prizorišču',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              for (final event in events)
                ListTile(
                  title: Text(event.title),
                  subtitle: Text(eventDate(context, event.startsAt)),
                  onTap: () => Navigator.pop(context, event),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && selected != null) _showEvent(selected);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.preview || widget.eventRepository != null) _showMaribor();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted || !_foreground) return;
      setState(() {
        _now = _currentTime;
        if (!_visibleEvents.any((e) => e.id == _selectedEvent?.id)) {
          _selectedEvent = null;
        }
      });
      unawaited(_loadEvents());
    });
    _locate();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final repository = widget.eventRepository;
    if (repository == null ||
        _eventsLoading ||
        !_foreground ||
        !_hasCoverage ||
        !_refresh.begin(_currentTime)) {
      return;
    }
    setState(() {
      _eventsLoading = true;
      _eventsFailed = false;
    });
    try {
      final events = await repository.upcoming(after: _currentTime);
      if (repository is MariborinfoEventRepository && repository.stale) {
        _refresh.failed(
          _currentTime,
          retryNotBefore: repository.retryNotBefore,
        );
      } else {
        _refresh.succeeded(
          _currentTime,
          fetchedAt: repository is MariborinfoEventRepository
              ? repository.fetchedAt
              : null,
        );
      }
      if (mounted) {
        setState(() {
          _events = events;
          _now = _currentTime;
          final id = _selectedEvent?.id;
          _selectedEvent = null;
          for (final event in _visibleEvents) {
            if (event.id == id) {
              _selectedEvent = event;
              break;
            }
          }
        });
      }
    } on Exception {
      _refresh.failed(
        _currentTime,
        retryNotBefore: repository is MariborinfoEventRepository
            ? repository.retryNotBefore
            : null,
      );
      if (mounted) setState(() => _eventsFailed = true);
    } finally {
      if (mounted) setState(() => _eventsLoading = false);
    }
  }

  void _showMaribor() {
    _followUser = false;
    _applyViewport(mariborEventArea.bounds);
    _map.centerOn(mariborCenter);
  }

  Future<void> _showEvents() async {
    if (_showingEventSheet || _eventsLoading) return;
    if (_eventsFailed) {
      await _loadEvents();
      if (!mounted || _eventsFailed) return;
    }
    _showingEventSheet = true;
    final selected = await showModalBottomSheet<RadarEvent>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      builder: (context) => EventListSheet(
        events: _visibleEvents,
        location: _location.point,
        onMaribor: _showMaribor,
      ),
    );
    _showingEventSheet = false;
    if (!mounted || selected == null) return;
    if (selected.point case final point?) {
      _followUser = false;
      _areaAt(point);
      _map.centerOn(point);
    }
    await _showEvent(selected);
  }

  Future<void> _showEvent(RadarEvent event) async {
    setState(() => _selectedEvent = event);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionSubscription?.cancel();
    _clock?.cancel();
    _viewDebounce?.cancel();
    _map.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _foreground = true;
      if (!_locating) _locate();
      setState(() => _now = _currentTime);
      unawaited(_loadEvents());
    }
    if (state == AppLifecycleState.paused) {
      _foreground = false;
      _viewDebounce?.cancel();
      _positionSubscription?.cancel();
      _positionSubscription = null;
    }
  }

  Future<void> _locate({bool requestPermission = false}) async {
    if (_locating || _testPoint != null) return;
    final generation = _locationGeneration;
    setState(() => _locating = true);
    final result = await widget.locationSource.locate(
      requestPermission: requestPermission,
    );
    if (!mounted || generation != _locationGeneration) return;
    if (!_foreground) {
      setState(() => _locating = false);
      return;
    }
    setState(() {
      _location = result;
      _locating = false;
    });
    if (result.point != null && _followUser) {
      _areaAt(result.point!);
      _map.centerOn(result.point!);
    }
    if (result.state == LocationState.ready && _positionSubscription == null) {
      _positionSubscription = widget.locationSource.watch().listen(
        (fix) {
          if (!mounted ||
              !_foreground ||
              _testPoint != null ||
              generation != _locationGeneration) {
            return;
          }
          setState(() => _location = fix);
          if (_followUser && fix.point != null) {
            _areaAt(fix.point!);
            _map.centerOn(fix.point!);
          }
        },
        onError: (Object error) {
          if (mounted &&
              _testPoint == null &&
              generation == _locationGeneration) {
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
    if (_testPoint != null) {
      _map.centerOn(_testPoint!);
      return;
    }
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
    final profile = widget.profile;
    final store = widget.store;
    if (profile == null || store == null) return;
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
              Stickman(size: 78),
              SizedBox(height: 13),
              Text(
                profile.username,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 5),
              Text(
                '${context.palette.label} signal',
                style: TextStyle(color: context.palette.signal),
              ),
              SizedBox(height: 10),
              Text(
                profile.email,
                style: TextStyle(color: context.palette.muted, fontSize: 12),
              ),
              SizedBox(height: 24),
              NeonButton(
                label: 'Odjavi se',
                icon: Icons.logout_rounded,
                onPressed: () async {
                  Navigator.pop(sheetContext);
                  try {
                    await store.signOut();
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
    final accent = context.palette.signal;
    final ready = _location.state == LocationState.ready;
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
              followLocationOnCreate: _followUser,
              events: _visibleEvents,
              onEventTap: widget.eventRepository == null ? null : _showEvent,
              onEventGroupTap: _chooseEvents,
              onViewSettled: _viewSettled,
              onMapTap: _clearEvent,
              onUserGesture: () {
                _viewDebounce?.cancel();
                _followUser = false;
              },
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
                      if (widget.profile != null)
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
                              child: Stickman(size: 31),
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
                              _testPoint != null
                                  ? 'Testna lokacija · $_testLabel'
                                  : _areaLabel,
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
                  top: 220,
                  child: Column(
                    children: [
                      if (kDebugMode) ...[
                        RoundControl(
                          icon: Icons.edit_location_alt_outlined,
                          label: 'Testna lokacija',
                          color: _testPoint == null
                              ? context.palette.muted
                              : accent,
                          onPressed: _testLocationSheet,
                        ),
                        const SizedBox(height: 9),
                      ],
                      if (widget.eventRepository != null) ...[
                        RoundControl(
                          icon: _eventsFailed
                              ? Icons.refresh_rounded
                              : Icons.event_outlined,
                          label: _eventsFailed
                              ? 'Ponovno naloži dogodke'
                              : 'Dogodki',
                          color: accent,
                          onPressed: _eventsLoading ? null : _showEvents,
                        ),
                        const SizedBox(height: 9),
                      ],
                      if (_selectedEvent == null) ...[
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
                    ],
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 37,
                  child: EventTimeline(
                    days: _horizonDays,
                    now: _now,
                    events: _visibleEvents,
                    selected: _selectedEvent,
                    loading: _eventsLoading && _hasCoverage,
                    failed: _eventsFailed && _hasCoverage,
                    sourceNote: _sourceNote,
                    areaLabel: _areaLabel,
                    covered: _hasCoverage,
                    onShowMaribor: _showMaribor,
                    onDays: _setDays,
                    onReload: _manualRefresh,
                    onClose: _clearEvent,
                    onOpen: (url) => _openLink(url.toString()),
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
