import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/coach_edit.dart';
import '../../models/exercise.dart';
import '../../services/coach_edit_service.dart';
import '../../services/custom_exercise_service.dart';
import '../../widgets/exercise_terms.dart';
import '../../widgets/photo_picker.dart';
import '../auth/auth_helpers.dart';

/// One editor for every exercise (decided Dec 14): name, body part,
/// photo, description, steps and a video (a link and/or an uploaded
/// file). [exercise] null = a brand-new custom exercise.
///
/// Where things are saved:
/// - a custom exercise's name, body part, description → its own doc in
///   library/{coachId}/exercises
/// - everything else, and ALL changes to a library exercise (name
///   included) → library/{coachId}/edits/{id}. The public library itself
///   never changes. Plans get a copy when the exercise is added.
///
/// [exercise] is the item WITHOUT my edit and [edit] is my edit (if
/// any), so we can tell "renamed" from "the library's own name".
///
/// Returns the exercise as saved (with my edit on top), or null when
/// the coach closed the editor without saving.
Future<Exercise?> showExerciseEditor(
  BuildContext context, {
  required String coachId,
  Exercise? exercise,
  CoachEdit? edit,
}) => showModalBottomSheet<Exercise>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.92,
    ),
    child: _Editor(coachId: coachId, exercise: exercise, edit: edit),
  ),
);

class _Editor extends StatefulWidget {
  const _Editor({required this.coachId, this.exercise, this.edit});

  final String coachId;
  final Exercise? exercise;
  final CoachEdit? edit;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  final _form = GlobalKey<FormState>();
  late final Exercise? _e = widget.exercise;
  late final CoachEdit? _ed = widget.edit;

  /// A coach's own exercise (or a new one): every field is theirs.
  late final bool _own = _e == null || _e.custom;

  late final _name = TextEditingController(text: _ed?.name ?? _e?.name);
  final _bodyPart = TextEditingController();
  late final _note = TextEditingController(text: _own ? _e?.note : _ed?.note);
  late final _steps = TextEditingController(text: _ed?.steps);
  late final _link = TextEditingController(text: _ed?.youtube);

  Uint8List? _newPhoto; // picked, uploaded on Save
  bool _removePhoto = false;
  ({Uint8List bytes, String type})? _newVideo; // picked, uploaded on Save
  bool _removeVideo = false;
  bool _busy = false;
  bool _bodyPartFilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Shown in the app's language (an Arabic coach sees "الصدر").
    // Needs the context's locale, so not in initState.
    final bp = _e?.bodyParts.firstOrNull;
    if (bp != null && !_bodyPartFilled) {
      _bodyPart.text = exerciseTerm(context, bp);
    }
    _bodyPartFilled = true;
  }

  @override
  void dispose() {
    for (final c in [_name, _bodyPart, _note, _steps, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  /// What was typed in Body part, as saved: a known one (typed in
  /// English OR Arabic) becomes the library's English key, so filters
  /// and translations keep working; anything else is kept as typed.
  String? _bodyPartValue() {
    final t = _bodyPart.text.trim();
    if (t.isEmpty) return null;
    for (final bp in bodyPartNames) {
      if (bp == t.toLowerCase() || exerciseTerm(context, bp) == t) return bp;
    }
    return t;
  }

  Future<void> _pickPhoto() async {
    final bytes = await pickProfilePhoto(context, maxSize: 1024);
    if (bytes != null) {
      setState(() {
        _newPhoto = bytes;
        _removePhoto = false;
      });
    }
  }

  Future<void> _pickVideo() async {
    final l10n = AppLocalizations.of(context);
    final v = await pickExerciseVideo(
      context,
      onTooBig: () => showSnack(context, l10n.videoTooBig),
    );
    if (v != null) {
      setState(() {
        _newVideo = v;
        _removeVideo = false;
      });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final nav = Navigator.of(context);
    final custom = context.read<CustomExerciseService>();
    final edits = context.read<CoachEditService>();
    final name = _name.text.trim();
    setState(() => _busy = true);
    try {
      var id = _e?.id ?? '';
      if (_own) {
        final mine = Exercise(
          id: id,
          name: name,
          bodyParts: [?_bodyPartValue()],
          note: _note.text.trim(),
          custom: true,
        );
        if (_e == null) {
          id = await custom.add(widget.coachId, mine);
        } else {
          await custom.update(widget.coachId, mine);
        }
      }
      await edits.save(
        widget.coachId,
        CoachEdit(
          exerciseId: id,
          // A library exercise: only a NEW name is saved, so typing the
          // original name back brings the library's own one back.
          name: _own || name == _e?.name ? null : name,
          photoUrl: _ed?.photoUrl,
          steps: _steps.text,
          note: _own ? null : _note.text,
          youtube: _link.text,
          videoUrl: _ed?.videoUrl,
        ),
        photo: _newPhoto,
        removePhoto: _removePhoto,
        video: _newVideo?.bytes,
        videoType: _newVideo?.type ?? 'video/mp4',
        removeVideo: _removeVideo,
      );
      // Read my edit back (it holds the uploaded photo/video links) and
      // hand the finished exercise to whoever opened the editor, so the
      // Library can show it again instead of dropping back to the grid.
      final saved = (await edits.watch(widget.coachId).first)[id];
      final base = _own
          ? Exercise(
              id: id,
              name: name,
              bodyParts: [?_bodyPartValue()],
              note: _note.text.trim(),
              custom: true,
            )
          : _e!;
      nav.pop(base.withEdit(saved));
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
    final oldPhoto = _removePhoto ? null : _ed?.photoUrl;
    final hasPhoto = _newPhoto != null || oldPhoto != null;
    final oldVideo = _removeVideo ? null : _ed?.videoUrl;
    final hasVideo = _newVideo != null || oldVideo != null;

    Widget title(String s) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        s,
        style: text.titleMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );

    // viewInsets.bottom = the keyboard's height: lifts the sheet above it.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _form,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
          children: [
            Text(
              _e == null ? l10n.newExercise : l10n.editExercise,
              style: text.headlineSmall,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              autofocus: _e == null,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.exerciseName),
              // Same limits as firestore.rules, so the problem shows here
              // instead of as a failed save.
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return l10n.fieldRequired;
                if (t.length > 60) return l10n.nameTooLong;
                return null;
              },
            ),
            if (_own) ...[
              const SizedBox(height: 12),
              _BodyPartField(controller: _bodyPart),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              minLines: 2,
              maxLines: 5,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: l10n.descriptionOptional,
                alignLabelWithHint: true,
              ),
            ),

            title(l10n.myPhoto),
            if (hasPhoto)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 180,
                  child: _newPhoto != null
                      ? Image.memory(_newPhoto!, fit: BoxFit.cover)
                      : Image.network(oldPhoto!, fit: BoxFit.cover),
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : _pickPhoto,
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

            title(l10n.videoTitle),
            TextFormField(
              controller: _link,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: l10n.videoLink,
                prefixIcon: const Icon(Icons.link),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return null;
                final u = Uri.tryParse(t);
                final ok =
                    u != null &&
                    (u.scheme == 'https' || u.scheme == 'http') &&
                    u.host.contains('.');
                return ok ? null : l10n.notALink;
              },
            ),
            if (hasVideo)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.play_circle_outline),
                title: Text(
                  _newVideo != null
                      ? l10n.videoReady(
                          (_newVideo!.bytes.length / (1024 * 1024))
                              .toStringAsFixed(1),
                        )
                      : l10n.videoUploaded,
                ),
              ),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : _pickVideo,
                  icon: const Icon(Icons.video_call_outlined),
                  label: Text(hasVideo ? l10n.changeVideo : l10n.addVideo),
                ),
                if (hasVideo)
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _newVideo = null;
                            _removeVideo = true;
                          }),
                    icon: const Icon(Icons.videocam_off_outlined),
                    label: Text(l10n.removeVideo),
                  ),
              ],
            ),

            title(l10n.howToDoIt),
            TextFormField(
              controller: _steps,
              minLines: 3,
              maxLines: 8,
              maxLength: 2000,
              decoration: InputDecoration(
                labelText: l10n.mySteps,
                helperText: l10n.myStepsHelp,
                helperMaxLines: 2,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        if (_newVideo != null) ...[
                          const SizedBox(width: 10),
                          Text(l10n.uploadingVideo),
                        ],
                      ],
                    )
                  : Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// Body part: pick one of the library's (shown in the app's language)
/// OR type your own (decided Dec 14). RawAutocomplete = a text field
/// that suggests matching options while typing but accepts any text.
/// It needs a FocusNode we own (and dispose), hence a StatefulWidget.
class _BodyPartField extends StatefulWidget {
  const _BodyPartField({required this.controller});

  final TextEditingController controller;

  @override
  State<_BodyPartField> createState() => _BodyPartFieldState();
}

class _BodyPartFieldState extends State<_BodyPartField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final names = [for (final bp in bodyPartNames) exerciseTerm(context, bp)];
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsBuilder: (value) {
        final q = value.text.trim().toLowerCase();
        return q.isEmpty
            ? names
            : names.where((n) => n.toLowerCase().contains(q));
      },
      fieldViewBuilder: (context, c, focus, onSubmit) => TextFormField(
        controller: c,
        focusNode: focus,
        maxLength: 40,
        decoration: InputDecoration(
          labelText: l10n.bodyPart,
          helperText: l10n.bodyPartHelp,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240, maxWidth: 320),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final o in options)
                  ListTile(title: Text(o), onTap: () => onSelected(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
