import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../widgets/activity_results_panel.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/score_panel.dart';
import '../../widgets/state_views.dart';

/// Shows the interactive body of an activity until it has been recorded, then
/// swaps in the completion view.
///
/// Every renderer routes through this so that "finish" means the same thing
/// everywhere and progress is recorded through exactly one path.
class ActivityGate extends StatelessWidget {
  final SessionController controller;
  final Widget active;
  final Widget Function(ActivityResult result) completed;

  /// The activity's real scoring rules. Supplying these keeps the reported
  /// maximum score and mastery band truthful instead of being derived from the
  /// student's own score.
  final ScoreRules? rules;

  /// Overrides the breakdown derived from the recorded score.
  ///
  /// Almost every activity scores `correct x pointsPerItem`, which
  /// [_resultFor] can reverse exactly. The timed match board does not: it adds
  /// a speed bonus on top of the per-pair points, so that view supplies its own
  /// truthful breakdown rather than having the bonus silently dropped.
  final ScoreBreakdown? breakdown;

  const ActivityGate({
    super.key,
    required this.controller,
    required this.active,
    required this.completed,
    this.rules,
    this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    final key = controller.activityKey;
    if (!controller.isActivityComplete(key)) return active;
    return completed(_resultFor());
  }

  /// The source requires the results screen to show "correct and incorrect
  /// answers" (PDF page 46, Session 8; PDF page 54, Session 9), so the counts
  /// are recovered from the score the renderer actually recorded rather than
  /// invented. Every activity in the curriculum records
  /// `correct x pointsPerItem`, so the correct tally is exact, and the item
  /// count is recoverable from the documented
  /// `maxScore = items x pointsPerItem` relation.
  ActivityResult _resultFor() {
    final score = controller.scoreFor(controller.activityKey);
    final effective =
        rules ?? const ScoreRules(pointsPerItem: 10, maxScore: 10);

    final override = breakdown;
    if (override != null) {
      return ActivityResult(score: override, rules: effective);
    }

    final perItem = effective.pointsPerItem <= 0 ? 1 : effective.pointsPerItem;
    final correct = (score ~/ perItem).clamp(0, effective.itemCount);
    // Any remainder is reported as a bonus so the displayed total always
    // equals the score the activity actually recorded.
    return ActivityResult(
      score: ScoreBreakdown(
        correct: correct,
        incorrect: (effective.itemCount - correct).clamp(
          0,
          effective.itemCount,
        ),
        pointsPerCorrect: perItem,
        bonus: score - correct * perItem,
      ),
      rules: effective,
    );
  }
}

/// Wraps a read-only LEARN activity (lesson prose, tap-to-reveal cards, guided
/// walk-through) so the student can confirm they have read it.
///
/// The source does not score these steps — [SessionController.markActivityComplete]
/// records them with no points of their own — so no score rules are attached.
class LearnActivityGate extends StatelessWidget {
  final SessionController controller;
  final Widget content;
  final String title;
  final String message;

  /// Replaces the default confirmation button when the activity has its own
  /// natural finishing action.
  final Widget? footer;

  const LearnActivityGate({
    super.key,
    required this.controller,
    required this.content,
    this.title = 'Lesson read',
    this.message = 'You have completed this learning step.',
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return ActivityGate(
      controller: controller,
      active: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          content,
          const SizedBox(height: AppSpacing.md),
          footer ??
              PillButtonRow(
                actions: [
                  PillAction(
                    label: 'Mark as read',
                    icon: Icons.check_rounded,
                    color: AppColors.success,
                    onPressed: controller.markActivityComplete,
                  ),
                ],
              ),
        ],
      ),
      completed: (result) => ActivityCompleteView(
        title: title,
        message: message,
        result: result,
        onRetry: controller.clearCurrentActivity,
        onNext: controller.isLastActivity ? null : controller.next,
        nextLabel: 'Continue to Explore',
      ),
    );
  }
}

/// Convenience: the standard "you finished this step" view.
///
/// The recorded [ActivityResult] is the only truthful description of what the
/// student achieved. The counters inside an activity widget are widget state:
/// leaving the activity and coming back disposes that State and rebuilds it from
/// zero, so a message that interpolates them would report "0 of 5" for a run the
/// student actually finished. [messageFor] therefore receives the recorded
/// result rather than reading local counters.
class ActivityCompleteView extends StatelessWidget {
  final String title;
  final String message;

  /// Builds the confirmation text from the recorded result.
  final String Function(ActivityResult result)? messageFor;

  final String? nextHint;
  final VoidCallback? onRetry;
  final VoidCallback? onNext;
  final String? nextLabel;
  final String? badgeId;
  final ActivityResult? result;

  const ActivityCompleteView({
    super.key,
    required this.title,
    required this.message,
    this.messageFor,
    this.nextHint,
    this.onRetry,
    this.onNext,
    this.nextLabel,
    this.badgeId,
    this.result,
  });

  @override
  Widget build(BuildContext context) {
    final recorded = result;
    final text = (messageFor != null && recorded != null)
        ? messageFor!(recorded)
        : message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScoreChipRow(score: recorded?.score ?? const ScoreBreakdown()),
        const SizedBox(height: 16),
        SuccessView(
          title: title,
          message: text,
          actionLabel: onNext != null
              ? (nextLabel ?? 'Next Activity')
              : (onRetry == null ? null : 'Try again'),
          onAction: onNext ?? onRetry,
        ),
        if (onNext != null && onRetry != null) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Try again'),
            ),
          ),
        ],
        if (nextHint != null) ...[
          const SizedBox(height: 12),
          Text(
            nextHint!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF546E7A),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        if (badgeId != null) ...[
          const SizedBox(height: 16),
          BadgeRow(earnedIds: [badgeId!], scrollable: false),
        ],
      ],
    );
  }
}
