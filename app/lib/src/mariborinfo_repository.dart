import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'events.dart';
import 'event_time.dart';
import 'maribor_venues.dart';
import 'event_refresh.dart';

const _origin = 'https://mariborinfo.com';
const _cacheKey = 'mariborinfo-events-v2';

Uri? mariborinfoEventUrl(String? value) {
  final uri = Uri.parse(_origin).resolve(value ?? '');
  if (uri.scheme != 'https' ||
      uri.host != 'mariborinfo.com' ||
      uri.hasPort ||
      uri.userInfo.isNotEmpty ||
      !RegExp(r'^/dogodek/[^/]+/\d+/?$').hasMatch(uri.path)) {
    return null;
  }
  return Uri.https('mariborinfo.com', uri.path);
}

String _text(Element? element) =>
    (element?.text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();

List<RadarEvent> parseMariborinfoListing(String markup) {
  final section = html.parse(markup).querySelector('.view-display-id-events');
  if (section == null) {
    throw const FormatException('Spremenjena stran koledarja.');
  }
  final events = <RadarEvent>[];
  var cards = 0;
  for (final article in section.querySelectorAll('article')) {
    final anchor = article.querySelector('section h2 a[href]');
    final uri = mariborinfoEventUrl(anchor?.attributes['href']);
    if (anchor == null || uri == null) continue;
    cards++;
    final time = article.querySelector('section time');
    final match = RegExp(
      r'^(\d{1,2})\.\s*(\d{1,2})\.\s*(\d{4})\s+ob\s+(\d{1,2}):(\d{2})$',
    ).firstMatch(_text(time));
    if (match == null) continue;
    final venue =
        time?.parent?.nodes
            .whereType<Text>()
            .map((n) => n.text)
            .join(' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim() ??
        '';
    final reviewed = reviewedMariborVenue(venue);
    if (reviewed == null && !venue.toLowerCase().contains('maribor')) continue;
    try {
      final start = listingStart(
        int.parse(match[3]!),
        int.parse(match[2]!),
        int.parse(match[1]!),
        int.parse(match[4]!),
        int.parse(match[5]!),
      );
      final title = _text(anchor);
      if (title.isEmpty) continue;
      events.add(
        RadarEvent(
          id: 'mariborinfo:${uri.pathSegments.lastWhere((s) => s.isNotEmpty)}',
          title: title,
          startsAt: start,
          venue: venue,
          city: 'Maribor',
          point: reviewed?.point,
          coordinateSource: reviewed?.source,
          sourceUrl: uri,
        ),
      );
    } on FormatException {
      // Unknown/ambiguous times are never guessed.
    }
  }
  if (cards > 0 && events.isEmpty && section.querySelector('time') == null) {
    throw const FormatException('Koledar nima prepoznavnih terminov.');
  }
  return events;
}

RadarEvent enrichMariborinfoEvent(RadarEvent event, String markup) {
  final document = html.parse(markup);
  final canonical = mariborinfoEventUrl(
    document.querySelector('link[rel="canonical"]')?.attributes['href'],
  );
  if (canonical != event.sourceUrl) {
    throw const FormatException('Napačna podrobna stran.');
  }
  final section = document.querySelector(
    '[itemtype="https://schema.org/Event"]',
  );
  final raw = section
      ?.querySelector('[itemprop="startDate"]')
      ?.attributes['datetime'];
  if (raw == null || !RegExp(r'(Z|[+-]\d\d:\d\d)$').hasMatch(raw)) {
    return event; // Listing's visible local time remains the explicit fallback.
  }
  final start = DateTime.parse(raw);
  final detailVenue = _text(section?.querySelector('[itemprop="location"] a'));
  final venue = detailVenue.isEmpty ? event.venue! : detailVenue;
  final reviewed = reviewedMariborVenue(venue);
  return RadarEvent(
    id: event.id,
    title: event.title,
    startsAt: start,
    venue: venue,
    city: event.city,
    point: reviewed?.point,
    coordinateSource: reviewed?.source,
    sourceUrl: event.sourceUrl,
  );
}

/// Real HTTPS source client, bounded and cached per installation. No image or
/// description copying, no login, no Supabase writes or server credentials.
class MariborinfoEventRepository implements EventRepository {
  MariborinfoEventRepository({
    this.clientFactory = http.Client.new,
    this.preferences,
    this.pause = const Duration(milliseconds: 350),
    this.maxPages = 4,
  });
  final http.Client Function() clientFactory;
  final SharedPreferences? preferences;
  final Duration pause;
  final int maxPages;
  DateTime? fetchedAt;
  bool stale = false;
  bool incomplete = false;
  int detailFailures = 0;
  List<RadarEvent>? _memory;
  Future<List<RadarEvent>>? _pending;
  DateTime? retryNotBefore;
  Exception? _lastFailure;

  @override
  Future<List<RadarEvent>> upcoming({required DateTime after}) async {
    try {
      final rows = await (_pending ??= _read(after));
      return rows.where((e) => !e.startsAt.isBefore(after)).toList();
    } finally {
      _pending = null;
    }
  }

  Future<List<RadarEvent>> _read(DateTime now) async {
    final budget = Stopwatch()..start();
    final prefs = preferences ?? await SharedPreferences.getInstance();
    try {
      final cached = prefs.getString(_cacheKey);
      if (_memory == null && cached != null) {
        final data = jsonDecode(cached) as Map<String, dynamic>;
        fetchedAt = DateTime.parse(data['fetched_at'] as String);
        incomplete = data['incomplete'] == true;
        detailFailures = (data['detail_failures'] as int?) ?? 0;
        _memory = (data['events'] as List)
            .map((e) => RadarEvent.fromRow(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } on Object {
      _memory = null;
      fetchedAt = null;
    }
    if (_memory != null &&
        fetchedAt != null &&
        now.difference(fetchedAt!) >= Duration.zero &&
        now.difference(fetchedAt!) < eventRefreshInterval) {
      return _memory!;
    }
    if (retryNotBefore != null && now.isBefore(retryNotBefore!)) {
      if (_memory != null &&
          fetchedAt != null &&
          now.difference(fetchedAt!) <= const Duration(hours: 24)) {
        stale = true;
        return _memory!;
      }
      throw _lastFailure ?? http.ClientException('Vir je začasno nedosegljiv.');
    }
    final client = clientFactory();
    Future<String> get(Uri uri) async {
      final request = http.Request('GET', uri)..followRedirects = false;
      request.headers.addAll({
        'User-Agent': 'EventRadar/1.0 (student event calendar; https://github.com/TalonBot/EventRadar)',
        'Accept': 'text/html',
      });
      final response = await http.Response.fromStream(
        await client.send(request).timeout(const Duration(seconds: 15)),
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        final seconds = int.tryParse(response.headers['retry-after'] ?? '');
        if (seconds != null) {
          retryNotBefore = now.add(
            Duration(seconds: seconds.clamp(300, 86400)),
          );
        } else if (response.statusCode == 403) {
          retryNotBefore = now.add(const Duration(hours: 1));
        }
        throw http.ClientException(
          'Mariborinfo HTTP ${response.statusCode}',
          uri,
        );
      }
      if (!(response.headers['content-type'] ?? '').contains('text/html') ||
          response.bodyBytes.length > 2000000) {
        throw const FormatException('Nepričakovan odgovor koledarja.');
      }
      return utf8.decode(response.bodyBytes);
    }

    try {
      final candidates = <String, RadarEvent>{};
      incomplete = false;
      detailFailures = 0;
      for (var page = 0; page < maxPages; page++) {
        if (page > 0) await Future<void>.delayed(pause);
        final uri = Uri.parse('$_origin/dogodki')
            .replace(queryParameters: page == 0 ? null : {'page': '$page'});
        final markup = await get(uri);
        final batch = parseMariborinfoListing(markup);
        for (final event in batch) {
          if (!event.startsAt.isBefore(now)) {
            candidates.putIfAbsent(event.id, () => event);
          }
        }
        final hasNext = html.parse(markup).querySelectorAll('a[href]').any((a) {
          final link = uri.resolve(a.attributes['href']!);
          return link.scheme == 'https' &&
              link.host == uri.host &&
              link.path == '/dogodki' &&
              link.queryParameters['page'] == '${page + 1}';
        });
        if (!hasNext) break;
        if (page == maxPages - 1) incomplete = true;
      }
      final result = <RadarEvent>[];
      for (var event in candidates.values) {
        if (budget.elapsed > const Duration(seconds: 55)) {
          detailFailures++;
          result.add(event);
          continue;
        }
        await Future<void>.delayed(pause);
        try {
          event = enrichMariborinfoEvent(event, await get(event.sourceUrl!));
        } on http.ClientException catch (error) {
          if (error.message.contains('403') || error.message.contains('429')) {
            rethrow;
          }
          detailFailures++;
        } on Exception {
          detailFailures++;
        }
        if (!event.startsAt.isBefore(now)) result.add(event);
      }
      result.sort((a, b) => a.startsAt.compareTo(b.startsAt));
      fetchedAt = now;
      stale = false;
      retryNotBefore = null;
      _lastFailure = null;
      _memory = result;
      await prefs.setString(
        _cacheKey,
        jsonEncode({
          'fetched_at': now.toIso8601String(),
          'incomplete': incomplete,
          'detail_failures': detailFailures,
          'events': result.map((e) => e.toRow()).toList(),
        }),
      );
      return result;
    } on Exception catch (error) {
      _lastFailure = error;
      final minimumRetry = now.add(const Duration(minutes: 5));
      if (retryNotBefore == null || retryNotBefore!.isBefore(minimumRetry)) {
        retryNotBefore = minimumRetry;
      }
      if (_memory == null ||
          fetchedAt == null ||
          now.difference(fetchedAt!) > const Duration(hours: 24)) {
        rethrow;
      }
      stale = true;
      return _memory!;
    } finally {
      client.close();
    }
  }
}
