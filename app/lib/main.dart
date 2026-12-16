import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/auth_screen.dart';
import 'src/location_source.dart';
import 'src/map_screen.dart';
import 'src/profile_store.dart';
import 'src/visuals.dart';
import 'src/appearance.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: RadarColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  final preferences = await SharedPreferences.getInstance();
  runApp(
    EventRadarApp(
      store: ProfileStore(preferences),
      appearance: AppearanceStore(preferences),
    ),
  );
}

class EventRadarApp extends StatefulWidget {
  const EventRadarApp({
    super.key,
    required this.store,
    this.locationSource = const DeviceLocationSource(),
    this.loadMapTiles = true,
    this.appearance,
  });

  final ProfileStore store;
  final LocationSource locationSource;
  final bool loadMapTiles;
  final AppearanceStore? appearance;

  @override
  State<EventRadarApp> createState() => _EventRadarAppState();
}

class _EventRadarAppState extends State<EventRadarApp> {
  bool _creating = false;
  late final AppearanceStore _appearance =
      widget.appearance ?? AppearanceStore();

  @override
  void dispose() {
    if (widget.appearance == null) _appearance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _appearance,
    builder: (context, _) => AppearanceScope(
      store: _appearance,
      child: MaterialApp(
        title: 'EventRadar',
        debugShowCheckedModeBanner: false,
        theme: buildRadarTheme(_appearance.palette),
        home: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            final profile = widget.store.activeProfile;
            if (profile != null) {
              return RadarMapScreen(
                profile: profile,
                store: widget.store,
                locationSource: widget.locationSource,
                loadTiles: widget.loadMapTiles,
              );
            }
            return AuthScreen(
              key: ValueKey(_creating),
              creating: _creating,
              store: widget.store,
              onSwitch: () => setState(() => _creating = !_creating),
              onComplete: () => setState(() => _creating = false),
            );
          },
        ),
      ),
    ),
  );
}
