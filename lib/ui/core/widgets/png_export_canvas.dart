import 'package:flutter/material.dart';

import '../../../../domain/models/mandala_node.dart';
import '../theme/app_theme.dart';

/// Clean, high-contrast 3x3 export card captured to PNG bytes.
class PngExportCanvas extends StatelessWidget {
  const PngExportCanvas({
    super.key,
    required this.projectName,
    required this.centerNode,
    required this.surroundingSlots,
    required this.breadcrumbLabels,
    required this.progress,
  });

  final String projectName;
  final MandalaNode centerNode;
  final List<MandalaNode?> surroundingSlots;
  final List<String> breadcrumbLabels;
  final NodeProgress progress;

  // Grid ordering maps 9 positions to surrounding slotIndex (0..7) or -1 (center).
  static const List<int> _gridSlotOrder = [0, 1, 2, 3, -1, 4, 5, 6, 7];

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      width: 420,
      padding: const EdgeInsets.all(24),
      color: palette.canvas,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'RISI CHART',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  color: palette.subtleText,
                ),
              ),
              const Spacer(),
              if (progress.total > 0)
                Text(
                  '${progress.completed}/${progress.total} (${progress.percent}%)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: palette.doneAccent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            projectName,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: onSurface,
              letterSpacing: -0.3,
            ),
          ),
          if (breadcrumbLabels.length > 1) ...[
            const SizedBox(height: 4),
            Text(
              breadcrumbLabels.join('  ›  '),
              style: TextStyle(fontSize: 11, color: palette.subtleText),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 18),
          AspectRatio(
            aspectRatio: 1,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final slot = _gridSlotOrder[index];
                if (slot == -1) {
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: palette.centerSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.centerBorder),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      centerNode.title,
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.centerForeground,
                        height: 1.25,
                      ),
                    ),
                  );
                }

                final node = surroundingSlots[slot];
                if (node == null) {
                  return Container(
                    decoration: BoxDecoration(
                      color: palette.cellEmptySurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.cellEmptyBorder),
                    ),
                  );
                }

                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: node.isDone ? palette.doneTint : palette.cellSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: node.isDone
                          ? palette.doneAccent.withValues(alpha: 0.45)
                          : palette.cellBorder,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    node.title,
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: onSurface,
                      height: 1.25,
                      decoration: node.isDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
