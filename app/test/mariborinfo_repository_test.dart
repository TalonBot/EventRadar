import 'dart:convert';

import 'package:eventradar/src/events.dart';
import 'package:eventradar/src/event_time.dart';
import 'package:eventradar/src/mariborinfo_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Invented content in the source's markup. No saved publisher content in Git.
String listing({String venue = 'Glavni trg Maribor', String minute = '30'}) =>
    '''
<div class="view-display-id-events"><article><section>
<h2><a href="/dogodek/synthetic/900001">Sintetični dogodek</a></h2>
<div>$venue <time datetime="2026-12-18CET17:12:00">18. 12. 2026 ob 17:$minute</time></div>
</section></article></div>''';
const detail = '''<link rel="canonical" href="https://mariborinfo.com/dogodek/synthetic/900001">
<article itemtype="https://schema.org/Event"><time itemprop="startDate" datetime="2026-12-18T18:45:00+01:00"></time>
<span itemprop="location"><a>Glavni trg Maribor</a></span></article>''';

void main() {
  test('one-hour grace uses exact instants, including midnight and DST', () {
    final start = DateTime.utc(2026, 12, 18, 19);
    final event = RadarEvent(id: 'grace', title: 'Grace', startsAt: start);
    expect(
      event.isVisibleAt(start.add(const Duration(minutes: 59, seconds: 59))),
      isTrue,
    );
    expect(event.isVisibleAt(start.add(const Duration(hours: 1))), isFalse);
    expect(event.isVisibleAt(start.add(const Duration(hours: 2))), isFalse);
    final midnight = RadarEvent(
      id: 'midnight',
      title: 'Midnight',
      startsAt: DateTime.utc(2026, 12, 18, 22, 45),
    );
    expect(
      eventsThroughDay([midnight], DateTime.utc(2026, 12, 18, 23, 15), 0),
      [midnight],
    );
    final dst = RadarEvent(
      id: 'dst',
      title: 'DST',
      startsAt: DateTime.parse('2026-10-25T02:30:00+02:00'),
    );
    expect(
      dst.isVisibleAt(DateTime.parse('2026-10-25T02:29:59+01:00')),
      isTrue,
    );
    expect(
      dst.isVisibleAt(DateTime.parse('2026-10-25T02:30:00+01:00')),
      isFalse,
    );
  });

  test(
    'live source and warm cache retain arrivals until start plus one hour',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var calls = 0;
      final repo = MariborinfoEventRepository(
        preferences: prefs,
        pause: Duration.zero,
        clientFactory: () => MockClient((request) async {
          calls++;
          return http.Response(
            request.url.path == '/dogodki'
                ? listing().replaceFirst('ob 17:30', 'ob 18:45')
                : detail,
            200,
            headers: {'content-type': 'text/html; charset=utf-8'},
          );
        }),
      );
      expect(
        await repo.upcoming(after: DateTime.utc(2026, 12, 18, 18, 44, 59)),
        hasLength(1),
      );
      expect(calls, 2);
      expect(
        await repo.upcoming(after: DateTime.utc(2026, 12, 18, 18, 45)),
        isEmpty,
      );
      expect(calls, 2); // Expiration does not require scraping again.
    },
  );

  test(
    'Supabase queries include the last hour and exclude its expired boundary',
    () async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'sb_publishable_test',
        httpClient: MockClient((request) async {
          expect(
            request.url.queryParameters['starts_at'],
            'gt.2026-12-18T17:45:00.000Z',
          );
          return http.Response(
            '[]',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      addTearDown(client.dispose);
      expect(
        await SupabaseEventRepository(client)
            .upcoming(after: DateTime.utc(2026, 12, 18, 18, 45)),
        isEmpty,
      );
    },
  );
  test('source cooldown survives repeated callers after HTTP 429', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var calls = 0;
    final repo = MariborinfoEventRepository(
      preferences: prefs,
      clientFactory: () => MockClient((_) async {
        calls++;
        return http.Response(
          'rate limited',
          429,
          headers: {'retry-after': '3600'},
        );
      }),
    );
    final now = DateTime.utc(2026, 12, 18);
    await expectLater(
      repo.upcoming(after: now),
      throwsA(isA<http.ClientException>()),
    );
    await expectLater(
      repo.upcoming(after: now.add(const Duration(minutes: 10))),
      throwsA(isA<http.ClientException>()),
    );
    expect(calls, 1);
    expect(repo.retryNotBefore, now.add(const Duration(hours: 1)));
    await expectLater(
      repo.upcoming(after: now.add(const Duration(hours: 1))),
      throwsA(isA<http.ClientException>()),
    );
    expect(calls, 2);
  });
  test(
    'real pagination links are followed, IDs deduplicated and cap marked',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var calls = 0;
      final repo = MariborinfoEventRepository(
        preferences: prefs,
        pause: Duration.zero,
        maxPages: 2,
        clientFactory: () => MockClient((request) async {
          calls++;
          expect(request.url.hasFragment, isFalse);
          final page = int.parse(request.url.queryParameters['page'] ?? '0');
          return http.Response(
            request.url.path == '/dogodki'
                ? '${listing()}<a href="?page=${page + 1}">Naprej</a>'
                : detail,
            200,
            headers: {'content-type': 'text/html; charset=utf-8'},
          );
        }),
      );
      expect(
        await repo.upcoming(after: DateTime.utc(2026, 12, 18)),
        hasLength(1),
      );
      expect(calls, 3);
      expect(repo.incomplete, isTrue);
    },
  );
  test(
    'visible time beats corrupt datetime; exact venue match has provenance',
    () {
      final event = parseMariborinfoListing(listing()).single;
      expect(event.startsAt.toUtc(), DateTime.utc(2026, 12, 18, 16, 30));
      expect(event.coordinateSource, contains('wikidata'));
      expect(event.point, isNotNull);
      expect(
        enrichMariborinfoEvent(event, detail).startsAt.toUtc(),
        DateTime.utc(2026, 12, 18, 17, 45),
      );
      expect(
        parseMariborinfoListing(listing(venue: 'Neznan klub Maribor'))
            .single
            .point,
        isNull,
      );
      expect(
        parseMariborinfoListing(listing(venue: 'Glavni trg Lenart')),
        isEmpty,
      );
      expect(
        mariborinfoEventUrl('https://evil.invalid/dogodek/test/900001'),
        isNull,
      );
      expect(
        () => parseMariborinfoListing('<html>changed markup</html>'),
        throwsFormatException,
      );
      expect(
        () => enrichMariborinfoEvent(
          event,
          detail.replaceFirst('900001', '900002'),
        ),
        throwsFormatException,
      );
    },
  );

  test('cumulative horizon retains early events, includes final day, excludes past', () {
    final now = DateTime.utc(2026, 12, 18, 12);
    RadarEvent event(String id, DateTime date) =>
        RadarEvent(id: id, title: id, startsAt: date);
    final events = [
      event('past', now.subtract(const Duration(hours: 1))),
      event('tomorrow', now.add(const Duration(days: 1))),
      event('last-day', DateTime.utc(2027, 1, 1, 22, 59)),
      event('outside', DateTime.utc(2027, 1, 1, 23)),
    ];
    expect(eventsThroughDay(events, now, 1).map((e) => e.id), ['tomorrow']);
    expect(eventsThroughDay(events, now, 14).map((e) => e.id), [
      'tomorrow',
      'last-day',
    ]);
    expect(
      listingStart(2026, 7, 1, 20, 0).toUtc(),
      DateTime.utc(2026, 7, 1, 18),
    );
    expect(() => listingStart(2026, 3, 29, 2, 30), throwsFormatException);
    expect(() => listingStart(2026, 10, 25, 2, 30), throwsFormatException);
  });

  test('real client requests, deduplication, disk cache, stale fallback and failure', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var requests = 0;
    final repo = MariborinfoEventRepository(
      preferences: prefs,
      pause: Duration.zero,
      clientFactory: () => MockClient((request) async {
        requests++;
        expect(request.headers['user-agent'], contains('EventRadar'));
        expect(request.url.host, 'mariborinfo.com');
        return http.Response(
          request.url.path == '/dogodki' ? listing() : detail,
          200,
          headers: {'content-type': 'text/html; charset=utf-8'},
        );
      }),
    );
    final now = DateTime.utc(2026, 12, 18);
    final rows = await repo.upcoming(after: now);
    expect(rows, hasLength(1));
    expect(rows.single.startsAt.toUtc(), DateTime.utc(2026, 12, 18, 17, 45));
    expect(requests, 2);
    final cached = MariborinfoEventRepository(
      preferences: prefs,
      clientFactory: () => throw StateError('Cache must avoid network'),
    );
    expect(
      await cached.upcoming(after: now.add(const Duration(minutes: 5))),
      hasLength(1),
    );
    var blockedCalls = 0;
    final offline = MariborinfoEventRepository(
      preferences: prefs,
      pause: Duration.zero,
      clientFactory: () => MockClient((_) async {
        blockedCalls++;
        return http.Response('blocked', 429);
      }),
    );
    expect(
      await offline.upcoming(after: now.add(const Duration(hours: 1))),
      hasLength(1),
    );
    expect(offline.stale, isTrue);
    expect(blockedCalls, 1); // No retry storm or bypass on rate limit.
    expect(
      () => offline.upcoming(after: now.add(const Duration(days: 2))),
      throwsA(isA<http.ClientException>()),
    );
    final saved = jsonDecode(prefs.getString('mariborinfo-events-v3')!) as Map;
    expect(saved['events'][0]['coordinate_source'], isNotNull);
  });

  test(
    'LIVE Mariborinfo source integration (explicit opt-in)',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repo = MariborinfoEventRepository(maxPages: 1);
      final events = await repo.upcoming(after: DateTime.now());
      expect(events, isNotEmpty);
      expect(repo.detailFailures, lessThan(events.length));
      expect(
        events.any((e) => e.point != null && e.coordinateSource != null),
        isTrue,
      );
      expect(
        events.every(
          (e) => !e.isSample && e.sourceUrl?.host == 'mariborinfo.com',
        ),
        isTrue,
      );
      // Counts only: actual publisher content is not saved into the repository.
      // ignore: avoid_print
      print(
        'LIVE: ${events.length} real events, ${events.where((e) => e.point != null).length} verified venue positions; partial=${repo.incomplete}; detailFallbacks=${repo.detailFailures}',
      );
    },
    skip: !const bool.fromEnvironment('LIVE_MARIBORINFO'),
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
