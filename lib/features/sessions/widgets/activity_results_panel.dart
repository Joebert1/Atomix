import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../models/session_content.dart';
import 'score_panel.dart';

/// Outcome of a finished activity, ready to hand to [ActivityResultsPanel].
class ActivityResult {
  final ScoreBreakdown score;
  final ScoreRules rules;

  /// Topic names the student should review, e.g. from missed questions.
  final List<String> reviewTopics;

  /// Question ids the student got wrong, for a Review Mistakes pass.
  final List<String> missedQuestionIds;

  final Duration elapsed;
  final String badgeId;

  const ActivityResult({
    required this.score,
    required this.rules,
    this.reviewTopics = const [],
    this.missedQuestionIds = const [],
    this.elapsed = Duration.zero,
    this.badgeId = '',
  });

  /// The source gives an explicit passing score for Session 9 (25/50) and
  /// Session 10 (50/100). In both cases the passing mark is the second-lowest
  /// band threshold, i.e. everything above "Practice Needed".
  ///
  /// Returns null when the activity defines no bands, because without a stated
  /// threshold the app must not claim the student passed.
  int? get passingScore {
    final thresholds = rules.bands.map((b) => b.minScore).toList()..sort();
    return thresholds.length >= 2 ? thresholds[1] : null;
  }

  bool get isPassing {
    final threshold = passingScore;
    return threshold != null && score.total >= threshold;
  }

  MasteryBand get band => rules.bandFor(score.total);

  double get fraction =>
      rules.maxScore == 0 ? 0 : (score.total / rules.maxScore).clamp(0.0, 1.0);
}

/// End-of-activity results screen.
///
/// Recreates the "Final Score" reference V-29 (PDF page 32): correct/incorrect/
/// time-spent stat chips, a trophy, "Your Score n / max", a mastery label, the
/// level reached, and a return button.
class ActivityResultsPanel extends StatelessWidget {
  final ActivityResult result;
  final String? encouragement;
  final VoidCallback? onRetry;
  final VoidCallback? onReviewMistakes;
  final VoidCallback? onReviewLesson;
  final VoidCallback? onFinish;
  final String retryLabel;
  final String finishLabel;

  const ActivityResultsPanel({
    super.key,
    required this.result,
    this.encouragement,
    this.onRetry,
    this.onReviewMistakes,
    this.onReviewLesson,
    this.onFinish,
    this.retryLabel = 'Play Again',
    this.finishLabel = 'Finish Session',
  });

  @override
  Widget build(BuildContext context) {
    final band = result.band;
    final passing = result.isPassing;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: (passing ? AppColors.success : AppColors.accentRed).withValues(
            alpha: 0.45,
          ),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Ribbon(text: 'Final Score'),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _ResultStat(
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success,
                  label: 'Correct',
                  value: '${result.score.correct}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ResultStat(
                  icon: Icons.cancel_rounded,
                  color: AppColors.accentRed,
                  label: 'Incorrect',
                  value: '${result.score.incorrect}',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ResultStat(
                  icon: Icons.schedule_rounded,
                  color: AppColors.primaryBlue,
                  label: 'Time Spent',
                  value: _formatDuration(result.elapsed),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _Trophy(
            score: '${result.score.total}',
            max: '${result.rules.maxScore}',
          ),
          const SizedBox(height: AppSpacing.md),
          MasteryBadge(band: band, isPassing: passing),
          const SizedBox(height: AppSpacing.sm),
          Text(
            encouragement ??
                (passing
                    ? 'Great job! Keep up the good work!'
                    : 'Keep practising — review the topics below and try '
                          'again.'),
            textAlign: TextAlign.center,
            style: AppTypography.bodySecondary,
          ),
          if (result.badgeId.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            BadgeRow(earnedIds: [result.badgeId], scrollable: false),
          ],
          if (result.reviewTopics.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _ReviewTopics(topics: result.reviewTopics),
          ],
          const SizedBox(height: AppSpacing.lg),
          _ResultActions(
            onRetry: onRetry,
            onReviewMistakes: onReviewMistakes,
            onReviewLesson: onReviewLesson,
            onFinish: onFinish,
            retryLabel: retryLabel,
            finishLabel: finishLabel,
          ),
        ],
      ),
    );
  }

  static String _formatDuration(Duration d) {
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _Ribbon extends StatelessWidget {
  final String text;
  const _Ribbon({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.accentYellow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _ResultStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(label, style: AppTypography.caption.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}

class _Trophy extends StatelessWidget {
  final String score;
  final String max;

  const _Trophy({required this.score, required this.max});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.accentYellow.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 56,
            color: AppColors.accentYellow,
          ),
          const SizedBox(height: 4),
          Text('Your Score', style: AppTypography.caption),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: double.tryParse(score) ?? 0,
                ),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                builder: (context, value, _) => Text(
                  value.round().toString(),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(' / $max', style: AppTypography.body),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewTopics extends StatelessWidget {
  final List<String> topics;
  const _ReviewTopics({required this.topics});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.accentYellow.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accentYellow.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.menu_book_rounded,
                size: 16,
                color: Color(0xFFB27600),
              ),
              const SizedBox(width: 6),
              Text('Topics to review', style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final topic in topics)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.accentYellow.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(topic, style: AppTypography.caption),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultActions extends StatelessWidget {
  final VoidCallback? onRetry;
  final VoidCallback? onReviewMistakes;
  final VoidCallback? onReviewLesson;
  final VoidCallback? onFinish;
  final String retryLabel;
  final String finishLabel;

  const _ResultActions({
    this.onRetry,
    this.onReviewMistakes,
    this.onReviewLesson,
    this.onFinish,
    this.retryLabel = 'Play Again',
    this.finishLabel = 'Finish Session',
  });

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[
      if (onReviewMistakes != null)
        ElevatedButton.icon(
          onPressed: onReviewMistakes,
          icon: const Icon(Icons.replay_rounded, size: 16),
          label: const Text('Review Mistakes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      if (onRetry != null)
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: Text(retryLabel),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.success,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      if (onReviewLesson != null)
        OutlinedButton.icon(
          onPressed: onReviewLesson,
          icon: const Icon(Icons.school_rounded, size: 16),
          label: const Text('Review Lesson'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      if (onFinish != null)
        ElevatedButton.icon(
          onPressed: onFinish,
          icon: const Icon(Icons.flag_rounded, size: 16),
          label: Text(finishLabel),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.darkBlue,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
    ];

    if (actions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          actions[i],
        ],
      ],
    );
  }
}
