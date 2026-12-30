import 'package:flutter/material.dart';

import '../../../../domain/models/mandala_node.dart';
import '../theme/app_theme.dart';

/// Minimalist thin linear progress bar with compact label.
class ProgressBarWithLabel extends StatelessWidget {
  const ProgressBarWithLabel({
    super.key,
    required this.progress,
    this.showPercent = true,
  });

  final NodeProgress progress;
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final palette = context.risi;
    final hasItems = progress.total > 0;
    final label = !hasItems
        ? 'No items yet'
        : showPercent
        ? '${progress.completed}/${progress.total}  •  ${progress.percent}%'
        : '${progress.completed}/${progress.total}';

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: hasItems ? progress.ratio : 0,
              minHeight: 5,
              backgroundColor: palette.progressTrack,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress.isComplete
                    ? palette.doneAccent
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: progress.isComplete
                ? palette.doneAccent
                : palette.subtleText,
          ),
        ),
      ],
    );
  }
}
