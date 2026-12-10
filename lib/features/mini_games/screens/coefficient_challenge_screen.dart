import 'package:flutter/material.dart';
import '../../../widgets/app_header.dart';
import '../../../widgets/atomix_background.dart';
import '../../../widgets/atomix_card.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_colors.dart';
import '../../practice/widgets/coefficient_control.dart';
import '../state/coefficient_challenge_controller.dart';

class CoefficientChallengeScreen extends StatefulWidget {
  const CoefficientChallengeScreen({super.key});

  @override
  State<CoefficientChallengeScreen> createState() =>
      _CoefficientChallengeScreenState();
}

class _CoefficientChallengeScreenState
    extends State<CoefficientChallengeScreen> {
  late CoefficientChallengeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CoefficientChallengeController();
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
    final eq = _controller.currentEquation;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: const AppHeader(
        title: 'Coefficient Challenge',
        showBackButton: true,
      ),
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
                        'Challenge ${_controller.currentIndex + 1}/${_controller.totalChallenges}',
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
              const SizedBox(height: AppSpacing.xl),

              // Reactants
              AtomixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Reactants', style: AppTypography.caption),
                    const SizedBox(height: AppSpacing.md),
                    ...List.generate(eq.reactants.length, (index) {
                      final r = eq.reactants[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AtomixCoefficientControl(
                          value: r.coefficient,
                          formula: r.formula.toString(),
                          onIncrement: () =>
                              _controller.updateReactantCoefficient(
                                index,
                                r.coefficient + 1,
                              ),
                          onDecrement: () =>
                              _controller.updateReactantCoefficient(
                                index,
                                r.coefficient - 1,
                              ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              const Center(
                child: Icon(
                  Icons.arrow_downward_rounded,
                  size: 32,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Products
              AtomixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Products', style: AppTypography.caption),
                    const SizedBox(height: AppSpacing.md),
                    ...List.generate(eq.products.length, (index) {
                      final p = eq.products[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AtomixCoefficientControl(
                          value: p.coefficient,
                          formula: p.formula.toString(),
                          onIncrement: () =>
                              _controller.updateProductCoefficient(
                                index,
                                p.coefficient + 1,
                              ),
                          onDecrement: () =>
                              _controller.updateProductCoefficient(
                                index,
                                p.coefficient - 1,
                              ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Feedback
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
                              ? AppColors.successDark
                              : AppColors.errorDark,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _controller.feedbackMessage,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xl),

              // Actions
              if (!_controller.isCorrect)
                ElevatedButton(
                  onPressed: _controller.submitAnswer,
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

              if (_controller.isCorrect && !_controller.isCompleted)
                ElevatedButton(
                  onPressed: _controller.nextChallenge,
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
                    'Next Challenge',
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
