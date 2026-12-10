import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/fade_in_slide.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../widgets/atomix_background.dart';
import '../../app/routes.dart';
import 'widgets/module_card.dart';
import 'widgets/progress_summary.dart';
import 'widgets/continue_learning_card.dart';
import 'widgets/home_hero.dart';
import '../progress/state/progress_controller.dart';
import '../sessions/screens/session_screen.dart';
import '../sessions/state/session_controller.dart';
import '../../core/audio/audio_controller.dart';
import '../../widgets/audio_settings_dialog.dart';

class HomeScreen extends StatelessWidget {
  final Function(int)? onNavigate;

  const HomeScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AtomixBackground(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              0, // Top/side padding is handled by HomeHero and Grid
              AppSpacing.sm,
              0,
              AppSpacing.xxl * 3, // Increased bottom padding to fix nav overlap
            ),
            child: ResponsiveLayout(
              mobile: _buildContent(context, isTablet: false),
              tablet: _buildContent(context, isTablet: true),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, {required bool isTablet}) {
    final int crossAxisCount = isTablet ? 3 : 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Audio Controls
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Align(
            alignment: Alignment.centerRight,
            child: ListenableBuilder(
              listenable: AudioController.instance,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        AudioController.instance.musicOn
                            ? Icons.music_note_rounded
                            : Icons.music_off_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        AudioController.instance.toggleMusic();
                        AudioController.instance.playSfx(SfxType.buttonTap);
                      },
                      tooltip: 'Toggle Music',
                    ),
                    IconButton(
                      icon: Icon(
                        AudioController.instance.soundOn
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        AudioController.instance.toggleSound();
                        AudioController.instance.playSfx(SfxType.buttonTap);
                      },
                      tooltip: 'Toggle Sound Effects',
                    ),
                    IconButton(
                      icon: const Icon(Icons.tune_rounded, color: Colors.white),
                      onPressed: () {
                        AudioController.instance.playSfx(SfxType.buttonTap);
                        showAudioSettingsDialog(context);
                      },
                      tooltip: 'Audio Settings',
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        // Welcome / Mascot section (New Hero)
        const FadeInSlide(
          delay: Duration(milliseconds: 100),
          child: HomeHero(),
        ),

        const SizedBox(height: AppSpacing.md),

        // Continue Learning (Elevated to top priority under Hero)
        FadeInSlide(
          delay: const Duration(milliseconds: 150),
          child: ListenableBuilder(
            listenable: ProgressController.instance,
            builder: (context, child) {
              final progress = ProgressController.instance.progress;
              // Prefer the saved position; otherwise offer the first session
              // the student has not finished yet.
              final resume =
                  SessionProgressView.currentSessionFrom(
                    progress.currentLessonId,
                  ) ??
                  SessionProgressView.nextIncomplete(
                    progress.completedLessonIds,
                  );
              final completedCount = SessionProgressView.completedCount(
                progress.completedLessonIds,
              );

              return ContinueLearningCard(
                completedLessonsCount: completedCount,
                nextSession: resume,
                onTap: () {
                  if (resume != null) {
                    // Open the saved session directly; SessionController
                    // restores the saved activity index.
                    Navigator.of(context).push(SessionScreen.route(resume));
                    return;
                  }
                  if (onNavigate != null) {
                    onNavigate!(1);
                  } else {
                    Navigator.pushNamed(context, AppRoutes.learn);
                  }
                },
              );
            },
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Stars / Points / Mastery area
        FadeInSlide(
          delay: const Duration(milliseconds: 200),
          child: ListenableBuilder(
            listenable: ProgressController.instance,
            builder: (context, child) {
              final progress = ProgressController.instance.progress;
              return AtomixProgressSummary(
                mastery: progress.overallMastery,
                points: progress.totalPoints,
                stars: progress.totalStars,
                onTap: () => Navigator.pushNamed(context, AppRoutes.progress),
              );
            },
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Section Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Align(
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
                'Explore Modules',
                style: TextStyle(
                  color: AppColors.darkBlue,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Modules Grid
        FadeInSlide(
          delay: const Duration(milliseconds: 250),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                // Sized from the label budget instead of an aspect ratio, so
                // titles such as "Periodic Table" are never truncated.
                mainAxisExtent: AtomixModuleCard.tileExtent(context),
              ),
              children: [
                AtomixModuleCard(
                  title: 'Learn',
                  subtitle: '10 short sessions',
                  icon: Icons.menu_book_rounded,
                  iconColor: AppColors.primaryBlue,
                  onTap: () {
                    if (onNavigate != null) {
                      onNavigate!(1);
                    } else {
                      Navigator.pushNamed(context, AppRoutes.learn);
                    }
                  },
                ),
                AtomixModuleCard(
                  title: 'Practice',
                  subtitle: '10 problems',
                  icon: Icons.edit_note_rounded,
                  iconColor: Colors.teal,
                  onTap: () {
                    if (onNavigate != null) {
                      onNavigate!(2);
                    } else {
                      Navigator.pushNamed(context, AppRoutes.practice);
                    }
                  },
                ),
                AtomixModuleCard(
                  title: 'Balance Game',
                  subtitle: '40 challenges',
                  icon: Icons.balance_rounded,
                  iconColor: Colors.purple,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.balanceGame),
                ),
                AtomixModuleCard(
                  title: 'Mini Games',
                  subtitle: '5 offline games',
                  icon: Icons.extension_rounded,
                  iconColor: Colors.pinkAccent,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.miniGames),
                ),
                AtomixModuleCard(
                  title: 'Quiz',
                  subtitle: 'Test yourself',
                  icon: Icons.quiz_rounded,
                  iconColor: AppColors.accentYellow,
                  onTap: () {
                    if (onNavigate != null) {
                      onNavigate!(3);
                    } else {
                      Navigator.pushNamed(context, AppRoutes.quiz);
                    }
                  },
                ),
                AtomixModuleCard(
                  title: 'Periodic Table',
                  subtitle: '118 elements',
                  icon: Icons.grid_view_rounded,
                  iconColor: AppColors.success,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.periodicTable),
                ),
                AtomixModuleCard(
                  title: 'AI Helper',
                  subtitle: 'Offline answers',
                  icon: Icons.smart_toy_rounded,
                  iconColor: AppColors.darkBlue,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.helper),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
