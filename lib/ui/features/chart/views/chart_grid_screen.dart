import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../data/services/export_service.dart';
import '../../../../domain/models/mandala_node.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cell_editor_sheet.dart';
import '../../../core/widgets/description_sheet.dart';
import '../../../core/widgets/mandala_overview_canvas.dart';
import '../../../core/widgets/png_export_canvas.dart';
import '../../../core/widgets/progress_pill.dart';
import '../view_models/chart_view_model.dart';
import 'search_nodes_sheet.dart';

class ChartGridScreen extends StatefulWidget {
  const ChartGridScreen({
    super.key,
    required this.viewModel,
    required this.exportService,
  });

  final ChartViewModel viewModel;
  final ExportService exportService;

  @override
  State<ChartGridScreen> createState() => _ChartGridScreenState();
}

class _ChartGridScreenState extends State<ChartGridScreen> {
  // Maps visual 3x3 index (0..8) to surrounding slotIndex (0..7) or -1 (center).
  static const List<int> _gridSlotOrder = [0, 1, 2, 3, -1, 4, 5, 6, 7];

  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  Future<void> _handleBackPressed() async {
    if (widget.viewModel.canNavigateUp) {
      widget.viewModel.navigateUp();
      return;
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _addSlotNode(int slotIndex) async {
    final result = await showCellEditorSheet(
      context,
      heading: 'Add Item',
      saveLabel: 'Add',
    );
    if (result == null) return;
    await widget.viewModel.createSlotNode(
      slotIndex: slotIndex,
      title: result.title,
      description: result.description,
    );
  }

  Future<void> _editNode(MandalaNode node, {bool focusDescription = false}) async {
    final result = await showCellEditorSheet(
      context,
      heading: node.isRoot ? 'Edit Main Goal' : 'Edit Item',
      initialTitle: node.title,
      initialDescription: node.description,
      saveLabel: 'Save',
      focusDescription: focusDescription,
    );
    if (result == null) return;
    await widget.viewModel.updateNodeDetails(
      node: node,
      title: result.title,
      description: result.description,
    );
  }

  Future<void> _openDescription(MandalaNode node) async {
    final updatedDescription = await showDescriptionSheet(context, node: node);
    if (updatedDescription == null) return;
    await widget.viewModel.updateNodeDetails(
      node: node,
      description: updatedDescription,
    );
  }

  Future<void> _confirmDeleteNode(MandalaNode node) async {
    final progress = widget.viewModel.progressFor(node.id);
    final hasNested = progress.descendantCount > 0;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear this cell?'),
        content: Text(
          hasNested
              ? '"${node.title}" has ${progress.descendantCount} nested item(s) inside it. Clearing this cell will permanently remove all of them.'
              : 'Remove "${node.title}" from this grid?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(hasNested ? 'Clear All' : 'Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.viewModel.deleteNode(node);
    }
  }

  Future<void> _showNodeOptionsSheet(MandalaNode node) async {
    final progress = widget.viewModel.progressFor(node.id);
    final errorColor = Theme.of(context).colorScheme.error;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                node.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Divider(height: 1),
            if (!node.isRoot)
              ListTile(
                leading: const Icon(Icons.open_in_new_rounded),
                title: const Text('Open 3×3 Grid'),
                subtitle: Text(
                  progress.hasChildren
                      ? '${progress.directChildCount} sub-items inside'
                      : 'Break this goal down further',
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  widget.viewModel.openNode(node.id);
                },
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit Title'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _editNode(node);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notes_rounded),
              title: const Text('Description / Notes'),
              subtitle: node.hasDescription
                  ? Text(
                      node.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : const Text('Add details hidden from the grid'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openDescription(node);
              },
            ),
            if (!node.isRoot && !progress.hasChildren)
              ListTile(
                leading: Icon(
                  node.isDone
                      ? Icons.radio_button_unchecked_rounded
                      : Icons.check_circle_outline_rounded,
                ),
                title: Text(node.isDone ? 'Mark as Not Done' : 'Mark as Done'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  widget.viewModel.toggleDone(node);
                },
              ),
            if (!node.isRoot)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: errorColor),
                title: Text(
                  'Clear Cell',
                  style: TextStyle(color: errorColor),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _confirmDeleteNode(node);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _openSearch() async {
    final target = await showSearchNodesSheet(
      context,
      viewModel: widget.viewModel,
    );
    if (target == null || !mounted) return;
    widget.viewModel.openNode(target.id);
  }

  Future<void> _showExportOptionsSheet() async {
    final center = widget.viewModel.currentNode;
    if (center == null || _isExporting) return;

    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                'Export Image (PNG)',
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.grid_view_rounded),
              title: const Text('Current 3×3 Grid'),
              subtitle: Text('Focused card for "${center.title}"'),
              onTap: () => Navigator.of(sheetContext).pop('3x3'),
            ),
            ListTile(
              leading: const Icon(Icons.grid_on_rounded),
              title: const Text('Classic 9×9 Overview'),
              subtitle: const Text(
                'Full 2-level Mandala wallpaper centered here',
              ),
              onTap: () => Navigator.of(sheetContext).pop('9x9'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    await _exportPng(overview9x9: choice == '9x9');
  }

  /// Captures either the current 3x3 card or classic 9x9 overview off-screen
  /// at high resolution and opens the native share sheet.
  Future<void> _exportPng({required bool overview9x9}) async {
    final center = widget.viewModel.currentNode;
    final project = widget.viewModel.project;
    if (center == null || project == null || _isExporting) return;

    setState(() => _isExporting = true);
    final boundaryKey = GlobalKey();
    final overlay = Overlay.of(context);
    final breadcrumbs = widget.viewModel.breadcrumbPath
        .map((n) => n.title)
        .toList();
    late final OverlayEntry entry;

    final exportWidget = overview9x9
        ? MandalaOverviewCanvas(
            projectName: project.name,
            rootNode: center,
            slotsLookup: widget.viewModel.slotsFor,
            breadcrumbLabels: breadcrumbs,
            progress: widget.viewModel.currentProgress,
          )
        : PngExportCanvas(
            projectName: project.name,
            centerNode: center,
            surroundingSlots: widget.viewModel.surroundingSlots,
            breadcrumbLabels: breadcrumbs,
            progress: widget.viewModel.currentProgress,
          );

    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -2000,
        top: 0,
        child: Material(
          color: Colors.transparent,
          child: RepaintBoundary(
            key: boundaryKey,
            child: exportWidget,
          ),
        ),
      ),
    );

    try {
      overlay.insert(entry);
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 60));

      final boundary =
          boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Unable to prepare image canvas.');
      }

      final image = await boundary.toImage(
        pixelRatio: overview9x9 ? 2.5 : 3.0,
      );
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) {
        throw StateError('Unable to encode PNG.');
      }

      final suffix = overview9x9 ? '9x9_overview' : center.title;
      await widget.exportService.sharePng(
        bytes: byteData.buffer.asUint8List(),
        fileName: '${project.name}_$suffix',
        subject: '${project.name} - $suffix',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export PNG: $e')),
        );
      }
    } finally {
      entry.remove();
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final center = widget.viewModel.currentNode;
        final project = widget.viewModel.project;
        final canGoUp = widget.viewModel.canNavigateUp;

        return PopScope(
          canPop: !canGoUp,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && canGoUp) {
              widget.viewModel.navigateUp();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: canGoUp ? 'Up one level' : 'Back to projects',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _handleBackPressed,
              ),
              title: Text(
                project?.name ?? 'RISI CHART',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                IconButton(
                  tooltip: 'Search project',
                  onPressed: _openSearch,
                  icon: const Icon(Icons.search_rounded),
                ),
                if (center != null)
                  IconButton(
                    tooltip: 'Description & Notes',
                    onPressed: () => _openDescription(center),
                    icon: Icon(
                      center.hasDescription
                          ? Icons.sticky_note_2_rounded
                          : Icons.notes_rounded,
                    ),
                  ),
                IconButton(
                  tooltip: 'Export PNG',
                  onPressed: _isExporting ? null : _showExportOptionsSheet,
                  icon: _isExporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.image_outlined),
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: SafeArea(
              child: widget.viewModel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : center == null
                  ? const Center(child: Text('Project not found.'))
                  : _buildGridContent(context, center),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridContent(BuildContext context, MandalaNode center) {
    final palette = context.risi;
    final path = widget.viewModel.breadcrumbPath;
    final slots = widget.viewModel.surroundingSlots;
    final currentProgress = widget.viewModel.currentProgress;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Breadcrumb bar ("Where am I")
            _BreadcrumbBar(
              path: path,
              onSelectNode: (nodeId) => widget.viewModel.openNode(nodeId),
            ),
            // Current level progress tracker
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
              child: ProgressBarWithLabel(progress: currentProgress),
            ),
            // Spacious single 3x3 grid
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: GridView.builder(
                        key: ValueKey<String>(center.id),
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                        itemCount: 9,
                        itemBuilder: (context, gridIndex) {
                          final slotIndex = _gridSlotOrder[gridIndex];
                          if (slotIndex == -1) {
                            return _CenterGoalCell(
                              node: center,
                              onTap: () => _showNodeOptionsSheet(center),
                              onOpenDescription: () => _openDescription(center),
                            );
                          }
                          final childNode = slots[slotIndex];
                          return _DraggableSlotCell(
                            slotIndex: slotIndex,
                            node: childNode,
                            progress: childNode == null
                                ? null
                                : widget.viewModel.progressFor(childNode.id),
                            onTapEmpty: () => _addSlotNode(slotIndex),
                            onTapFilled: (node) =>
                                widget.viewModel.openNode(node.id),
                            onToggleDone: (node) =>
                                widget.viewModel.toggleDone(node),
                            onOpenOptions: (node) =>
                                _showNodeOptionsSheet(node),
                            onOpenDescription: (node) => _openDescription(node),
                            onDropSwap: (fromSlot) =>
                                widget.viewModel.swapSlots(fromSlot, slotIndex),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Subtle one-line interaction hint
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                'Tap a cell to go deeper  •  Hold & drag to reorder',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: palette.subtleText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreadcrumbBar extends StatelessWidget {
  const _BreadcrumbBar({
    required this.path,
    required this.onSelectNode,
  });

  final List<MandalaNode> path;
  final ValueChanged<String> onSelectNode;

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: path.length,
        separatorBuilder: (_, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: palette.subtleText,
          ),
        ),
        itemBuilder: (context, index) {
          final node = path[index];
          final isCurrent = index == path.length - 1;
          return Center(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: isCurrent ? null : () => onSelectNode(node.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  node.title,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                    color: isCurrent ? primary : palette.subtleText,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CenterGoalCell extends StatelessWidget {
  const _CenterGoalCell({
    required this.node,
    required this.onTap,
    required this.onOpenDescription,
  });

  final MandalaNode node;
  final VoidCallback onTap;
  final VoidCallback onOpenDescription;

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;

    return Material(
      color: palette.centerSurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.centerBorder, width: 1.4),
          ),
          child: Stack(
            children: [
              // Clean center title only
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 16,
                  ),
                  child: Text(
                    node.title,
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: palette.centerForeground,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
              // Subtle description option button inside the center cell
              Positioned(
                right: 2,
                bottom: 2,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onOpenDescription,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      node.hasDescription
                          ? Icons.sticky_note_2_rounded
                          : Icons.notes_rounded,
                      size: 14,
                      color: palette.centerForeground.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DraggableSlotCell extends StatelessWidget {
  const _DraggableSlotCell({
    required this.slotIndex,
    required this.node,
    required this.progress,
    required this.onTapEmpty,
    required this.onTapFilled,
    required this.onToggleDone,
    required this.onOpenOptions,
    required this.onOpenDescription,
    required this.onDropSwap,
  });

  final int slotIndex;
  final MandalaNode? node;
  final NodeProgress? progress;
  final VoidCallback onTapEmpty;
  final ValueChanged<MandalaNode> onTapFilled;
  final ValueChanged<MandalaNode> onToggleDone;
  final ValueChanged<MandalaNode> onOpenOptions;
  final ValueChanged<MandalaNode> onOpenDescription;
  final ValueChanged<int> onDropSwap;

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final current = node;

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != slotIndex,
      onAcceptWithDetails: (details) => onDropSwap(details.data),
      builder: (context, candidateData, _) {
        final isHovered = candidateData.isNotEmpty;

        if (current == null) {
          return Material(
            color: isHovered
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                : palette.cellEmptySurface,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onTapEmpty,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isHovered
                        ? Theme.of(context).colorScheme.primary
                        : palette.cellEmptyBorder,
                    width: isHovered ? 1.8 : 1,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.add_rounded,
                    size: 22,
                    color: palette.subtleText.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
          );
        }

        final cellCard = _FilledCellCard(
          node: current,
          progress: progress ?? NodeProgress.empty,
          isHovered: isHovered,
          onTap: () => onTapFilled(current),
          onToggleDone: () => onToggleDone(current),
          onOpenOptions: () => onOpenOptions(current),
          onOpenDescription: () => onOpenDescription(current),
        );

        return LongPressDraggable<int>(
          data: slotIndex,
          delay: const Duration(milliseconds: 280),
          feedback: SizedBox(
            width: 108,
            height: 108,
            child: Material(
              color: Colors.transparent,
              elevation: 8,
              borderRadius: BorderRadius.circular(18),
              child: Opacity(opacity: 0.92, child: cellCard),
            ),
          ),
          childWhenDragging: Container(
            decoration: BoxDecoration(
              color: palette.cellEmptySurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.cellEmptyBorder),
            ),
          ),
          child: cellCard,
        );
      },
    );
  }
}

class _FilledCellCard extends StatelessWidget {
  const _FilledCellCard({
    required this.node,
    required this.progress,
    required this.isHovered,
    required this.onTap,
    required this.onToggleDone,
    required this.onOpenOptions,
    required this.onOpenDescription,
  });

  final MandalaNode node;
  final NodeProgress progress;
  final bool isHovered;
  final VoidCallback onTap;
  final VoidCallback onToggleDone;
  final VoidCallback onOpenOptions;
  final VoidCallback onOpenDescription;

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final primary = Theme.of(context).colorScheme.primary;
    final hasChildren = progress.hasChildren;
    final isDoneState = hasChildren ? progress.isComplete : node.isDone;

    final bgColor = isDoneState ? palette.doneTint : palette.cellSurface;
    final borderColor = isHovered
        ? primary
        : isDoneState
        ? palette.doneAccent.withValues(alpha: 0.5)
        : palette.cellBorder;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: isHovered ? 1.8 : 1),
          ),
          child: Stack(
            children: [
              // Clean, uncluttered title-only body
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 20, 8, 20),
                  child: Text(
                    node.title,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      height: 1.25,
                      decoration: (!hasChildren && node.isDone)
                          ? TextDecoration.lineThrough
                          : null,
                      color: (!hasChildren && node.isDone)
                          ? palette.subtleText
                          : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              // Subtle top-right check circle (leaf toggle or complete indicator)
              Positioned(
                top: 2,
                right: 2,
                child: hasChildren
                    ? Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          '${progress.completed}/${progress.total}',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: progress.isComplete
                                ? palette.doneAccent
                                : palette.subtleText,
                          ),
                        ),
                      )
                    : InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: onToggleDone,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Icon(
                            node.isDone
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: node.isDone
                                ? palette.doneAccent
                                : palette.subtleText.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
              ),
              // Subtle note indicator if description exists (tappable)
              if (node.hasDescription)
                Positioned(
                  left: 2,
                  bottom: 2,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onOpenDescription,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.sticky_note_2_rounded,
                        size: 13,
                        color: primary.withValues(alpha: 0.72),
                      ),
                    ),
                  ),
                ),
              // Subtle options button for title edit / description / delete
              Positioned(
                right: 2,
                bottom: 2,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onOpenOptions,
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(
                      Icons.more_horiz_rounded,
                      size: 15,
                      color: palette.subtleText.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
