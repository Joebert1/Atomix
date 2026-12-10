import 'package:flutter/material.dart';

import '../../../core/audio/audio_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../models/tpi_session.dart';
import 'activity_timer.dart';

/// Horizontal step rail showing LEARN / EXPLORE / SIMULATE / PLAY and which
/// step the student is on (visual reference V-13 "Your Progress" and the
/// "Progress Indicator" panel on PDF page 15).
class SessionProgressRail extends StatelessWidget {
  final TpiSession session;
  final int currentIndex;
  final Set<String> completedKeys;
  final ValueChanged<int>? onStepTapped;

  const SessionProgressRail({
    super.key,
    required this.session,
    required this.currentIndex,
    required this.completedKeys,
    this.onStepTapped,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 340;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.35),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Step ${currentIndex + 1} of ${session.activities.length}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '${completedKeys.length}/${session.activities.length} complete',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TimeBar(
              fraction: session.activities.isEmpty
                  ? 0
                  : completedKeys.length / session.activities.length,
            ),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  for (var i = 0; i < session.activities.length; i++) ...[
                    _RailNode(
                      label: session.activities[i].kind.label,
                      index: i + 1,
                      isCurrent: i == currentIndex,
                      isComplete: completedKeys.contains(
                        SessionRailKeys.keyFor(i),
                      ),
                      onTap: onStepTapped != null
                          ? () => onStepTapped!(i)
                          : null,
                    ),
                    if (i != session.activities.length - 1)
                      Container(
                        width: 6,
                        height: 2.5,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: i < currentIndex
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            if (isNarrow) const SizedBox(height: AppSpacing.sm),
          ],
        );
      },
    );
  }
}

class SessionRailKeys {
  const SessionRailKeys._();

  static String keyFor(int index) => 'activity_$index';
}

class _RailNode extends StatelessWidget {
  final String label;
  final int index;
  final bool isCurrent;
  final bool isComplete;
  final VoidCallback? onTap;

  const _RailNode({
    required this.label,
    required this.index,
    required this.isCurrent,
    required this.isComplete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;
    final Color borderColor;

    if (isComplete) {
      background = AppColors.successDark;
      foreground = Colors.white;
      borderColor = AppColors.productBorder;
    } else if (isCurrent) {
      background = AppColors.headerNavy;
      foreground = Colors.white;
      borderColor = AppColors.secondaryBlue;
    } else {
      background = AppColors.surfaceWhite;
      foreground = AppColors.darkBlue;
      borderColor = AppColors.reactantBorder;
    }

    final semanticStatus = isComplete
        ? 'Completed'
        : (isCurrent ? 'Current activity' : 'Incomplete');

    return Semantics(
      button: onTap != null,
      selected: isCurrent,
      label: 'Step $index: $label, $semanticStatus',
      child: Tooltip(
        message: 'Step $index: $label ($semanticStatus)',
        child: InkWell(
          onTap: onTap != null
              ? () {
                  AudioController.instance.playSfx(SfxType.navigation);
                  onTap!();
                }
              : null,
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: borderColor, width: isCurrent ? 2.0 : 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isCurrent ? 0.22 : 0.08),
                      blurRadius: isCurrent ? 6 : 3,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isComplete)
                      Icon(Icons.check_circle_rounded, size: 14, color: foreground)
                    else
                      Text(
                        '$index',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: foreground,
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w800,
                        letterSpacing: 0.5,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
