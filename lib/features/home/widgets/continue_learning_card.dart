import 'package:flutter/material.dart';
import '../../../widgets/atomix_card.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../sessions/models/tpi_session.dart';

class ContinueLearningCard extends StatelessWidget {
  final VoidCallback onTap;
  final int completedLessonsCount;

  /// The session the student should resume, or null when all ten are done.
  final TpiSession? nextSession;

  const ContinueLearningCard({
    super.key,
    required this.onTap,
    required this.completedLessonsCount,
    this.nextSession,
  });

  @override
  Widget build(BuildContext context) {
    final nextLessonNumber = completedLessonsCount + 1;
    final isAllCompleted = completedLessonsCount >= 10;

    final category = nextLessonNumber <= 3
        ? 'BASICS'
        : nextLessonNumber <= 7
        ? 'INTERMEDIATE'
        : 'ADVANCED';

    // Titles come from the real session catalog, never a hardcoded string.
    final title = isAllCompleted
        ? 'All Lessons Completed!'
        : (nextSession?.title ?? 'Start Session $nextLessonNumber');
    final subtitle = isAllCompleted
        ? 'Review or practice.'
        : (nextSession?.subtitle ?? 'Ten sessions from formulas to mastery');
    final progressValue = isAllCompleted ? 1.0 : (completedLessonsCount / 10.0);

    return AtomixCard(
      onTap: onTap,
      borderColor: AppColors.primaryBlue.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.school_rounded,
                color: AppColors.darkBlue,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'CONTINUE LEARNING',
                style: TextStyle(
                  color: AppColors.darkBlue,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isAllCompleted
                      ? const Color(0xFF1B5E20)
                      : AppColors.darkBlue,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (isAllCompleted
                                  ? const Color(0xFF1B5E20)
                                  : AppColors.darkBlue)
                              .withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: isAllCompleted
                    ? const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.white,
                        size: 34,
                      )
                    : Text(
                        '$nextLessonNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F1FA),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFB0D2F0)),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          color: Color(0xFF003E7E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: AppTypography.cardTitle.copyWith(
                        color: const Color(0xFF002040),
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        color: const Color(0xFF2C4A6F),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.darkBlue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.surfaceWhite,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progressValue),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: val,
                  backgroundColor: AppColors.divider,
                  color: AppColors.primaryBlue,
                  minHeight: 8,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
