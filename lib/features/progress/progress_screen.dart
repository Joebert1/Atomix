import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';
import '../../widgets/atomix_card.dart';
import '../../widgets/atomix_mascot.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import 'state/progress_controller.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _controller = ProgressController.instance;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onProgressChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onProgressChanged);
    super.dispose();
  }

  void _onProgressChanged() {
    setState(() {});
  }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Progress?'),
          content: const Text(
            'Are you sure you want to completely erase all your stars, points, and completed activities? This cannot be undone.',
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text(
                'Reset',
                style: TextStyle(color: AppColors.accentRed),
              ),
              onPressed: () {
                _controller.resetProgress();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _controller.progress;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppHeader(title: 'Progress', showBackButton: true),
      body: AtomixBackground(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            kToolbarHeight + AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Your Learning Journey',
                            style: TextStyle(
                              color: AppColors.textNavy,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          Text(
                            'Track your offline progress',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const AtomixMascot(height: 60),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Overview Cards
              Row(
                children: [
                  Expanded(
                    child: AtomixCard(
                      color: AppColors.primaryBlue,
                      child: Column(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.accentYellow,
                            size: 32,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${progress.totalStars}',
                            style: const TextStyle(
                              color: AppColors.surfaceWhite,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Stars',
                            style: TextStyle(
                              color: AppColors.surfaceWhite,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AtomixCard(
                      color: AppColors.darkBlue,
                      child: Column(
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            color: AppColors.accentYellow,
                            size: 32,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${progress.totalPoints}',
                            style: const TextStyle(
                              color: AppColors.surfaceWhite,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Points',
                            style: TextStyle(
                              color: AppColors.surfaceWhite,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AtomixCard(
                      color: AppColors.success,
                      child: Column(
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: AppColors.surfaceWhite,
                            size: 32,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${progress.overallMastery}%',
                            style: const TextStyle(
                              color: AppColors.surfaceWhite,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Mastery',
                            style: TextStyle(
                              color: AppColors.surfaceWhite,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Detailed Progress List
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 6,
                  ),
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
                  child: const Text(
                    'Activity Details',
                    style: TextStyle(
                      color: AppColors.darkBlue,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              AtomixCard(
                child: Column(
                  children: [
                    _buildDetailRow(
                      Icons.menu_book_rounded,
                      'Lessons Completed',
                      '${progress.completedLessonIds.length}',
                      AppColors.primaryBlue,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.edit_note_rounded,
                      'Practice Questions',
                      '${progress.practiceQuestionsCompleted}',
                      AppColors.secondaryBlue,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.quiz_rounded,
                      'Quiz Best Score',
                      '${progress.quizBestScore}%',
                      AppColors.success,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.quiz_rounded,
                      'Quiz Attempts',
                      '${progress.quizAttempts}',
                      AppColors.textSecondary,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.scale_rounded,
                      'Balance Challenges',
                      '${progress.balanceGameChallengesCompleted}',
                      AppColors.accentYellow,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.extension_rounded,
                      'Mini-Games Completed',
                      '${progress.miniGamesCompleted}',
                      AppColors.accentYellow,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // Reset Button
              OutlinedButton.icon(
                onPressed: () => _showResetConfirmation(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: AppColors.surfaceWhite.withValues(
                    alpha: 0.96,
                  ),
                  foregroundColor: AppColors.errorDark,
                  side: const BorderSide(color: AppColors.errorDark, width: 1.5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.08),
                ),
                icon: const Icon(
                  Icons.delete_forever_rounded,
                  color: AppColors.errorDark,
                ),
                label: const Text(
                  'Reset Progress',
                  style: TextStyle(
                    color: AppColors.errorDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(title, style: AppTypography.body)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}
