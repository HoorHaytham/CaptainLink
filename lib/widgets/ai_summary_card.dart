import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/weekly_summary.dart';
import '../screens/auth/auth_helpers.dart';
import '../services/summary_service.dart';
import 'format.dart';

/// The Pro "AI weekly summary" card on the coach's client page (SPEC §5).
/// Free coaches see what it does (the upgrade hook, SPEC §7); Pro coaches
/// tap Write → our server asks Gemini → the saved summary streams in.
class AiSummaryCard extends StatefulWidget {
  const AiSummaryCard({
    super.key,
    required this.linkId,
    required this.weekStart,
    required this.isPro,
    required this.canWrite,
  });

  final String linkId;
  final DateTime weekStart; // midnight of the week's first day
  final bool isPro;
  final bool canWrite; // false on a paused link (read-only)

  @override
  State<AiSummaryCard> createState() => _AiSummaryCardState();
}

class _AiSummaryCardState extends State<AiSummaryCard> {
  late final Stream<WeeklySummary?> _summary = context
      .read<SummaryService>()
      .watch(widget.linkId, widget.weekStart);
  bool _writing = false;
  // The language we already rewrote it in automatically (once each).
  String? _autoLang;

  Future<void> _write() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _writing = true);
    try {
      await context.read<SummaryService>().generate(
        widget.linkId,
        widget.weekStart,
        lang: Localizations.localeOf(context).languageCode,
      );
    } on FunctionException catch (e) {
      debugPrint('summary failed: ${e.status} ${e.details}');
      final busy = e.status == 429;
      if (mounted) showSnack(context, busy ? l10n.aiBusy : l10n.aiFailed);
    } catch (e) {
      debugPrint('summary failed: $e');
      if (mounted) showSnack(context, l10n.aiFailed); // e.g. offline
    } finally {
      if (mounted) setState(() => _writing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.aiSummary, style: text.titleMedium)),
                _ProChip(),
              ],
            ),
            const SizedBox(height: 12),
            if (!widget.isPro)
              Text(
                l10n.aiProOnly,
                style: text.bodyMedium?.copyWith(color: c.muted),
              )
            else
              StreamBuilder<WeeklySummary?>(
                stream: _summary,
                builder: (context, snap) {
                  final s = snap.data;
                  // Written in the other language (the coach switched
                  // since): write it again in the one the app shows now.
                  final lang = Localizations.localeOf(context).languageCode;
                  if (s != null &&
                      s.lang != lang &&
                      widget.canWrite &&
                      !_writing &&
                      _autoLang != lang) {
                    _autoLang = lang;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _write();
                    });
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (s != null)
                        _Body(summary: s, weekStart: widget.weekStart),
                      if (_writing) ...[
                        const LinearProgressIndicator(),
                        const SizedBox(height: 8),
                        Text(l10n.aiWriting, style: text.bodySmall),
                      ] else if (widget.canWrite)
                        s == null
                            ? FilledButton.icon(
                                onPressed: _write,
                                icon: const Icon(Icons.auto_awesome),
                                label: Text(l10n.aiWrite),
                              )
                            : TextButton.icon(
                                onPressed: _write,
                                icon: const Icon(Icons.refresh),
                                label: Text(l10n.aiRewrite),
                              ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.aiPrivacy,
                        style: text.bodySmall?.copyWith(color: c.muted),
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ProChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.progress,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Pro', // product name, same in both languages
        style: TextStyle(color: c.onProgress, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// The summary itself: headline, sessions, wins, stalled, focus.
class _Body extends StatelessWidget {
  const _Body({required this.summary, required this.weekStart});

  final WeeklySummary summary;
  final DateTime weekStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final s = summary;

    Widget section(String title, List<String> lines, IconData icon) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.labelLarge),
          for (final l in lines)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l)),
                ],
              ),
            ),
        ],
      ),
    );

    final at = s.createdAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Which week this is about, and how fresh it is (#30).
        if (at != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.aiCovers(
                shortDate(context, weekStart),
                DateUtils.isSameDay(at, DateTime.now())
                    ? TimeOfDay.fromDateTime(at).format(context)
                    : shortDate(context, at),
              ),
              style: text.labelSmall?.copyWith(color: c.muted),
            ),
          ),
        Text(s.headline, style: text.titleSmall),
        const SizedBox(height: 4),
        Text(s.sessions),
        if (s.missed.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(s.missed, style: TextStyle(color: c.muted)),
        ],
        if (s.wins.isNotEmpty) section(l10n.aiWins, s.wins, Icons.arrow_upward),
        if (s.stalled.isNotEmpty)
          section(l10n.aiStalled, s.stalled, Icons.trending_flat),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.soft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.focusThisWeek ? l10n.aiFocusThisWeek : l10n.aiFocus,
                style: text.labelLarge?.copyWith(color: c.onSoft),
              ),
              const SizedBox(height: 4),
              Text(s.focus, style: TextStyle(color: c.onSoft)),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
