import 'package:flutter/material.dart';

import '../../../../domain/models/mandala_project.dart';
import '../theme/app_theme.dart';

/// Mandatory 3-step confirmation dialog before permanently deleting a project.
///
/// Step 1: Impact summary (total items & nesting depth).
/// Step 2: Type exact project name to verify intent.
/// Step 3: Check final acknowledgment and tap Delete Permanently.
Future<bool> showThreeStepDeleteProjectDialog(
  BuildContext context, {
  required ProjectSummary summary,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _ThreeStepDeleteDialog(summary: summary),
  );
  return result ?? false;
}

class _ThreeStepDeleteDialog extends StatefulWidget {
  const _ThreeStepDeleteDialog({required this.summary});

  final ProjectSummary summary;

  @override
  State<_ThreeStepDeleteDialog> createState() => _ThreeStepDeleteDialogState();
}

class _ThreeStepDeleteDialogState extends State<_ThreeStepDeleteDialog> {
  int _step = 1;
  final TextEditingController _nameController = TextEditingController();
  bool _understood = false;

  String get _projectName => widget.summary.project.name;

  bool get _nameMatches => _nameController.text.trim() == _projectName.trim();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.risi;
    final errorColor = theme.colorScheme.error;
    final progress = widget.summary.progress;

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: errorColor, size: 22),
              const SizedBox(width: 8),
              Text(
                'Delete Project',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: errorColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Step $_step of 3',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: errorColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(3, (index) {
              final active = index < _step;
              return Expanded(
                child: Container(
                  height: 3,
                  margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: active ? errorColor : palette.progressTrack,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
      content: switch (_step) {
        1 => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You are about to delete "$_projectName".',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.cellBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ImpactRow(
                    label: 'Nested items',
                    value: '${progress.descendantCount}',
                  ),
                  const SizedBox(height: 4),
                  _ImpactRow(
                    label: 'Deepest level',
                    value: '${progress.maxDepth}',
                  ),
                  const SizedBox(height: 4),
                  _ImpactRow(
                    label: 'Progress saved',
                    value: progress.total == 0
                        ? 'None yet'
                        : '${progress.completed} / ${progress.total} done',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'If you want a backup first, cancel and export JSON from the project menu.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.subtleText,
              ),
            ),
          ],
        ),
        2 => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type the exact project name to confirm:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            SelectableText(
              _projectName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Enter project name',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        _ => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Final confirmation',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: errorColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'All grids, titles, descriptions, and progress inside "$_projectName" will be erased permanently from this device.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _understood,
              onChanged: (value) =>
                  setState(() => _understood = value ?? false),
              title: const Text(
                'I understand this action cannot be undone.',
                style: TextStyle(fontSize: 13.5),
              ),
            ),
          ],
        ),
      },
      actions: [
        if (_step == 1)
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          )
        else
          TextButton(
            onPressed: () => setState(() => _step--),
            child: const Text('Back'),
          ),
        if (_step == 1)
          FilledButton.tonal(
            onPressed: () => setState(() => _step = 2),
            child: const Text('Continue'),
          )
        else if (_step == 2)
          FilledButton.tonal(
            onPressed: _nameMatches ? () => setState(() => _step = 3) : null,
            child: const Text('Next'),
          )
        else
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: errorColor,
              foregroundColor: Colors.white,
            ),
            onPressed: _understood
                ? () => Navigator.of(context).pop(true)
                : null,
            child: const Text('Delete Forever'),
          ),
      ],
    );
  }
}

class _ImpactRow extends StatelessWidget {
  const _ImpactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: palette.subtleText),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
