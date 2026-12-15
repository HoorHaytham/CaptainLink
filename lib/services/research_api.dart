import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article.dart';

/// The newest exercise and health papers from PubMed (decided Dec 15).
/// PubMed's E-utilities are a free public REST API with no key, so
/// nothing secret lives in the app (like ExerciseDB, L6: GET + JSON).
///
/// Two calls, because that's how PubMed works:
///  1. esearch: "which papers match?" → a list of ids, newest added
///     first (PubMed's default; sorting by publication date puts journal
///     issues dated next year on top)
///  2. esummary: "tell me about these ids" → title, journal, date
class ResearchApi {
  // The client can be swapped for a fake one in tests (MockClient).
  ResearchApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'https://eutils.ncbi.nlm.nih.gov/entrez/eutils';

  /// Strength training and exercise for health, English, with an
  /// abstract (so the paper page has something to read).
  static const _topic =
      '(resistance training[Title] OR strength training[Title] '
      'OR exercise[Title] OR physical activity[Title]) '
      'AND english[Language] AND hasabstract';

  Future<List<Article>> latest({int count = 20}) async {
    final search = await _get('esearch.fcgi', {
      'db': 'pubmed',
      'term': _topic,
      'retmax': '$count',
      'retmode': 'json',
    });
    final ids = [
      for (final id in search['esearchresult']['idlist'] as List) id as String,
    ];
    if (ids.isEmpty) return const [];

    final summary = await _get('esummary.fcgi', {
      'db': 'pubmed',
      'id': ids.join(','),
      'retmode': 'json',
    });
    final result = summary['result'] as Map<String, dynamic>;
    return [
      // Same order as the search (newest first), skipping any id the
      // summary didn't return.
      for (final id in ids)
        if (result[id] is Map<String, dynamic>)
          Article.fromSummary(id, result[id] as Map<String, dynamic>),
    ];
  }

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, String> query,
  ) async {
    final uri = Uri.parse('$_base/$path').replace(queryParameters: query);
    final res = await _client.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw http.ClientException('${res.statusCode}');
    return json.decode(res.body) as Map<String, dynamic>;
  }
}
