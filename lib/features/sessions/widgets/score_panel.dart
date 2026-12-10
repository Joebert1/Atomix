import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../models/session_content.dart';

/// The result of scoring an activity, expressed the way the source's score
/// panel does (V-08, PDF page 18 and V-30, PDF page 30):
/// correct/incorrect tallies, a bonus, and a running total.
class ScoreBreakdown {
  final int correct;
  final int incorrect;
  final int bonus;
  final int pointsPerCorrect;
  final int penaltyPerIncorrect;

  const ScoreBreakdown({
    this.correct = 0,
    this.incorrect = 0,
    this.bonus = 0,
    this.pointsPerCorrect = 10,
    this.penaltyPerIncorrect = 0,
  });

  int get total =>
      correct * pointsPerCorrect + bonus - incorrect * penaltyPerIncorrect;

  ScoreBreakdown copyWith({int? correct, int? incorrect, int? bonus}) =>
      ScoreBreakdown(
        correct: correct ?? this.correct,
        incorrect: incorrect ?? this.incorrect,
        bonus: bonus ?? this.bonus,
        pointsPerCorrect: pointsPerCorrect,
        penaltyPerIncorrect: penaltyPerIncorrect,
      );
}

/// Live score readout.
///
/// Recreates the "Your Score" card of V-08 (trophy, points, correct answers at
/// "+10 each", incorrect answers at "0 each", bonus points, total bar) and the
/// "Score System" panel of V-30.
class ScorePanel extends StatelessWidget {
  final ScoreBreakdown score;
  final String title;
  final bool dense;

  const ScorePanel({
    super.key,
    required this.score,
    this.title = 'Your Score',
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accentYellow.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                color: AppColors.accentYellow,
                size: 22,
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: AppTypography.cardTitle)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Text(
                  '${score.total}',
                  key: ValueKey(score.total),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text('points', style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _ScoreRow(
            icon: Icons.check_circle_rounded,
            iconColor: AppColors.success,
            label: 'Correct Answers',
            value: '${score.correct}',
            note: '+${score.pointsPerCorrect} each',
          ),
          _ScoreRow(
            icon: Icons.cancel_rounded,
            iconColor: AppColors.accentRed,
            label: 'Incorrect Answers',
            value: '${score.incorrect}',
            note: score.penaltyPerIncorrect == 0
                ? '0 each'
                : '-${score.penaltyPerIncorrect} each',
          ),
          _ScoreRow(
            icon: Icons.star_rounded,
            iconColor: AppColors.accentYellow,
            label: 'Bonus Points',
            value: '${score.bonus}',
            note: 'activity complete',
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 6),
                Text('Total Score', style: AppTypography.caption),
                const Spacer(),
                Text(
                  '${score.total}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String note;

  const _ScoreRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption),
                Text(note, style: AppTypography.caption.copyWith(fontSize: 10)),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact score strip for the top of a card (V-29 stat chips).
class ScoreChipRow extends StatelessWidget {
  final ScoreBreakdown score;

  const ScoreChipRow({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatChip(
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
            label: 'Correct',
            value: '${score.correct}',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatChip(
            icon: Icons.cancel_rounded,
            color: AppColors.accentRed,
            label: 'Incorrect',
            value: '${score.incorrect}',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatChip(
            icon: Icons.star_rounded,
            color: AppColors.accentYellow,
            label: 'Points',
            value: '${score.total}',
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  Color get _textColor {
    if (color == AppColors.accentYellow) return const Color(0xFFC48800);
    if (color == AppColors.success) return AppColors.successDark;
    if (color == AppColors.accentRed) return AppColors.errorDark;
    return color;
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _textColor;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: activeColor),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: activeColor,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Achievement badge definitions used across sessions.
///
/// The catalogue mirrors the badge sheet in the source (V-28, PDF page 31) and
/// the four badges shown on the master reference (V-04 panel 8, PDF page 15).
enum BadgeTier { gold, silver, bronze, locked }

class BadgeDefinition {
  final String id;
  final String label;
  final IconData icon;
  final BadgeTier tier;

  const BadgeDefinition({
    required this.id,
    required this.label,
    required this.icon,
    this.tier = BadgeTier.bronze,
  });
}

/// The badge catalogue, keyed for lookup by id.
class BadgeCatalog {
  const BadgeCatalog._();

  static const List<BadgeDefinition> all = [
    BadgeDefinition(
      id: 'lesson_completed',
      label: 'Lesson Completed',
      icon: Icons.star_rounded,
      tier: BadgeTier.gold,
    ),
    BadgeDefinition(
      id: 'quiz_master',
      label: 'Quiz Master',
      icon: Icons.psychology_alt_rounded,
      tier: BadgeTier.silver,
    ),
    BadgeDefinition(
      id: 'equation_balancer',
      label: 'Equation Balancer',
      icon: Icons.science_rounded,
      tier: BadgeTier.bronze,
    ),
    BadgeDefinition(
      id: 'top_learner',
      label: 'Top Learner',
      icon: Icons.emoji_events_rounded,
      tier: BadgeTier.gold,
    ),
    BadgeDefinition(
      id: 'high_achiever',
      label: 'High Achiever',
      icon: Icons.workspace_premium_rounded,
      tier: BadgeTier.gold,
    ),
    BadgeDefinition(
      id: 'quick_learner',
      label: 'Quick Learner',
      icon: Icons.lightbulb_rounded,
      tier: BadgeTier.bronze,
    ),
    BadgeDefinition(
      id: 'knowledge_seeker',
      label: 'Knowledge Seeker',
      icon: Icons.menu_book_rounded,
      tier: BadgeTier.silver,
    ),
    BadgeDefinition(
      id: 'perfect_score',
      label: 'Perfect Score',
      icon: Icons.gps_fixed_rounded,
      tier: BadgeTier.gold,
    ),
    BadgeDefinition(
      id: 'problem_solver',
      label: 'Problem Solver',
      icon: Icons.psychology_rounded,
      tier: BadgeTier.silver,
    ),
    BadgeDefinition(
      id: 'critical_thinker',
      label: 'Critical Thinker',
      icon: Icons.science_rounded,
      tier: BadgeTier.silver,
    ),
    BadgeDefinition(
      id: 'task_completed',
      label: 'Task Completed',
      icon: Icons.verified_rounded,
      tier: BadgeTier.bronze,
    ),
    BadgeDefinition(
      id: 'first_try',
      label: 'First Try',
      icon: Icons.star_rounded,
      tier: BadgeTier.gold,
    ),
    BadgeDefinition(
      id: 'level_up',
      label: 'Level Up',
      icon: Icons.flag_rounded,
      tier: BadgeTier.bronze,
    ),
    BadgeDefinition(
      id: 'consistent',
      label: 'Consistent',
      icon: Icons.event_available_rounded,
      tier: BadgeTier.bronze,
    ),
    BadgeDefinition(
      id: 'you_did_it',
      label: 'You Did It!',
      icon: Icons.celebration_rounded,
      tier: BadgeTier.bronze,
    ),
  ];

  static BadgeDefinition? byId(String id) {
    for (final badge in all) {
      if (badge.id == id) return badge;
    }
    return null;
  }

  static Color colorForTier(BadgeTier tier) => switch (tier) {
    BadgeTier.gold => const Color(0xFFD4A017),
    BadgeTier.silver => const Color(0xFF8E9AAF),
    BadgeTier.bronze => const Color(0xFFB27600),
    BadgeTier.locked => AppColors.disabled,
  };
}

/// A single circular achievement badge.
class AchievementBadge extends StatelessWidget {
  final BadgeDefinition badge;
  final bool earned;
  final double size;

  const AchievementBadge({
    super.key,
    required this.badge,
    this.earned = true,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final tier = earned ? badge.tier : BadgeTier.locked;
    final color = BadgeCatalog.colorForTier(tier);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.4),
              colors: earned
                  ? [
                      Color.lerp(color, Colors.white, 0.5)!,
                      color,
                      Color.lerp(color, Colors.black, 0.25)!,
                    ]
                  : [AppColors.divider, AppColors.divider, AppColors.divider],
              stops: const [0.0, 0.6, 1.0],
            ),
            boxShadow: earned
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Icon(badge.icon, size: size * 0.5, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(
          earned ? badge.label : 'Locked',
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption.copyWith(
            fontSize: 10,
            color: earned ? AppColors.textSecondary : AppColors.disabled,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Horizontal row / grid of earned badges.
class BadgeRow extends StatelessWidget {
  final List<String> earnedIds;
  final bool scrollable;

  const BadgeRow({super.key, required this.earnedIds, this.scrollable = true});

  @override
  Widget build(BuildContext context) {
    final badges = earnedIds
        .map(BadgeCatalog.byId)
        .whereType<BadgeDefinition>()
        .toList();

    if (badges.isEmpty) {
      return Text('No badges earned yet.', style: AppTypography.caption);
    }

    return scrollable
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < badges.length; i++) ...[
                  AchievementBadge(badge: badges[i], size: 58),
                  if (i != badges.length - 1)
                    const SizedBox(width: AppSpacing.md),
                ],
              ],
            ),
          )
        : Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            alignment: WrapAlignment.center,
            children: [
              for (final badge in badges) AchievementBadge(badge: badge),
            ],
          );
  }
}

/// Shows the mastery band a score earns (Session 9 / Session 10).
class MasteryBadge extends StatelessWidget {
  final MasteryBand band;
  final bool isPassing;

  const MasteryBadge({super.key, required this.band, required this.isPassing});

  @override
  Widget build(BuildContext context) {
    final borderColor = isPassing ? AppColors.success : AppColors.accentRed;
    final textColor = isPassing
        ? AppColors.successDark
        : AppColors.errorDark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.5),
          width: 1.5,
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPassing ? Icons.emoji_events_rounded : Icons.refresh_rounded,
            color: textColor,
            size: 18,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              band.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w800, color: textColor),
            ),
          ),
          if (band.badge.isNotEmpty) ...[
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '\u2022 ${band.badge}',
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
