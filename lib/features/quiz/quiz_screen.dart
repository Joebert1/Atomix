import 'package:flutter/material.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';
import '../../widgets/atomix_card.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/widgets/atomix_screen_header.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import '../sessions/utils/chemistry_text.dart';
import 'state/quiz_controller.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late QuizController _controller;

  @override
  void initState() {
    super.initState();
    _controller = QuizController();
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isCompleted) {
      return _buildResultScreen();
    }
    return _buildActiveOrReviewScreen();
  }

  Widget _buildResultScreen() {
    final score = _controller.score;
    final total = _controller.totalQuestions;
    final percentage = (score / total * 100).round();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppHeader(showBackButton: true),
      body: AtomixBackground(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AtomixScreenHeader(
                title: 'Quiz Completed!',
                subtitle: 'Great job!',
              ),
              const SizedBox(height: AppSpacing.xl),
              AtomixCard(
                child: Column(
                  children: [
                    Text(
                      '$score / $total',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              ElevatedButton(
                onPressed: _controller.beginReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.surfaceWhite,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Review Answers',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: _controller.resetQuiz,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryBlue,
                  side: const BorderSide(
                    color: AppColors.primaryBlue,
                    width: 2,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Retake Quiz',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveOrReviewScreen() {
    final q = _controller.currentQuestion;
    final isReviewing = _controller.isReviewing;
    final selectedAnswer = _controller.currentSelectedAnswer;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppHeader(showBackButton: true),
      body: AtomixBackground(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            kBottomNavigationBarHeight +
                64 +
                MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: kToolbarHeight + AppSpacing.md),

              // Top area
              if (!isReviewing)
                const AtomixScreenHeader(
                  title: 'Quiz',
                  subtitle: 'Test your knowledge!',
                ),
              if (!isReviewing) const SizedBox(height: AppSpacing.xl),

              // Progress card
              AtomixCard(
                color: AppColors.darkBlue,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Question ${_controller.currentIndex + 1}/${_controller.totalQuestions}',
                            style: const TextStyle(
                              color: AppColors.surfaceWhite,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isReviewing) ...[
                      const SizedBox(height: AppSpacing.md),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_controller.totalQuestions, (
                            index,
                          ) {
                            final isSelected =
                                index == _controller.currentIndex;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3.0,
                              ),
                              child: Semantics(
                                button: true,
                                selected: isSelected,
                                label: 'Question ${index + 1}',
                                child: Tooltip(
                                  message: 'Question ${index + 1}',
                                  child: InkWell(
                                    onTap: () {
                                      AudioController.instance.playSfx(SfxType.buttonTap);
                                      _controller.goToReviewQuestion(index);
                                    },
                                    borderRadius: BorderRadius.circular(20),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                      child: Center(
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.surfaceWhite
                                                : Colors.white24,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              color: isSelected
                                                  ? AppColors.darkBlue
                                                  : AppColors.surfaceWhite,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Question Card
              AtomixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amberSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accentYellow),
                      ),
                      child: Text(
                        q.category,
                        style: const TextStyle(
                          color: AppColors.amberDeep,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(prettyFormula(q.text), style: AppTypography.cardTitle),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Options
              ...List.generate(q.choices.length, (index) {
                final isSelected = selectedAnswer == index;
                bool isCorrectOption = false;
                bool showAsWrong = false;

                if (isReviewing) {
                  isCorrectOption = index == q.correctChoiceIndex;
                  showAsWrong = isSelected && !isCorrectOption;
                }

                Color? overrideColor;
                if (isReviewing) {
                  if (isCorrectOption) {
                    overrideColor = AppColors.successDark;
                  } else if (showAsWrong) {
                    overrideColor = AppColors.errorDark;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Semantics(
                    button: !isReviewing,
                    selected: isSelected,
                    label:
                        'Option ${String.fromCharCode(65 + index)}: ${prettyFormula(q.choices[index])}',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (!isReviewing) {
                            _controller.selectAnswer(index);
                          }
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          constraints: const BoxConstraints(minHeight: 52),
                          decoration: BoxDecoration(
                            color:
                                overrideColor?.withValues(alpha: 0.12) ??
                                (isSelected
                                    ? Color.alphaBlend(
                                        AppColors.primaryBlue.withValues(
                                          alpha: 0.12,
                                        ),
                                        Colors.white,
                                      )
                                    : AppColors.surfaceWhite),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  overrideColor ??
                                  (isSelected
                                      ? AppColors.darkBlue
                                      : AppColors.divider),
                              width: (isSelected || isCorrectOption) ? 2 : 1,
                            ),
                            boxShadow: isSelected && !isReviewing
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryBlue.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      overrideColor ??
                                      (isSelected
                                          ? AppColors.darkBlue
                                          : const Color(0xFFF0F7FF)),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        overrideColor ??
                                        (isSelected
                                            ? AppColors.darkBlue
                                            : AppColors.primaryBlue.withValues(
                                                alpha: 0.4,
                                              )),
                                    width: isSelected ? 2 : 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  String.fromCharCode(65 + index),
                                  style: TextStyle(
                                    color: (isSelected || overrideColor != null)
                                        ? AppColors.surfaceWhite
                                        : AppColors.darkBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  prettyFormula(q.choices[index]),
                                  style: AppTypography.cardTitle.copyWith(
                                    color:
                                        overrideColor ??
                                        (isSelected
                                            ? AppColors.darkBlue
                                            : AppColors.textPrimary),
                                    fontSize: 15.5,
                                  ),
                                ),
                              ),
                              if (isReviewing && isCorrectOption)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.successDark,
                                  size: 24,
                                ),
                              if (isReviewing && showAsWrong)
                                const Icon(
                                  Icons.cancel_rounded,
                                  color: AppColors.errorDark,
                                  size: 24,
                                ),
                              if (!isReviewing)
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: isSelected
                                      ? AppColors.darkBlue
                                      : AppColors.divider,
                                  size: 22,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),

              if (isReviewing)
                AtomixCard(
                  color: AppColors.surfaceWhite,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Explanation',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: AppColors.darkBlue,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        prettyFormula(q.explanation),
                        style: AppTypography.body.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 14.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: AppSpacing.xl),

              // Submit Button with distinct enabled / unselected visual states
              if (!isReviewing)
                Builder(
                  builder: (context) {
                    final hasSelection =
                        _controller.currentSelectedAnswer != null;
                    return ElevatedButton(
                      onPressed: () {
                        final success = _controller.submitAnswer();
                        if (!success &&
                            _controller.currentSelectedAnswer == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please select an answer to continue.',
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasSelection
                            ? AppColors.primaryBlue
                            : AppColors.surfaceWhite.withValues(alpha: 0.7),
                        foregroundColor: hasSelection
                            ? AppColors.surfaceWhite
                            : AppColors.textSecondary,
                        elevation: hasSelection ? 3 : 0,
                        side: BorderSide(
                          color: hasSelection
                              ? AppColors.darkBlue
                              : AppColors.divider,
                          width: 1.2,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _controller.currentIndex ==
                                _controller.totalQuestions - 1
                            ? 'Finish Quiz'
                            : 'Next Question',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: hasSelection
                              ? AppColors.surfaceWhite
                              : AppColors.textSecondary,
                        ),
                      ),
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
}
