import 'dart:convert';

import 'package:captain_link/models/exercise.dart';
import 'package:captain_link/providers/library_provider.dart';
import 'package:captain_link/services/exercise_api.dart';
import 'package:captain_link/services/prefs_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A trimmed copy of a real API answer.
String page(List<String> names, {String? next}) => json.encode({
  'success': true,
  'meta': {'hasNextPage': next != null, 'nextCursor': next},
  'data': [
    for (final n in names)
      {
        'exerciseId': 'id_$n',
        'name': n,
        'bodyParts': ['chest'],
        'equipments': ['barbell'],
        'targetMuscles': ['pectorals'],
        'instructions': ['Step:1 Lie down.', 'Step:2 Push.'],
      },
  ],
});

/// Lets the provider's async work (fetch + save) finish.
Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('ExerciseApi (REST + JSON)', () {
    test('parses a page and sends the filters as query parameters', () async {
      late Uri asked;
      final api = ExerciseApi(
        client: MockClient((req) async {
          asked = req.url;
          return http.Response(page(['bench press'], next: 'abc'), 200);
        }),
      );
      final p = await api.fetch(name: 'bench', bodyPart: 'chest', after: 'x');

      expect(asked.queryParameters, {
        'limit': '25',
        'name': 'bench',
        'bodyParts': 'chest',
        'after': 'x',
      });
      expect(p.items.single.name, 'Bench Press');
      expect(p.items.single.gifUrl, Exercise.gifFor('id_bench press'));
      expect(p.items.single.steps, ['Lie down.', 'Push.']);
      expect(p.next, 'abc');
    });

    test('last page has no cursor', () async {
      final api = ExerciseApi(
        client: MockClient((_) async => http.Response(page(['a']), 200)),
      );
      expect((await api.fetch()).next, isNull);
    });

    test('a non-200 answer is an error', () async {
      final api = ExerciseApi(
        client: MockClient((_) async => http.Response('nope', 503)),
      );
      expect(api.fetch(), throwsA(isA<ExerciseApiException>()));
    });
  });

  group('LibraryProvider (cache, L6)', () {
    test('saves the first page, and shows it when offline', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await PrefsService.load();

      // 1. Online: fetch and save to the cache.
      final online = LibraryProvider(
        ExerciseApi(
          client: MockClient((_) async => http.Response(page(['squat']), 200)),
        ),
        prefs,
      );
      await settle();
      expect(online.items.map((e) => e.name), ['Squat']);
      expect(online.offline, isFalse);

      // 2. Next launch, no signal: the cached list still shows.
      final offline = LibraryProvider(
        ExerciseApi(
          client: MockClient((_) async => throw http.ClientException('no')),
        ),
        prefs,
      );
      await settle();
      expect(offline.items.map((e) => e.name), ['Squat']);
      expect(offline.offline, isTrue);
    });
  });
}
