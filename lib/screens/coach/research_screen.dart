import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/article.dart';
import '../../providers/research_provider.dart';
import '../../widgets/states.dart';

/// Coach's Research tab: the newest exercise and health papers. Just the
/// title, journal and date; a tap opens the paper on PubMed.
class ResearchScreen extends StatelessWidget {
  const ResearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = context.watch<ResearchProvider>();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        // Pull down to check for newer papers.
        child: RefreshIndicator(
          onRefresh: r.refresh,
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 120),
            children: [
              Text(l10n.researchTitle, style: text.headlineMedium),
              const SizedBox(height: 4),
              Text(l10n.researchSubtitle, style: text.bodyMedium),
              const SizedBox(height: 16),
              if (r.items.isEmpty && r.loading)
                const LoadingState()
              else if (r.items.isEmpty && r.failed)
                EmptyState(
                  icon: Icons.cloud_off_outlined,
                  message: l10n.researchLoadFailed,
                  action: OutlinedButton.icon(
                    onPressed: r.refresh,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
                )
              else if (r.items.isEmpty)
                EmptyState(
                  icon: Icons.science_outlined,
                  message: l10n.researchEmpty,
                ),
              for (final a in r.items) _ArticleTile(article: a),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile({required this.article});

  final Article article;

  Future<void> _open(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final ok = await launchUrl(
      Uri.parse(article.url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.cantOpenLink)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final meta = [
      article.journal,
      article.date,
    ].where((s) => s.isNotEmpty).join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        // Papers are in English: keep the title left-to-right even in
        // the Arabic app, so it reads correctly.
        title: Text(
          article.title,
          style: text.titleSmall,
          textDirection: TextDirection.ltr,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
          ),
        ),
        trailing: const Icon(Icons.open_in_new, size: 20),
        onTap: () => _open(context),
      ),
    );
  }
}
