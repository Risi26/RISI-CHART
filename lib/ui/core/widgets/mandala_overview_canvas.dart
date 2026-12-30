import 'package:flutter/material.dart';

import '../../../../domain/models/mandala_node.dart';
import '../theme/app_theme.dart';

/// Classic 9x9 Mandala wallpaper export card (center 3x3 + 8 expanded outer
/// 3x3 blocks) captured off-screen at high resolution.
class MandalaOverviewCanvas extends StatelessWidget {
  const MandalaOverviewCanvas({
    super.key,
    required this.projectName,
    required this.rootNode,
    required this.slotsLookup,
    required this.breadcrumbLabels,
    required this.progress,
  });

  final String projectName;
  final MandalaNode rootNode;
  final List<MandalaNode?> Function(String parentId) slotsLookup;
  final List<String> breadcrumbLabels;
  final NodeProgress progress;

  static const List<int> _gridSlotOrder = [0, 1, 2, 3, -1, 4, 5, 6, 7];

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final topSlots = slotsLookup(rootNode.id);

    return Container(
      width: 720,
      padding: const EdgeInsets.all(28),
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
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.8,
                  color: palette.subtleText,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '•  CLASSIC 9×9 OVERVIEW',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: palette.subtleText.withValues(alpha: 0.75),
                ),
              ),
              const Spacer(),
              if (progress.total > 0)
                Text(
                  '${progress.completed}/${progress.total}  (${progress.percent}%)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: palette.doneAccent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            projectName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: onSurface,
              letterSpacing: -0.3,
            ),
          ),
          if (breadcrumbLabels.length > 1) ...[
            const SizedBox(height: 3),
            Text(
              breadcrumbLabels.join('  ›  '),
              style: TextStyle(fontSize: 11.5, color: palette.subtleText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 20),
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
              itemBuilder: (context, blockIndex) {
                final outerSlot = _gridSlotOrder[blockIndex];
                if (outerSlot == -1) {
                  // Central 3x3 block: Main goal + 8 surrounding pillars
                  return _MiniBlock3x3(
                    centerTitle: rootNode.title,
                    slots: topSlots,
                    isMainCenterBlock: true,
                  );
                }
                final pillar = topSlots[outerSlot];
                return _MiniBlock3x3(
                  centerTitle: pillar?.title ?? '',
                  slots: pillar == null
                      ? List<MandalaNode?>.filled(8, null)
                      : slotsLookup(pillar.id),
                  isMainCenterBlock: false,
                  isPillarDone: pillar?.isDone ?? false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBlock3x3 extends StatelessWidget {
  const _MiniBlock3x3({
    required this.centerTitle,
    required this.slots,
    required this.isMainCenterBlock,
    this.isPillarDone = false,
  });

  final String centerTitle;
  final List<MandalaNode?> slots;
  final bool isMainCenterBlock;
  final bool isPillarDone;

  static const List<int> _gridSlotOrder = [0, 1, 2, 3, -1, 4, 5, 6, 7];

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isMainCenterBlock
            ? palette.centerSurface.withValues(alpha: 0.12)
            : palette.divider.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isMainCenterBlock
              ? palette.centerBorder.withValues(alpha: 0.45)
              : palette.cellBorder,
          width: isMainCenterBlock ? 1.2 : 0.8,
        ),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2.5,
          mainAxisSpacing: 2.5,
        ),
        itemCount: 9,
        itemBuilder: (context, idx) {
          final slot = _gridSlotOrder[idx];
          if (slot == -1) {
            final bg = isMainCenterBlock
                ? palette.centerSurface
                : centerTitle.isEmpty
                ? palette.cellEmptySurface
                : isPillarDone
                ? palette.doneTint
                : palette.centerSurface.withValues(alpha: 0.16);
            final fg = isMainCenterBlock
                ? palette.centerForeground
                : onSurface;

            return Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isMainCenterBlock
                      ? palette.centerBorder
                      : centerTitle.isEmpty
                      ? palette.cellEmptyBorder
                      : palette.centerBorder.withValues(alpha: 0.35),
                  width: 0.7,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                centerTitle,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isMainCenterBlock ? 8.2 : 7.8,
                  fontWeight: FontWeight.w700,
                  color: fg,
                  height: 1.15,
                ),
              ),
            );
          }

          final node = slots[slot];
          if (node == null) {
            return Container(
              decoration: BoxDecoration(
                color: palette.cellEmptySurface.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }

          return Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: node.isDone ? palette.doneTint : palette.cellSurface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: node.isDone
                    ? palette.doneAccent.withValues(alpha: 0.45)
                    : palette.cellBorder,
                width: 0.6,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              node.title,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isMainCenterBlock ? 7.2 : 6.7,
                fontWeight: isMainCenterBlock
                    ? FontWeight.w600
                    : FontWeight.w500,
                color: onSurface,
                height: 1.12,
                decoration: node.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
          );
        },
      ),
    );
  }
}
