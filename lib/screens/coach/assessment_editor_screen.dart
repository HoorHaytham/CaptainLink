import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/l10n/gen/app_localizations.dart';
import '../../models/assessment.dart';
import '../../services/assessment_service.dart';
import '../../widgets/assessments_view.dart';
import '../../widgets/format.dart';
import '../../widgets/photo_picker.dart';
import '../auth/auth_helpers.dart';

const _maxBytes = 10 * 1024 * 1024; // same as the bucket's limit
const _maxPhotos = 6; // same as the rules

/// Coach creates or edits one assessment (SPEC §5): from the template
/// (measurements + custom results) and/or an uploaded file (PDF or
/// image), plus photos. Opened as a full-screen page.
class AssessmentEditorScreen extends StatefulWidget {
  const AssessmentEditorScreen({super.key, required this.linkId, this.old});

  final String linkId;
  final Assessment? old; // null = new

  @override
  State<AssessmentEditorScreen> createState() => _AssessmentEditorScreenState();
}

/// A file picked on this phone, not uploaded yet.
class _Pending {
  const _Pending(this.name, this.bytes);
  final String name;
  final Uint8List bytes;
}

class _AssessmentEditorScreenState extends State<AssessmentEditorScreen> {
  late DateTime _date = widget.old?.date ?? DateTime.now();
  late final Map<Metric, TextEditingController> _fields = {
    for (final m in Metric.values)
      m: TextEditingController(
        text: widget.old?.value(m) == null
            ? ''
            : formatValue(widget.old!.value(m)!),
      ),
  };
  late final List<CustomResult> _custom = [...?widget.old?.custom];
  late final _note = TextEditingController(text: widget.old?.note ?? '');

  // Files: what's already saved, what's new on this phone, and what the
  // coach removed (deleted from Storage only AFTER a successful save).
  late String? _filePath = widget.old?.filePath;
  late String? _fileName = widget.old?.fileName;
  _Pending? _newFile;
  late final List<String> _photoPaths = [...?widget.old?.photoPaths];
  final List<_Pending> _newPhotos = [];
  final List<String> _removed = [];
  bool _saving = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    // L3: showDatePicker returns the chosen day, or null on cancel.
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _attachFile() async {
    final l10n = AppLocalizations.of(context);
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (f == null) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    if (bytes.length > _maxBytes) return showSnack(context, l10n.fileTooBig);
    final ext = (f.extension ?? 'pdf').toLowerCase().replaceAll('.', '');
    setState(() {
      if (_filePath != null) _removed.add(_filePath!);
      _filePath = null;
      _fileName = f.name;
      // Saved under a fixed, safe name; the original name is only shown.
      _newFile = _Pending('report.$ext', bytes);
    });
  }

  void _removeFile() => setState(() {
    if (_filePath != null) _removed.add(_filePath!);
    _filePath = null;
    _fileName = null;
    _newFile = null;
  });

  Future<void> _addPhoto() async {
    final bytes = await pickProfilePhoto(context, maxSize: 1280);
    if (bytes == null) return;
    final name = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
    setState(() => _newPhotos.add(_Pending(name, bytes)));
  }

  Future<void> _addCustom() async {
    final r = await showDialog<CustomResult>(
      context: context,
      builder: (_) => const _CustomResultDialog(),
    );
    if (r != null) setState(() => _custom.add(r));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final service = context.read<AssessmentService>();
    final results = <String, num>{
      // `key: ?value` leaves the entry out when the value is null
      // (empty or not a number).
      for (final e in _fields.entries) e.key.key: ?parseNum(e.value.text),
    };
    final hasFile = _filePath != null || _newFile != null;
    if (results.isEmpty && _custom.isEmpty && !hasFile) {
      return showSnack(context, l10n.assessmentEmpty);
    }
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final id = widget.old?.id ?? service.newId(widget.linkId);
      // 1) Files first, into this assessment's folder…
      Future<String> up(_Pending p) => service.upload(
        linkId: widget.linkId,
        id: id,
        name: p.name,
        bytes: p.bytes,
      );
      final filePath = _newFile != null ? await up(_newFile!) : _filePath;
      final photos = [..._photoPaths, for (final p in _newPhotos) await up(p)];
      // 2) …then the details (the rules check the file's folder).
      await service.save(
        Assessment(
          id: id,
          linkId: widget.linkId,
          date: _date,
          results: results,
          custom: _custom,
          note: _note.text.trim(),
          filePath: filePath,
          fileName: filePath == null ? null : _fileName,
          photoPaths: photos,
        ),
      );
      // 3) Old files the coach removed. Same name re-uploaded = replaced
      // already, so don't delete it.
      final gone = _removed.where((p) => p != filePath).toList();
      for (final p in gone) {
        service.removeFile(p).ignore(); // best effort
      }
      nav.pop();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final photoCount = _photoPaths.length + _newPhotos.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.old == null ? l10n.assessmentNew : l10n.assessmentEdit,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            if (_saving) const LinearProgressIndicator(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(
                l10n.assessmentDate,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                shortDate(context, _date),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.assessmentTemplate,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            // Two number fields per row.
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final m in Metric.values)
                  SizedBox(
                    width: (MediaQuery.sizeOf(context).width - 52) / 2,
                    child: TextField(
                      controller: _fields[m],
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9٠-٩.,٫]'),
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: metricName(l10n, m),
                        suffixText: unitText(context, m.unit),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.assessmentCustom,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            for (final (i, r) in _custom.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${formatValue(r.value)} ${r.unit}'.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: l10n.remove,
                  onPressed: () => setState(() => _custom.removeAt(i)),
                  icon: const Icon(Icons.close),
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _custom.length < 30 ? _addCustom : null,
                icon: const Icon(Icons.add),
                label: Text(l10n.assessmentAddCustom),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLength: 1000,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(labelText: l10n.noteOptional),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.assessmentFile,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            if (_fileName != null)
              Card(
                child: ListTile(
                  leading: Icon(
                    _fileName!.toLowerCase().endsWith('.pdf')
                        ? Icons.picture_as_pdf_outlined
                        : Icons.image_outlined,
                  ),
                  title: Text(
                    _fileName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    tooltip: l10n.remove,
                    onPressed: _removeFile,
                    icon: const Icon(Icons.close),
                  ),
                ),
              )
            else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: _attachFile,
                  icon: const Icon(Icons.attach_file),
                  label: Text(l10n.assessmentAttach),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              l10n.assessmentPhotos,
              style: text.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in _photoPaths)
                    _Thumb(
                      image: SignedImage(p),
                      onRemove: () => setState(() {
                        _photoPaths.remove(p);
                        _removed.add(p);
                      }),
                    ),
                  for (final p in _newPhotos)
                    _Thumb(
                      image: Image.memory(p.bytes, fit: BoxFit.cover),
                      onRemove: () => setState(() => _newPhotos.remove(p)),
                    ),
                  if (photoCount < _maxPhotos)
                    SizedBox(
                      width: 80,
                      child: OutlinedButton(
                        onPressed: _addPhoto,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Icon(Icons.add_a_photo_outlined),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.image, required this.onRemove});

  final Widget image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: 80, height: 96, child: image),
        ),
        PositionedDirectional(
          top: 0,
          end: 0,
          child: IconButton.filledTonal(
            visualDensity: VisualDensity.compact,
            iconSize: 16,
            onPressed: onRemove,
            icon: const Icon(Icons.close),
          ),
        ),
      ],
    ),
  );
}

/// "Grip strength · 42 · kg"
class _CustomResultDialog extends StatefulWidget {
  const _CustomResultDialog();

  @override
  State<_CustomResultDialog> createState() => _CustomResultDialogState();
}

class _CustomResultDialogState extends State<_CustomResultDialog> {
  final _name = TextEditingController();
  final _value = TextEditingController();
  final _unit = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    _unit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final value = parseNum(_value.text);
    final ok = _name.text.trim().isNotEmpty && value != null;
    return AlertDialog(
      title: Text(l10n.assessmentAddCustom),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 40,
            decoration: InputDecoration(labelText: l10n.name),
            onChanged: (_) => setState(() {}),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _value,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: l10n.resultValue),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 90,
                child: TextField(
                  controller: _unit,
                  maxLength: 10,
                  decoration: InputDecoration(
                    labelText: l10n.resultUnit,
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: ok
              ? () => Navigator.pop(
                  context,
                  CustomResult(_name.text.trim(), value, _unit.text.trim()),
                )
              : null,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
