import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exercise.dart';

/// One page of results + the bookmark for the next page.
class ExercisePage {
  const ExercisePage(this.items, this.next);

  final List<Exercise> items;
  final String? next; // null = no more pages
}

/// Thrown when the server answers but not with 200 OK.
class ExerciseApiException implements Exception {
  const ExerciseApiException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ExerciseApiException($statusCode)';
}

/// The open ExerciseDB REST API (L6: http GET + JSON). Free, no key, so
/// nothing secret lives in the app.
///
/// The API gives at most 25 exercises per request ("a page"). Each answer
/// has a `nextCursor`; sending it back as `after` gets the next page.
/// This is called cursor paging: it doesn't skip or repeat items even if
/// the list changes between requests (page numbers can).
class ExerciseApi {
  // The client can be swapped for a fake one in tests (MockClient).
  ExerciseApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'https://oss.exercisedb.dev/api/v1/exercises';
  static const pageSize = 25;

  Future<ExercisePage> fetch({
    String? name,
    String? bodyPart,
    String? after,
  }) async {
    // replace(queryParameters:) builds "?limit=25&name=bench%20press"
    // and escapes spaces etc. for us.
    final uri = Uri.parse(_base).replace(
      queryParameters: {
        'limit': '$pageSize',
        if (name != null && name.isNotEmpty) 'name': name,
        'bodyParts': ?bodyPart,
        'after': ?after,
      },
    );
    // A timeout so a dead connection fails fast and we fall back to the
    // cache, instead of a spinner that never ends.
    final res = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw ExerciseApiException(res.statusCode);

    final body = json.decode(res.body) as Map<String, dynamic>;
    final data = body['data'] as List? ?? const [];
    final meta = body['meta'] as Map<String, dynamic>? ?? const {};
    return ExercisePage([
      for (final e in data) Exercise.fromJson(e as Map<String, dynamic>),
    ], meta['hasNextPage'] == true ? meta['nextCursor'] as String? : null);
  }

  /// One exercise by its id (GET /exercises/{id}): a plan only stores
  /// the id and name, so the client's sheet fetches the GIF's steps,
  /// muscles and equipment with this.
  Future<Exercise> fetchOne(String id) async {
    final uri = Uri.parse('$_base/${Uri.encodeComponent(id)}');
    final res = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw ExerciseApiException(res.statusCode);
    final body = json.decode(res.body) as Map<String, dynamic>;
    return Exercise.fromJson(body['data'] as Map<String, dynamic>);
  }
}
