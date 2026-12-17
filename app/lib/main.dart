import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/auth_screen.dart';
import 'src/location_source.dart';
import 'src/map_screen.dart';
import 'src/profile_store.dart';
import 'src/visuals.dart';
import 'src/appearance.dart';
import 'src/auth_config.dart';
import 'src/auth_links.dart';
import 'src/events.dart';
import 'src/mariborinfo_repository.dart';
import 'src/secure_auth_storage.dart';
import 'src/supabase_auth_api.dart';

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
  // Keep old prototype profile data inert; names must never restore access.
  await preferences.remove('activeProfile');
  const config = AuthConfig.environment();
  var store = ProfileStore();
  AuthLinks? links;
  EventRepository? eventRepository = MariborinfoEventRepository(
    preferences: preferences,
  );
  if (config.valid) {
    try {
      final storage = SecureAuthStorage(Uri.parse(config.url).host);
      await Supabase.initialize(
        url: config.url,
        publishableKey: config.publishableKey,
        debug: false,
        authOptions: FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          localStorage: storage,
          pkceAsyncStorage: storage,
          detectSessionInUri: false,
        ),
      );
      store.dispose();
      store = ProfileStore(
        api: SupabaseAuthApi(Supabase.instance.client, storage),
      );
      links = AuthLinks(store);
      if (const bool.fromEnvironment('EVENTRADAR_EVENT_CATALOG')) {
        eventRepository = SupabaseEventRepository(Supabase.instance.client);
      }
    } on Object {
      store.dispose();
      store = ProfileStore(
        setupMessage:
            'Prijave ni bilo mogoče pripraviti. Znova odpri aplikacijo.',
      );
    }
  }
  runApp(
    EventRadarApp(
      store: store,
      appearance: AppearanceStore(preferences),
      eventRepository: eventRepository,
    ),
  );
  if (links != null) {
    await store.ready;
    try {
      await links.start();
    } on Object {
      /* Login remains available. */
    }
  }
}

class EventRadarApp extends StatefulWidget {
  const EventRadarApp({
    super.key,
    required this.store,
    this.locationSource = const DeviceLocationSource(),
    this.loadMapTiles = true,
    this.appearance,
    this.eventRepository,
  });

  final ProfileStore store;
  final LocationSource locationSource;
  final bool loadMapTiles;
  final AppearanceStore? appearance;
  final EventRepository? eventRepository;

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
            if (widget.store.restoring) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final profile = widget.store.activeProfile;
            if (profile != null) {
              return RadarMapScreen(
                key: ValueKey(profile.id),
                profile: profile,
                store: widget.store,
                locationSource: widget.locationSource,
                loadTiles: widget.loadMapTiles,
                eventRepository: widget.eventRepository,
              );
            }
            return AuthScreen(
              key: ValueKey((_creating, widget.store.recovering)),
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
