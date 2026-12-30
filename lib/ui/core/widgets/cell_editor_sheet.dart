import 'package:flutter/material.dart';

/// Result returned from [showCellEditorSheet].
@immutable
class CellEditorResult {
  const CellEditorResult({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;
}

/// Bottom sheet to create or edit a Mandala cell's title and optional description.
Future<CellEditorResult?> showCellEditorSheet(
  BuildContext context, {
  required String heading,
  String initialTitle = '',
  String initialDescription = '',
  String saveLabel = 'Save',
  bool focusDescription = false,
}) {
  return showModalBottomSheet<CellEditorResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _CellEditorSheet(
      heading: heading,
      initialTitle: initialTitle,
      initialDescription: initialDescription,
      saveLabel: saveLabel,
      focusDescription: focusDescription,
    ),
  );
}

class _CellEditorSheet extends StatefulWidget {
  const _CellEditorSheet({
    required this.heading,
    required this.initialTitle,
    required this.initialDescription,
    required this.saveLabel,
    required this.focusDescription,
  });

  final String heading;
  final String initialTitle;
  final String initialDescription;
  final String saveLabel;
  final bool focusDescription;

  @override
  State<_CellEditorSheet> createState() => _CellEditorSheetState();
}

class _CellEditorSheetState extends State<_CellEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  bool _showDescriptionField = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descController = TextEditingController(text: widget.initialDescription);
    _showDescriptionField =
        widget.focusDescription || widget.initialDescription.trim().isNotEmpty;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop(
      CellEditorResult(
        title: title,
        description: _descController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canSave = _titleController.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.heading,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleController,
            autofocus: !widget.focusDescription,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: _showDescriptionField
                ? TextInputAction.next
                : TextInputAction.done,
            maxLength: 60,
            decoration: const InputDecoration(
              labelText: 'Title',
              hintText: 'Short clear goal or action',
              counterText: '',
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (!_showDescriptionField) _submit();
            },
          ),
          const SizedBox(height: 10),
          if (!_showDescriptionField)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _showDescriptionField = true),
                icon: const Icon(Icons.notes_rounded, size: 18),
                label: const Text('Add description'),
              ),
            )
          else
            TextField(
              controller: _descController,
              autofocus: widget.focusDescription,
              textCapitalization: TextCapitalization.sentences,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Description / Notes (optional)',
                hintText: 'Write details, milestones, or why this matters...',
                alignLabelWithHint: true,
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: canSave ? _submit : null,
                  child: Text(widget.saveLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
