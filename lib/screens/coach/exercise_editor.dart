import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/coach_edit.dart';
import '../../models/exercise.dart';
import '../../services/coach_edit_service.dart';
import '../../widgets/photo_picker.dart';
import '../auth/auth_helpers.dart';

/// "Edit photo & steps" (decided Dec 13): the coach's own picture and
/// default steps for one exercise, library or custom. Saved once in the
/// coach's library; every plan the exercise is added to afterwards gets
/// a copy, so their clients see it too.
Future<void> showExerciseEditor(
  BuildContext context, {
  required String coachId,
  required Exercise exercise,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _Editor(coachId: coachId, exercise: exercise),
);

class _Editor extends StatefulWidget {
  const _Editor({required this.coachId, required this.exercise});

  final String coachId;
  final Exercise exercise;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final _steps = TextEditingController(text: widget.exercise.coachSteps);
  Uint8List? _newPhoto; // picked but not uploaded yet
  bool _removePhoto = false;
  bool _busy = false;

  @override
  void dispose() {
    _steps.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final bytes = await pickProfilePhoto(context, maxSize: 1024);
    if (bytes != null) {
      setState(() {
        _newPhoto = bytes;
        _removePhoto = false;
      });
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await context.read<CoachEditService>().save(
        widget.coachId,
        CoachEdit(
          exerciseId: widget.exercise.id,
          photoUrl: widget.exercise.photoUrl,
          steps: _steps.text,
        ),
        photo: _newPhoto,
        removePhoto: _removePhoto,
      );
      nav.pop();
    } catch (_) {
      if (mounted) showSnack(context, l10n.authErrGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final oldUrl = _removePhoto ? null : widget.exercise.photoUrl;
    final hasPhoto = _newPhoto != null || oldUrl != null;

    // viewInsets.bottom = the keyboard's height: lifts the sheet above it.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
        children: [
          Text(widget.exercise.name, style: text.headlineSmall),
          const SizedBox(height: 16),
          Text(l10n.myPhoto, style: text.titleSmall),
          const SizedBox(height: 8),
          if (hasPhoto)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 200,
                child: _newPhoto != null
                    ? Image.memory(_newPhoto!, fit: BoxFit.cover)
                    : Image.network(oldUrl!, fit: BoxFit.cover),
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: _busy ? null : _pick,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text(hasPhoto ? l10n.changePhoto : l10n.addPhoto),
              ),
              if (hasPhoto)
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _newPhoto = null;
                          _removePhoto = true;
                        }),
                  icon: const Icon(Icons.hide_image_outlined),
                  label: Text(l10n.removePhoto),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _steps,
            minLines: 3,
            maxLines: 8,
            maxLength: 2000,
            decoration: InputDecoration(
              labelText: l10n.mySteps,
              helperText: l10n.myStepsHelp,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
