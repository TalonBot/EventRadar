import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/appearance.dart';
import 'src/events.dart';
import 'src/mariborinfo_repository.dart';
import 'src/location_source.dart';
import 'src/map_screen.dart';

Future<void> main() async {
  if (!kDebugMode) {
    throw UnsupportedError('Predogled dogodkov je namenjen lokalnemu razvoju.');
  }
  WidgetsFlutterBinding.ensureInitialized();
  const encoded = String.fromEnvironment('EVENTRADAR_PREVIEW_EVENTS');
  final repository = encoded.isEmpty
      ? (const bool.fromEnvironment('EVENTRADAR_SAMPLE_EVENTS')
            ? const SampleEventRepository()
            : MariborinfoEventRepository())
      : _LocalPreviewRepository(encoded);
  final appearance = AppearanceStore(await SharedPreferences.getInstance());
  runApp(
    ListenableBuilder(
      listenable: appearance,
      builder: (context, _) => AppearanceScope(
        store: appearance,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildRadarTheme(appearance.palette),
          home: RadarMapScreen.preview(
            locationSource: const DeviceLocationSource(),
            eventRepository: repository,
          ),
        ),
      ),
    ),
  );
}

class _LocalPreviewRepository implements EventRepository {
  _LocalPreviewRepository(String encoded)
    : _events = (jsonDecode(utf8.decode(base64Decode(encoded))) as List)
          .cast<Map<String, dynamic>>()
          .map(RadarEvent.fromRow)
          .toList(growable: false);

  final List<RadarEvent> _events;

  @override
  Future<List<RadarEvent>> upcoming({required DateTime after}) async =>
      _events.where((event) => event.startsAt.isAfter(after)).toList();
}
