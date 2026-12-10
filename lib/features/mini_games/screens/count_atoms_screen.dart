import 'package:flutter/material.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/atomix_background.dart';
import '../../../widgets/atomix_card.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_colors.dart';
import '../../sessions/utils/chemistry_text.dart';
import '../state/count_atoms_controller.dart';

class CountAtomsScreen extends StatefulWidget {
  const CountAtomsScreen({super.key});

  @override
  State<CountAtomsScreen> createState() => _CountAtomsScreenState();
}

class _CountAtomsScreenState extends State<CountAtomsScreen> {
  late CountAtomsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CountAtomsController();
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
    final q = _controller.currentQuestion;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: const AppHeader(title: 'Count the Atoms', showBackButton: true),
      body: AtomixBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AtomixCard(
                color: AppColors.darkBlue,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Question ${_controller.currentIndex + 1}/${_controller.totalQuestions}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.surfaceWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Score: ${_controller.score}',
                      style: const TextStyle(
                        color: AppColors.surfaceWhite,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Formula Display
              AtomixCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        prettyFormula(q.substance.toString()),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.3),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'How many total ${q.targetElement} atoms?',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Options
              ...List.generate(q.choices.length, (index) {
                final isSelected = _controller.selectedChoiceIndex == index;
                bool isCorrectOption = false;
                bool showAsWrong = false;

                if (_controller.hasSubmitted) {
                  isCorrectOption = index == q.correctChoiceIndex;
                  showAsWrong = isSelected && !isCorrectOption;
                }

                Color? overrideColor;
                if (_controller.hasSubmitted) {
                  if (isCorrectOption) {
                    overrideColor = AppColors.success;
                  } else if (showAsWrong) {
                    overrideColor = AppColors.accentRed;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Semantics(
                    button: !_controller.hasSubmitted,
                    selected: isSelected,
                    label: 'Option ${String.fromCharCode(65 + index)}: ${q.choices[index]}',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (!_controller.hasSubmitted) {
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
                                overrideColor?.withValues(alpha: 0.1) ??
                                (isSelected
                                    ? AppColors.primaryBlue.withValues(alpha: 0.1)
                                    : AppColors.surfaceWhite),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  overrideColor ??
                                  (isSelected
                                      ? AppColors.primaryBlue
                                      : AppColors.divider),
                              width: (isSelected || isCorrectOption) ? 2 : 1,
                            ),
                            boxShadow: isSelected && !_controller.hasSubmitted
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryBlue.withValues(
                                        alpha: 0.2,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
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
                                          ? AppColors.primaryBlue
                                          : AppColors.surfaceWhite),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        overrideColor ??
                                        (isSelected
                                            ? AppColors.primaryBlue
                                            : AppColors.divider),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  String.fromCharCode(65 + index),
                                  style: TextStyle(
                                    color: (isSelected || overrideColor != null)
                                        ? AppColors.surfaceWhite
                                        : AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  q.choices[index].toString(),
                                  style: AppTypography.cardTitle.copyWith(
                                    color:
                                        overrideColor ??
                                        (isSelected
                                            ? AppColors.primaryBlue
                                            : AppColors.textPrimary),
                                  ),
                                ),
                              ),
                              if (_controller.hasSubmitted && isCorrectOption)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.success,
                                  size: 24,
                                ),
                              if (_controller.hasSubmitted && showAsWrong)
                                const Icon(
                                  Icons.cancel_rounded,
                                  color: AppColors.accentRed,
                                  size: 24,
                                ),
                              if (!_controller.hasSubmitted)
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: isSelected
                                      ? AppColors.primaryBlue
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

              if (_controller.hasSubmitted)
                AtomixCard(
                  color: AppColors.surfaceWhite,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _controller.isCorrect ? 'Correct!' : 'Incorrect',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _controller.isCorrect
                              ? AppColors.success
                              : AppColors.accentRed,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        q.explanation,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),

              if (!_controller.hasSubmitted)
                ElevatedButton(
                  onPressed: _controller.selectedChoiceIndex != null
                      ? _controller.submitAnswer
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.surfaceWhite,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Submit',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),

              if (_controller.hasSubmitted && !_controller.isCompleted)
                ElevatedButton(
                  onPressed: _controller.nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.surfaceWhite,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Next Question',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),

              if (_controller.isCompleted)
                OutlinedButton(
                  onPressed: _controller.resetGame,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: const BorderSide(
                      color: AppColors.primaryBlue,
                      width: 2,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Play Again',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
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
