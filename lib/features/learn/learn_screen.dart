import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/widgets/atomix_screen_header.dart';
import '../../features/progress/state/progress_controller.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';
import '../../widgets/atomix_card.dart';
import '../sessions/data/session_catalog.dart';
import '../sessions/models/tpi_session.dart';
import '../sessions/screens/session_screen.dart';
import '../sessions/state/session_controller.dart';
import 'widgets/lesson_card.dart';

/// Lists the ten Technological/Pedagogical Innovation sessions and opens the
/// real lesson screen for whichever one is tapped.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  void _openSession(BuildContext context, TpiSession session) {
    Navigator.of(context).push(SessionScreen.route(session));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppHeader(showBackButton: true),
      body: AtomixBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: kToolbarHeight + AppSpacing.md),

              const AtomixScreenHeader(
                title: 'Discussion',
                subtitle: 'Ten sessions from formulas to mastery',
              ),
              const SizedBox(height: AppSpacing.xl),

              ListenableBuilder(
                listenable: ProgressController.instance,
                builder: (context, _) {
                  final progress = ProgressController.instance.progress;
                  final completedIds = progress.completedLessonIds;
                  final done = SessionProgressView.completedCount(completedIds);
                  final current = SessionProgressView.currentSessionFrom(
                    progress.currentLessonId,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProgressSummaryCard(
                        completedCount: done,
                        total: SessionCatalog.sessionCount,
                        resumeTitle: current?.title,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      for (var i = 0; i < SessionCatalog.sessionCount; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.md),
                        _buildLesson(
                          context,
                          SessionCatalog.sessionAt(i + 1),
                          completedIds,
                        ),
                      ],
                    ],
                  );
                },
              ),

              const SizedBox(
                height: kBottomNavigationBarHeight + AppSpacing.xl,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLesson(
    BuildContext context,
    TpiSession session,
    List<String> completedLessonIds,
  ) {
    final isCompleted = SessionProgressView.isCompleted(
      completedLessonIds,
      session,
    );
    return AtomixLessonCard(
      number: session.number,
      title: session.title,
      subtitle: session.subtitle,
      isCompleted: isCompleted,
      onTap: () => _openSession(context, session),
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  final int completedCount;
  final int total;
  final String? resumeTitle;

  const _ProgressSummaryCard({
    required this.completedCount,
    required this.total,
    this.resumeTitle,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : completedCount / total;

    return AtomixCard(
      color: AppColors.darkBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: const BoxDecoration(
                  color: Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$completedCount of $total sessions complete',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      resumeTitle == null
                          ? 'LEARN \u2022 EXPLORE \u2022 SIMULATE \u2022 PLAY'
                          : 'Continue: $resumeTitle',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
