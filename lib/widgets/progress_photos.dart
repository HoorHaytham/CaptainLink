import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/l10n/gen/app_localizations.dart';
import '../app/theme.dart';
import '../models/link.dart';
import '../models/progress_photo.dart';
import '../services/photo_service.dart';
import 'format.dart';
import 'photo_picker.dart';

/// A picture from the PRIVATE bucket: first get a signed link, then load it.
class PrivatePhoto extends StatelessWidget {
  const PrivatePhoto(this.path, {super.key, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return FutureBuilder<String>(
      future: context.read<PhotoService>().url(path),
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

/// Client's Progress tab: my photos grid + "Add photo".
/// Private by default; each photo can be sent to [link]'s coach.
class ProgressPhotosSection extends StatefulWidget {
  const ProgressPhotosSection({super.key, required this.uid, this.link});

  final String uid;
  final Link? link; // null = no coach yet: nothing to send to

  @override
  State<ProgressPhotosSection> createState() => _ProgressPhotosSectionState();
}

class _ProgressPhotosSectionState extends State<ProgressPhotosSection> {
  late final Stream<List<ProgressPhoto>> _photos = context
      .read<PhotoService>()
      .watchMine(widget.uid);
  bool _uploading = false;

  Future<void> _add() async {
    final service = context.read<PhotoService>();
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).photoUploadFailed;
    final bytes = await pickProfilePhoto(context, maxSize: 1280);
    if (bytes == null) return;
    setState(() => _uploading = true);
    try {
      await service.add(widget.uid, bytes);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = Theme.of(context).extension<AppColors>()!;
    return StreamBuilder<List<ProgressPhoto>>(
      stream: _photos,
      builder: (context, snap) {
        final list = snap.data ?? const <ProgressPhoto>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.progressPhotos,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _uploading
                    ? const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton.icon(
                        onPressed: _add,
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: Text(l10n.addProgressPhoto),
                      ),
              ],
            ),
            Text(
              l10n.photosPrivateNote,
              style: TextStyle(color: c.muted, fontSize: 13),
            ),
            const SizedBox(height: 10),
            // GridView inside a ListView: shrinkWrap + no own scrolling,
            // so the page scrolls as one.
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              // Max tile width instead of a fixed count: 3 per row on a
              // phone, more in landscape or on a tablet (L4).
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 140,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, i) =>
                  _Thumb(photo: list[i], onTap: () => _open(list[i])),
            ),
          ],
        );
      },
    );
  }

  void _open(ProgressPhoto p) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PhotoSheet(photo: p, link: widget.link),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.photo, required this.onTap});

  final ProgressPhoto photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColors>()!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PrivatePhoto(photo.path),
          _DateTag(photo.createdAt),
          if (photo.sharedWithCoach)
            PositionedDirectional(
              top: 6,
              end: 6,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: c.progress,
                child: Icon(Icons.send, size: 13, color: c.onProgress),
              ),
            ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: onTap),
          ),
        ],
      ),
    );
  }
}

/// The day a photo was taken, on a dark fade at its bottom (#25), so
/// photos can be compared week by week.
class _DateTag extends StatelessWidget {
  const _DateTag(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 4),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xAA000000)],
        ),
      ),
      child: Text(
        shortDate(context, date),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

/// Big photo + Send to coach / Stop sharing / Delete.
class _PhotoSheet extends StatefulWidget {
  const _PhotoSheet({required this.photo, required this.link});

  final ProgressPhoto photo;
  final Link? link;

  @override
  State<_PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends State<_PhotoSheet> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).saveFailed;
    setState(() => _busy = true);
    try {
      await action();
      nav.pop();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<PhotoService>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deletePhoto),
        content: Text(l10n.deletePhotoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (yes == true) await _run(() => service.delete(widget.photo));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final service = context.read<PhotoService>();
    final p = widget.photo;
    final link = widget.link;
    final canShare = link != null && link.isActive;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PrivatePhoto(p.path, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              p.sharedWithCoach
                  ? '${shortDate(context, p.createdAt)} · ${l10n.sentToCoach}'
                  : shortDate(context, p.createdAt),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            if (_busy)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (p.sharedWithCoach)
                OutlinedButton.icon(
                  onPressed: () => _run(() => service.unshare(p)),
                  icon: const Icon(Icons.cancel_schedule_send_outlined),
                  label: Text(l10n.unsend),
                )
              else if (canShare)
                FilledButton.icon(
                  onPressed: () => _run(() => service.share(p, link.coachId)),
                  icon: const Icon(Icons.send),
                  label: Text(l10n.sendToCoach),
                ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.deletePhoto),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Coach's client page: the photos this client sent. Hidden if none.
class SharedPhotosStrip extends StatefulWidget {
  const SharedPhotosStrip({
    super.key,
    required this.coachId,
    required this.clientId,
  });

  final String coachId;
  final String clientId;

  @override
  State<SharedPhotosStrip> createState() => _SharedPhotosStripState();
}

class _SharedPhotosStripState extends State<SharedPhotosStrip> {
  late final Stream<List<ProgressPhoto>> _photos = context
      .read<PhotoService>()
      .watchShared(widget.coachId, widget.clientId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<ProgressPhoto>>(
      stream: _photos,
      builder: (context, snap) {
        final list = snap.data ?? const <ProgressPhoto>[];
        if (list.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.progressPhotos,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 110,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final p = list[i];
                    return GestureDetector(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => Dialog(
                          clipBehavior: Clip.antiAlias,
                          child: PrivatePhoto(
                            p.sharedPath!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 90,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              PrivatePhoto(p.sharedPath!),
                              _DateTag(p.createdAt),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
