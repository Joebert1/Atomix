import 'package:flutter/material.dart';
import '../../core/audio/audio_controller.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';
import '../../widgets/atomix_card.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import '../practice/widgets/coefficient_control.dart';
import 'state/balance_game_controller.dart';
import 'models/balance_game_challenge.dart';
import '../../chemistry/validation/validator.dart';
import '../../widgets/balance_scale.dart';

class BalanceGameScreen extends StatefulWidget {
  const BalanceGameScreen({super.key});

  @override
  State<BalanceGameScreen> createState() => _BalanceGameScreenState();
}

class _BalanceGameScreenState extends State<BalanceGameScreen> {
  late BalanceGameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BalanceGameController();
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
    final validation = EquationValidator.validate(eq);
    // final isBalanced = validation.isBalanced;
    final atomCounts = validation.comparisons;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: const AppHeader(
        title: 'Balance Game',
        subtitle: '40 Conservation Challenges',
        showBackButton: true,
      ),
      body: AtomixBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Difficulty Selector. Responsively adapts between 1-row and 2-row
              // layouts to guarantee comfortable readability across 1.0x, 1.2x,
              // and 1.5x text scales without excessive shrinking.
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                  final useTwoRows = constraints.maxWidth < 420 || textScale > 1.1;
                  if (useTwoRows) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: _buildDifficultyChip('Easy', Difficulty.easy)),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: _buildDifficultyChip('Medium', Difficulty.medium)),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(child: _buildDifficultyChip('Hard', Difficulty.hard)),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: _buildDifficultyChip('Expert', Difficulty.expert)),
                          ],
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      for (final entry in <(String, Difficulty)>[
                        ('Easy', Difficulty.easy),
                        ('Medium', Difficulty.medium),
                        ('Hard', Difficulty.hard),
                        ('Expert', Difficulty.expert),
                      ]) ...[
                        Expanded(child: _buildDifficultyChip(entry.$1, entry.$2)),
                        if (entry.$1 != 'Expert')
                          const SizedBox(width: AppSpacing.sm),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Challenge Progress & Score
              AtomixCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Challenge ${_controller.currentIndex + 1} / ${_controller.totalChallenges}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Score: ${_controller.score}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.reactantBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.reactantBorder),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.science_rounded,
                            size: 14,
                            color: AppColors.reactantFg,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'REACTANTS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.reactantFg,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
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

              // Balance Scale visual
              Center(
                child: BalanceScale(
                  leftWeight: atomCounts.fold(
                    0,
                    (sum, item) => sum + item.leftCount,
                  ),
                  rightWeight: atomCounts.fold(
                    0,
                    (sum, item) => sum + item.rightCount,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Products
              AtomixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.productBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.productBorder),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 14,
                            color: AppColors.successDark,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'PRODUCTS',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.successDark,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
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

              // Atom Comparison Table
              AtomixCard(
                color: AppColors.surfaceWhite,
                child: Column(
                  children: [
                    Row(
                      children: const [
                        Expanded(
                          child: Text(
                            'Element',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              'Left',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Right',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.lg),
                    ...atomCounts.map((comp) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _buildComparisonRow(
                          comp.element,
                          comp.leftCount.toString(),
                          comp.rightCount.toString(),
                          isBalanced: comp.leftCount == comp.rightCount,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Feedback Message
              if (_controller.showFeedback)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _controller.isBalanced
                          ? AppColors.successDark
                          : AppColors.errorDark,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _controller.feedbackMessage,
                    style: TextStyle(
                      color: _controller.isBalanced
                          ? AppColors.successDark
                          : AppColors.errorDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _controller.resetChallenge,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.surfaceWhite,
                        foregroundColor: AppColors.accentRed,
                        elevation: 1,
                        side: BorderSide(
                          color: AppColors.accentRed.withValues(alpha: 0.4),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  if (!_controller.isBalanced &&
                      _controller.currentChallenge.hints.isNotEmpty) ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _controller.showHint,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surfaceWhite,
                          foregroundColor: AppColors.primaryBlue,
                          elevation: 1,
                          side: BorderSide(
                            color: AppColors.primaryBlue.withValues(alpha: 0.4),
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Hint',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  if (!_controller.isBalanced)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _controller.checkBalance,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.surfaceWhite,
                          elevation: 2,
                          side: const BorderSide(
                            color: AppColors.darkBlue,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Check',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  if (_controller.isBalanced &&
                      _controller.currentIndex <
                          _controller.totalChallenges - 1) ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _controller.nextChallenge,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: AppColors.surfaceWhite,
                          elevation: 2,
                          side: const BorderSide(
                            color: AppColors.successDark,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Next',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              if (_controller.hintLevel > 0)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: AtomixCard(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(_controller.hintLevel, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Text(
                            'Hint ${index + 1}: ${_controller.currentChallenge.hints[index]}',
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }),
                    ),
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

  Widget _buildDifficultyChip(String label, Difficulty diff) {
    final isSelected = _controller.difficulty == diff;
    return Semantics(
      button: true,
      selected: isSelected,
      label: '$label difficulty',
      child: Tooltip(
        message: 'Select $label difficulty',
        child: InkWell(
          onTap: () {
            AudioController.instance.playSfx(SfxType.buttonTap);
            _controller.setDifficulty(diff);
          },
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.darkBlue
                    : AppColors.surfaceWhite.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.darkBlue : AppColors.divider,
                  width: isSelected ? 1.8 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.darkBlue.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: AppColors.surfaceWhite,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: TextStyle(
                        color: isSelected ? AppColors.surfaceWhite : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonRow(
    String element,
    String left,
    String right, {
    required bool isBalanced,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            element,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Center(
            child: Text(
              left,
              style: TextStyle(
                color: isBalanced
                    ? AppColors.successDark
                    : AppColors.errorDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              right,
              style: TextStyle(
                color: isBalanced
                    ? AppColors.successDark
                    : AppColors.errorDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
