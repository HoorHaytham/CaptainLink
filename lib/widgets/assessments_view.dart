import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/assessment.dart';
import '../services/assessment_service.dart';
import 'format.dart';
import 'states.dart';

/// A link's assessments, newest first, each compared with the one
/// before it (SPEC §5). Used by the coach's Assessments tab (with
/// [onEdit]/[onDelete]) and read-only on the client's Progress screen.
class AssessmentsList extends StatefulWidget {
  const AssessmentsList({
    super.key,
    required this.linkId,
    this.onEdit,
    this.onDelete,
    this.emptyText,
    this.header,
  });

  final String linkId;
  final void Function(Assessment a)? onEdit;
  final void Function(Assessment a)? onDelete;
  final String? emptyText; // null = show nothing when there are none
  final Widget? header; // shown above the cards (only when there are some)

  @override
  State<AssessmentsList> createState() => _AssessmentsListState();
}

class _AssessmentsListState extends State<AssessmentsList> {
  late final Stream<List<Assessment>> _all = context
      .read<AssessmentService>()
      .watch(widget.linkId);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Assessment>>(
      stream: _all,
      builder: (context, snap) {
        final all = snap.data ?? const <Assessment>[];
        if (all.isEmpty) {
          // With no emptyText this list is an optional section (client
          // Progress): it stays hidden while loading, empty or failed.
          if (widget.emptyText == null) return const SizedBox.shrink();
          return snapshotState(snap) ??
              EmptyState(
                icon: Icons.monitor_weight_outlined,
                message: widget.emptyText!,
              );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.header != null) ...[
              widget.header!,
              const SizedBox(height: 8),
            ],
            for (final a in all)
              _AssessmentCard(
                a: a,
                all: all,
                onEdit: widget.onEdit,
                onDelete: widget.onDelete,
              ),
          ],
        );
      },
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard({
    required this.a,
    required this.all,
    this.onEdit,
    this.onDelete,
  });

  final Assessment a;
  final List<Assessment> all;
  final void Function(Assessment a)? onEdit;
  final void Function(Assessment a)? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final metrics = [
      for (final m in Metric.values)
        if (a.value(m) != null) m,
    ];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    shortDate(context, a.date),
                    style: text.titleMedium,
                  ),
                ),
                if (a.filePath != null)
                  Chip(
                    label: Text(l10n.assessmentFromFile),
                    visualDensity: VisualDensity.compact,
                  ),
                if (onEdit != null)
                  PopupMenuButton<bool>(
                    onSelected: (edit) => edit ? onEdit!(a) : onDelete?.call(a),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: true, child: Text(l10n.edit)),
                      PopupMenuItem(value: false, child: Text(l10n.delete)),
                    ],
                  )
                else
                  const SizedBox(height: 40),
              ],
            ),
            if (metrics.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in metrics)
                    _MetricTile(
                      label: metricName(l10n, m),
                      value: '${formatValue(a.value(m)!)} ${m.unit}',
                      change: changeSince(all, a, m),
                      unit: m.unit,
                    ),
                ],
              ),
            ],
            if (a.custom.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final r in a.custom)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${r.name}: ${formatValue(r.value)} ${r.unit}'.trim(),
                  ),
                ),
            ],
            if (a.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(a.note, style: text.bodyMedium?.copyWith(color: c.muted)),
            ],
            if (a.filePath != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => openAssessmentFile(context, a),
                icon: Icon(
                  a.fileIsPdf
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined,
                ),
                label: Text(l10n.assessmentOpenFile),
              ),
            ],
            if (a.photoPaths.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 90,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: a.photoPaths.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => GestureDetector(
                    onTap: () => _showImage(context, a.photoPaths[i]),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 72,
                        child: SignedImage(a.photoPaths[i]),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Weight 80.5 kg  −1.2 vs last". The arrow only says up or down:
/// whether that's good depends on the goal, so no red/green.
class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.change,
    required this.unit,
  });

  final String label;
  final String value;
  final num? change;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = Theme.of(context).extension<AppColors>()!;
    final ch = change;
    return Container(
      width: 140,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelMedium?.copyWith(color: c.muted)),
          Text(value, style: text.titleMedium),
          if (ch != null && ch != 0)
            Text(
              '${ch > 0 ? '↑ +' : '↓ −'}${formatValue(ch.abs())} $unit '
              '${l10n.vsLast}',
              style: text.labelSmall?.copyWith(color: c.muted),
            ),
        ],
      ),
    );
  }
}

/// An image from the private `assessments` bucket (signed link).
class SignedImage extends StatelessWidget {
  const SignedImage(this.path, {super.key, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return FutureBuilder<String>(
      future: context.read<AssessmentService>().url(path),
      builder: (context, snap) {
        if (snap.hasError) {
          return ColoredBox(
            color: c.border,
            child: const Center(child: Icon(Icons.broken_image_outlined)),
          );
        }
        if (!snap.hasData) return ColoredBox(color: c.border);
        return Image.network(snap.data!, fit: fit);
      },
    );
  }
}

void _showImage(BuildContext context, String path) => showDialog<void>(
  context: context,
  builder: (_) => Dialog(
    clipBehavior: Clip.antiAlias,
    child: SignedImage(path, fit: BoxFit.contain),
  ),
);

/// PDF → the phone's own viewer (url_launcher); image → shown here.
Future<void> openAssessmentFile(BuildContext context, Assessment a) async {
  final failed = AppLocalizations.of(context).couldNotOpen;
  final messenger = ScaffoldMessenger.of(context);
  if (!a.fileIsPdf) return _showImage(context, a.filePath!);
  try {
    final url = await context.read<AssessmentService>().url(a.filePath!);
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) throw StateError('no app');
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}
