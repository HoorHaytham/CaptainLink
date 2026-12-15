/// One research paper from PubMed: just enough to list it and open it.
class Article {
  const Article({
    required this.pmid,
    required this.title,
    required this.journal,
    required this.date,
  });

  final String pmid; // PubMed's id for the paper
  final String title;
  final String journal;
  final String date; // as PubMed writes it, e.g. "2026 Dec 12"

  /// The paper's page on PubMed (opens in the browser).
  String get url => 'https://pubmed.ncbi.nlm.nih.gov/$pmid/';

  /// From one entry of PubMed's esummary answer. Titles can hold HTML
  /// tags (<i>in vivo</i>) and end with a full stop: both removed.
  factory Article.fromSummary(String pmid, Map<String, dynamic> m) => Article(
    pmid: pmid,
    title: (m['title'] as String? ?? '')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\.$'), '')
        .trim(),
    journal: m['fulljournalname'] as String? ?? m['source'] as String? ?? '',
    // Online date when there is one (the print issue can be months
    // later), else the issue date.
    date: [
      m['epubdate'],
      m['pubdate'],
    ].whereType<String>().firstWhere((d) => d.isNotEmpty, orElse: () => ''),
  );

  // For the SharedPreferences cache.
  Map<String, dynamic> toMap() => {
    'pmid': pmid,
    'title': title,
    'journal': journal,
    'date': date,
  };

  factory Article.fromMap(Map<String, dynamic> m) => Article(
    pmid: m['pmid'] as String,
    title: m['title'] as String,
    journal: m['journal'] as String,
    date: m['date'] as String,
  );
}
