import 'dart:convert';

import 'package:captain_link/services/research_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The Research tab's PubMed client, with a fake server (MockClient):
/// search → ids, summary → titles, kept in the search's order.
void main() {
  test('lists papers newest first, cleaned up, with a PubMed link', () async {
    final api = ResearchApi(
      client: MockClient((req) async {
        if (req.url.path.endsWith('esearch.fcgi')) {
          return http.Response(
            json.encode({
              'esearchresult': {
                'idlist': ['2', '1'],
              },
            }),
            200,
          );
        }
        return http.Response(
          json.encode({
            'result': {
              'uids': ['1', '2'],
              '1': {
                'title': 'Older paper.',
                'source': 'J Sport',
                'pubdate': '2026 Nov',
                'epubdate': '',
              },
              '2': {
                'title': 'Squats <i>in vivo</i>.',
                'fulljournalname': 'Journal of Strength',
                'pubdate': '2027 Mar',
                'epubdate': '2026 Dec 14',
              },
            },
          }),
          200,
        );
      }),
    );

    final list = await api.latest();

    expect([for (final a in list) a.pmid], ['2', '1']);
    expect(list.first.title, 'Squats in vivo'); // no tags, no full stop
    expect(list.first.journal, 'Journal of Strength');
    expect(list.first.date, '2026 Dec 14'); // online date first
    expect(list.last.journal, 'J Sport'); // short name as a fallback
    expect(list.last.date, '2026 Nov');
    expect(list.first.url, 'https://pubmed.ncbi.nlm.nih.gov/2/');
  });

  test('a server error is thrown, so the cached list stays', () async {
    final api = ResearchApi(
      client: MockClient((_) async => http.Response('busy', 503)),
    );
    expect(api.latest(), throwsA(isA<http.ClientException>()));
  });
}
