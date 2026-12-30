import 'package:flutter/material.dart';

import '../../../../domain/models/mandala_node.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/chart_view_model.dart';

/// Modal sheet to search across all nested titles and hidden descriptions in a
/// project, displaying each hit's full breadcrumb path for one-tap jumping.
Future<MandalaNode?> showSearchNodesSheet(
  BuildContext context, {
  required ChartViewModel viewModel,
}) {
  return showModalBottomSheet<MandalaNode>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _SearchNodesSheet(viewModel: viewModel),
  );
}

class _SearchNodesSheet extends StatefulWidget {
  const _SearchNodesSheet({required this.viewModel});

  final ChartViewModel viewModel;

  @override
  State<_SearchNodesSheet> createState() => _SearchNodesSheetState();
}

class _SearchNodesSheetState extends State<_SearchNodesSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.risi;
    final query = _controller.text;
    final results = widget.viewModel.search(query);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search goals, sub-goals, or notes...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _controller.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 19),
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (query.trim().isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
                child: Text(
                  'Search across every nested level in "${widget.viewModel.project?.name ?? 'this project'}", including hidden descriptions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: palette.subtleText),
                ),
              )
            else if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                child: Text(
                  'No matches for "${query.trim()}".',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, color: palette.subtleText),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                  itemCount: results.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: palette.divider),
                  itemBuilder: (context, index) {
                    final hit = results[index];
                    final node = hit.node;
                    final breadcrumb = hit.path
                        .take(hit.path.length - 1)
                        .map((n) => n.title)
                        .join(' › ');
                    final progress = widget.viewModel.progressFor(node.id);
                    final isDone = progress.hasChildren
                        ? progress.isComplete
                        : node.isDone;

                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : progress.hasChildren
                            ? Icons.grid_view_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: isDone
                            ? palette.doneAccent
                            : palette.subtleText,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              node.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (hit.matchedInDescription)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'note',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (breadcrumb.isNotEmpty)
                            Text(
                              breadcrumb,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: palette.subtleText,
                              ),
                            ),
                          if (hit.matchedInDescription &&
                              node.hasDescription) ...[
                            const SizedBox(height: 2),
                            Text(
                              node.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                color: palette.subtleText,
                              ),
                            ),
                          ],
                        ],
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: palette.subtleText,
                      ),
                      onTap: () => Navigator.of(context).pop(node),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
