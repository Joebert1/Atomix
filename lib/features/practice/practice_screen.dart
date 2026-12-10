import 'package:flutter/material.dart';
import '../../core/audio/audio_controller.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atomix_background.dart';
import '../../widgets/atomix_card.dart';

import '../../core/widgets/atomix_screen_header.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import 'widgets/coefficient_control.dart';
import 'state/practice_controller.dart';
import 'models/practice_question.dart';
import '../../chemistry/validation/validator.dart';
import '../../widgets/balance_scale.dart';
import '../sessions/utils/chemistry_text.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late PracticeController _controller;
  final ScrollController _questionScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = PracticeController();
    _controller.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChanged);
    _controller.dispose();
    _questionScrollController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    setState(() {});
    _scrollToActiveQuestion();
  }

  void _scrollToActiveQuestion() {
    if (!_questionScrollController.hasClients) return;
    const itemWidth = 44.0;
    final target = (_controller.currentIndex * itemWidth) - 80.0;
    final maxScroll = _questionScrollController.position.maxScrollExtent;
    final clamped = target.clamp(0.0, maxScroll);
    _questionScrollController.animateTo(
      clamped,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final eq = _controller.currentEquation;
    final validation = EquationValidator.validate(eq);
    // final isBalanced = validation.isBalanced;
    final atomCounts = validation.comparisons;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppHeader(showBackButton: true),
      body: AtomixBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: kToolbarHeight + AppSpacing.md),

              const AtomixScreenHeader(
                title: 'Practice Problems',
                subtitle: 'Practice makes progress!',
              ),
              const SizedBox(height: AppSpacing.xl),

              // Difficulty Selector. Responsively adapts layout to guarantee
              // comfortable readability across 1.0x, 1.2x, and 1.5x text scales
              // without excessive shrinking.
              LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                  final useMultiRow = constraints.maxWidth < 360 || textScale > 1.2;
                  if (useMultiRow) {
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
                          ],
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(
                        child: _buildDifficultyChip('Easy', Difficulty.easy),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildDifficultyChip('Medium', Difficulty.medium),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildDifficultyChip('Hard', Difficulty.hard),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              // Question Navigation
              AtomixCard(
                child: Column(
                  children: [
                    Text(
                      'Question ${_controller.currentIndex + 1}/${_controller.totalQuestions}',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      controller: _questionScrollController,
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_controller.totalQuestions, (
                          index,
                        ) {
                          final isSelected = index == _controller.currentIndex;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2.0,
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
                                    _controller.goToQuestion(index);
                                  },
                                  borderRadius: BorderRadius.circular(24),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                    child: Center(
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.primaryBlue
                                              : AppColors.divider,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          '${index + 1}',
                                          style: TextStyle(
                                            color: isSelected
                                                ? AppColors.surfaceWhite
                                                : AppColors.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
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
                    const Divider(height: AppSpacing.lg),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        prettyFormula(eq.toString()),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      validation.isBalanced
                          ? '✓ Equation is balanced!'
                          : '⚖ Adjust coefficients below to balance',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: validation.isBalanced
                            ? AppColors.successDark
                            : AppColors.amberDeep,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Controls Note
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: AppColors.accentRed,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Subscripts are locked. Only coefficients change.',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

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

              // Interactive Balance Scale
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      final element = comp.element;
                      final left = comp.leftCount;
                      final right = comp.rightCount;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _buildComparisonRow(
                          element,
                          left.toString(),
                          right.toString(),
                          isBalanced: left == right,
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
                      color: _controller.isCorrect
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
                  child: Column(
                    children: [
                      if (!_controller.isCorrect) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorLight.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.analytics_outlined,
                                size: 14,
                                color: AppColors.errorDark,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'BALANCE DIAGNOSIS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.errorDark,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successLight.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.productBorder),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: AppColors.successDark,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'CONSERVATION OF MASS ACHIEVED',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.successDark,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _controller.isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.balance_rounded,
                            color: _controller.isCorrect
                                ? AppColors.successDark
                                : AppColors.errorDark,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            _controller.isCorrect
                                ? '✓ Balanced!'
                                : '⚖ Not balanced yet',
                            style: TextStyle(
                              color: _controller.isCorrect
                                  ? AppColors.successDark
                                  : AppColors.errorDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      if (!_controller.isCorrect) ...[
                        const SizedBox(height: AppSpacing.sm),
                        ...atomCounts.map((comp) {
                          final isBal = comp.leftCount == comp.rightCount;
                          return Text(
                            '${comp.element}   ${isBal ? '✓' : '✗'} ${comp.leftCount} ${isBal ? '=' : '≠'} ${comp.rightCount}',
                            style: TextStyle(
                              color: isBal
                                  ? AppColors.successDark
                                  : AppColors.errorDark,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          );
                        }),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceWhite.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.lightbulb_outline_rounded,
                                size: 18,
                                color: AppColors.errorDark,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Improvement Tip: ${_controller.feedbackMessage}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _controller.resetQuestion,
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
                  if (!_controller.isCorrect &&
                      _controller.currentQuestion.hints.isNotEmpty) ...[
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
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _controller.checkAnswer,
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
                            'Hint ${index + 1}: ${_controller.currentQuestion.hints[index]}',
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
                        color: isSelected
                            ? AppColors.surfaceWhite
                            : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        fontSize: 13,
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
