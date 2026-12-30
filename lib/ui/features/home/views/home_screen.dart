import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../domain/models/chart_template.dart';
import '../../../../domain/models/mandala_project.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/delete_project_dialog.dart';
import '../../../core/widgets/progress_pill.dart';
import '../../chart/view_models/chart_view_model.dart';
import '../../chart/views/chart_grid_screen.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../../settings/views/settings_screen.dart';
import '../view_models/home_view_model.dart';
import '../../../../data/repositories/mandala_repository.dart';
import '../../../../data/services/export_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.repository,
    required this.exportService,
    required this.settingsViewModel,
  });

  final HomeViewModel viewModel;
  final MandalaRepository repository;
  final ExportService exportService;
  final SettingsViewModel settingsViewModel;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadProjects();
  }

  Future<void> _openProject(MandalaProject project) async {
    final chartVm = ChartViewModel(
      repository: widget.repository,
      projectId: project.id,
    );
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ChartGridScreen(
          viewModel: chartVm,
          exportService: widget.exportService,
        ),
      ),
    );
    if (mounted) {
      await widget.viewModel.loadProjects();
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(viewModel: widget.settingsViewModel),
      ),
    );
    if (mounted) {
      await widget.viewModel.loadProjects();
    }
  }

  Future<void> _showCreateProjectSheet() async {
    final result = await showModalBottomSheet<({String name, String templateId})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CreateProjectSheet(
        templates: widget.viewModel.templates,
      ),
    );
    if (result == null || !mounted) return;

    final created = await widget.viewModel.createProject(
      name: result.name,
      templateId: result.templateId,
    );
    if (mounted) {
      await _openProject(created);
    }
  }

  Future<void> _renameProject(ProjectSummary summary) async {
    final controller = TextEditingController(text: summary.project.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Project'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Project name'),
          onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName == null || newName.isEmpty || newName == summary.project.name) {
      return;
    }
    await widget.viewModel.renameProject(summary.project.id, newName);
  }

  Future<void> _confirmAndDeleteProject(ProjectSummary summary) async {
    final confirmed = await showThreeStepDeleteProjectDialog(
      context,
      summary: summary,
    );
    if (!confirmed || !mounted) return;

    await widget.viewModel.deleteProject(summary.project.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${summary.project.name}".')),
      );
    }
  }

  Future<void> _exportProjectJson(ProjectSummary summary) async {
    try {
      await widget.viewModel.exportProjectBackup(summary);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  String _formatUpdated(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Updated just now';
    if (diff.inMinutes < 60) return 'Updated ${diff.inMinutes}m ago';
    if (diff.inHours < 24 && now.day == time.day) {
      return 'Updated today';
    }
    if (diff.inDays == 1) return 'Updated yesterday';
    if (diff.inDays < 7) return 'Updated ${diff.inDays}d ago';
    return 'Updated ${DateFormat('MMM d, y').format(time)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.risi;

    return Scaffold(
      appBar: AppBar(
        title: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text('RISI CHART'),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: _openSettings,
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            if (widget.viewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (widget.viewModel.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.viewModel.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonal(
                        onPressed: widget.viewModel.loadProjects,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final projects = widget.viewModel.projects;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  children: [
                    Expanded(
                      child: projects.isEmpty
                          ? _EmptyHomeState(onCreate: _showCreateProjectSheet)
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                              itemCount: projects.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final summary = projects[index];
                                return _ProjectCard(
                                  summary: summary,
                                  updatedText: _formatUpdated(
                                    summary.project.updatedAt,
                                  ),
                                  onTap: () => _openProject(summary.project),
                                  onRename: () => _renameProject(summary),
                                  onDuplicate: () => widget.viewModel
                                      .duplicateProject(summary.project.id),
                                  onExport: () => _exportProjectJson(summary),
                                  onDelete: () =>
                                      _confirmAndDeleteProject(summary),
                                );
                              },
                            ),
                    ),
                    // Clean, compact bottom button to create a new project.
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                      decoration: BoxDecoration(
                        color: palette.canvas,
                        border: Border(top: BorderSide(color: palette.divider)),
                      ),
                      child: Center(
                        child: FilledButton.icon(
                          onPressed: _showCreateProjectSheet,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text(
                            'New Project',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EmptyHomeState extends StatelessWidget {
  const _EmptyHomeState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: palette.cellSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.cellBorder),
              ),
              padding: const EdgeInsets.all(14),
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(9, (index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: index == 4
                          ? palette.centerSurface
                          : palette.cellEmptyBorder.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'A calm space for big goals',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create a project to start with one clean 3×3 grid. Tap any goal to go deeper whenever you need.',
              style: TextStyle(
                fontSize: 13.5,
                color: palette.subtleText,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: const Text('Start from blank or template'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.summary,
    required this.updatedText,
    required this.onTap,
    required this.onRename,
    required this.onDuplicate,
    required this.onExport,
    required this.onDelete,
  });

  final ProjectSummary summary;
  final String updatedText;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDuplicate;
  final VoidCallback onExport;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.risi;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      summary.project.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: palette.subtleText,
                    ),
                    onSelected: (value) {
                      switch (value) {
                        case 'rename':
                          onRename();
                        case 'duplicate':
                          onDuplicate();
                        case 'export':
                          onExport();
                        case 'delete':
                          onDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'rename',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined, size: 20),
                          title: Text('Rename'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'duplicate',
                        child: ListTile(
                          leading: Icon(Icons.copy_outlined, size: 20),
                          title: Text('Duplicate'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'export',
                        child: ListTile(
                          leading: Icon(Icons.file_upload_outlined, size: 20),
                          title: Text('Export JSON'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: theme.colorScheme.error,
                          ),
                          title: Text(
                            'Delete',
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ProgressBarWithLabel(progress: summary.progress),
              ),
              const SizedBox(height: 8),
              Text(
                updatedText,
                style: TextStyle(fontSize: 11.5, color: palette.subtleText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateProjectSheet extends StatefulWidget {
  const _CreateProjectSheet({required this.templates});

  final List<ChartTemplate> templates;

  @override
  State<_CreateProjectSheet> createState() => _CreateProjectSheetState();
}

class _CreateProjectSheetState extends State<_CreateProjectSheet> {
  final TextEditingController _nameController = TextEditingController();
  late String _selectedTemplateId;

  @override
  void initState() {
    super.initState();
    _selectedTemplateId = widget.templates.first.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _selectTemplate(ChartTemplate template) {
    setState(() {
      _selectedTemplateId = template.id;
      if (_nameController.text.trim().isEmpty &&
          template.defaultGoalTitle.isNotEmpty) {
        _nameController.text = template.defaultGoalTitle;
        _nameController.selection = TextSelection.fromPosition(
          TextPosition(offset: _nameController.text.length),
        );
      }
    });
  }

  void _create() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop((name: name, templateId: _selectedTemplateId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.risi;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canCreate = _nameController.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New Mandala Project',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Main Goal / Project Name',
                hintText: 'e.g. Launch my app, Health 2027...',
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _create(),
            ),
            const SizedBox(height: 16),
            Text(
              'Choose a template',
              style: theme.textTheme.labelLarge?.copyWith(
                color: palette.subtleText,
              ),
            ),
            const SizedBox(height: 8),
            ...widget.templates.map((template) {
              final selected = template.id == _selectedTemplateId;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _selectTemplate(template),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selected
                          ? theme.colorScheme.primary.withValues(alpha: 0.08)
                          : palette.canvas,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? theme.colorScheme.primary
                            : palette.cellBorder,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          template.isBlank
                              ? Icons.grid_view_rounded
                              : Icons.auto_awesome_outlined,
                          size: 20,
                          color: selected
                              ? theme.colorScheme.primary
                              : palette.subtleText,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                template.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                template.subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: palette.subtleText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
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
                    onPressed: canCreate ? _create : null,
                    child: const Text('Create'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
