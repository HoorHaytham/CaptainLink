import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/l10n/gen/app_localizations.dart';

/// Asks "Camera or Gallery?", then opens it (L9: image_picker).
/// Returns the photo's bytes, or null if the user cancels.
/// [maxSize]: 512 px for avatars; progress photos use more (1280).
Future<Uint8List?> pickProfilePhoto(
  BuildContext context, {
  double maxSize = 512,
}) async {
  final l10n = AppLocalizations.of(context);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useRootNavigator: true, // above the floating nav bar
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(
              l10n.camera,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(
              l10n.gallery,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;

  // Shrink before upload: 512 px and 80% JPEG quality is plenty for an
  // avatar, and keeps the file around 50 KB instead of several MB.
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: maxSize,
    maxHeight: maxSize,
    imageQuality: 80,
  );
  return file?.readAsBytes();
}

/// "Record or pick a video" (decided Dec 14: exercise videos). Up to a
/// minute, and at most 50 MB (the bucket's limit), checked here so the
/// coach hears it before a long upload fails.
/// Returns the bytes and their type, or null when cancelled.
Future<({Uint8List bytes, String type})?> pickExerciseVideo(
  BuildContext context, {
  required void Function() onTooBig,
}) async {
  final l10n = AppLocalizations.of(context);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.videocam_outlined),
            title: Text(
              l10n.recordVideo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.video_library_outlined),
            title: Text(
              l10n.gallery,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  final file = await ImagePicker().pickVideo(
    source: source,
    maxDuration: const Duration(minutes: 1),
  );
  if (file == null) return null;
  if (await file.length() > 50 * 1024 * 1024) {
    onTooBig();
    return null;
  }
  final mov = file.path.toLowerCase().endsWith('.mov');
  return (
    bytes: await file.readAsBytes(),
    type: mov ? 'video/quicktime' : 'video/mp4',
  );
}
