import 'package:flutter/material.dart';

import '../../../../chemistry/models/equation.dart';
import '../../../../chemistry/models/substance.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../widgets/equation_banner.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/molecule_balance_scale.dart';
import '../../widgets/score_panel.dart';

/// Reusable coefficient-only balancing body.
///
/// Drives the equation-by-equation balancing loop itself and knows nothing
/// about progress, scoring or the session controller: the host supplies an
/// [onFinished] callback with the number of equations the student balanced.
///
/// Two hosts use it today:
///
///  * [BalanceSimView] — Session 6/7/8/9/10 SIMULATE ("Live Balancing Lab",
///    PDF pages 25-27, 36-37, 45, 51-52, 58-59), which records the result and
///    swaps in the completion view;
///  * [QuizView] — Session 7 PLAY "Make the Atoms Equal" (PDF page 37), whose
///    printed sample questions are "given an unbalanced chemical equation and
///    choose or enter the correct coefficients to balance it". The source
///    prescribes the identical mechanic, so PLAY reuses this body instead of
///    growing a second copy of the coefficient steppers.
///
/// Two invariants are enforced here:
///
///  * only `Substance.coefficient` is ever written — the steppers call
///    `Equation.copyWithCoefficients`, which leaves every formula string
///    untouched;
///  * "balanced" is always decided by [EquationValidator] through
///    [BalanceChallenge.isBalanced], never by a stored answer.
class BalanceTaskRunner extends StatefulWidget {
  final List<BalanceChallenge> challenges;

  /// Points shown beside the solved tally. The source prints no point value
  /// for Session 7 PLAY's balance tasks, so that host passes `0`.
  final int pointsPerTask;

  final bool showProgressCounter;

  /// Noun used in the progress line, e.g. `Challenge 1 of 5` or `Task 1 of 5`.
  final String taskNoun;

  /// Label on the feedback banner's forward action between tasks.
  final String nextLabel;

  /// Label on the feedback banner's forward action after the final task.
  final String finishLabel;

  /// Called with the number of equations balanced once the last task is
  /// checked. The host owns recording the result.
  final ValueChanged<int>? onFinished;

  /// Whether to show the running point tally.
  ///
  /// Session 7 PLAY turns this off: the source prints a point value for the
  /// ten multiple-choice items only, so showing a tally here would report a
  /// score the curriculum never defines.
  final bool showScore;

  const BalanceTaskRunner({
    super.key,
    required this.challenges,
    this.pointsPerTask = 10,
    this.showProgressCounter = true,
    this.taskNoun = 'Challenge',
    this.nextLabel = 'Next Challenge',
    this.finishLabel = 'See results',
    this.onFinished,
    this.showScore = true,
  });

  @override
  State<BalanceTaskRunner> createState() => _BalanceTaskRunnerState();
}

class _BalanceTaskRunnerState extends State<BalanceTaskRunner> {
  int _index = 0;
  List<int> _coefficients = const [];
  int _solved = 0;
  int _hintLevel = 0;
  bool _checked = false;
  bool? _wasCorrect;
  bool _alreadyCounted = false;

  BalanceChallenge get _challenge => widget.challenges[_index];

  @override
  void initState() {
    super.initState();
    _coefficients = _allOnes(_challenge);
  }

  List<int> _allOnes(BalanceChallenge challenge) => List<int>.filled(
    challenge.equation.reactants.length + challenge.equation.products.length,
    1,
  );

  @override
  Widget build(BuildContext context) {
    if (widget.challenges.isEmpty) {
      return const SizedBox.shrink();
    }
    return _buildActive();
  }

  Widget _buildActive() {
    final challenge = _challenge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showProgressCounter)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: ProgressCounterPill(
                    label:
                        '${widget.taskNoun} ${_index + 1} of '
                        '${widget.challenges.length}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                StatusPill(
                  label: '$_solved balanced',
                  isPositive: true,
                  showIcon: false,
                ),
              ],
            ),
          ),
        BalanceChallengeHeader(title: challenge.title),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              EquationBanner(
                equation: challenge.equation,
                coefficients: _coefficients,
                interactive: true,
                onCoefficientChanged: _changeCoefficient,
              ),
              const SizedBox(height: AppSpacing.sm),
              const SubscriptLockNote(),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AtomCountComparison(
          equation: challenge.equation,
          coefficients: _coefficients,
          title: 'Atom Counter',
        ),
        const SizedBox(height: AppSpacing.md),
        BalanceScaleRow(
          equation: challenge.equation,
          coefficients: _coefficients,
        ),
        const SizedBox(height: AppSpacing.md),
        BalanceVerdictBanner(
          isBalanced: challenge.isBalanced(_currentEquation),
          message: challenge.isBalanced(_currentEquation)
              ? 'The number of atoms is equal on both sides.'
              : 'Keep adjusting the coefficients until every element matches.',
        ),
        const SizedBox(height: AppSpacing.md),
        if (_hintLevel > 0 && _hintLevel <= challenge.hints.length)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: BalanceHintBox(
              text: challenge.hints[_hintLevel - 1],
              onNext: _hintLevel < challenge.hints.length ? _nextHint : null,
            ),
          ),
        PillButtonRow(
          actions: [
            PillAction(
              label: 'Hint',
              icon: Icons.lightbulb_rounded,
              color: AppColors.accentYellow,
              onPressed: challenge.hints.isEmpty ? null : _nextHint,
            ),
            PillAction(
              label: 'Reset',
              icon: Icons.refresh_rounded,
              color: AppColors.textSecondary,
              onPressed: _resetChallenge,
            ),
            PillAction(
              label: 'Check Answer',
              icon: Icons.check_rounded,
              color: AppColors.primaryBlue,
              onPressed: _checked ? null : _check,
            ),
          ],
        ),
        if (_checked) ...[
          const SizedBox(height: AppSpacing.md),
          FeedbackBanner(
            kind: _wasCorrect! ? FeedbackKind.correct : FeedbackKind.incorrect,
            message: _wasCorrect! ? 'Balanced!' : 'Not balanced yet',
            explanation: _wasCorrect!
                ? (challenge.correctFeedback.isEmpty
                      ? 'Both sides now hold the same number of atoms of each '
                            'element.'
                      : challenge.correctFeedback)
                : (challenge.incorrectFeedback.isEmpty
                      ? 'Check the number of atoms on both sides and try '
                            'again.'
                      : challenge.incorrectFeedback),
            actionLabel: _isLast ? widget.finishLabel : widget.nextLabel,
            onAction: _advance,
          ),
          if (widget.showScore) ...[
            const SizedBox(height: AppSpacing.sm),
            ScoreChipRow(
              score: ScoreBreakdown(
                correct: _solved,
                pointsPerCorrect: widget.pointsPerTask,
              ),
            ),
          ],
        ],
      ],
    );
  }

  bool get _isLast => _index == widget.challenges.length - 1;

  // Derived equation built ONLY by changing coefficients. Formula strings are
  // carried over from the source equation by `copyWithCoefficients`.
  Equation get _currentEquation =>
      _challenge.equation.copyWithCoefficients(_coefficients);

  void _changeCoefficient(int slot, int delta) {
    setState(() {
      final next = List<int>.from(_coefficients);
      next[slot] = (next[slot] + delta).clamp(1, 12);
      _coefficients = next;
      if (_checked) {
        // Re-evaluate live so the verdict never shows a stale result.
        _checked = false;
        _wasCorrect = null;
      }
    });
  }

  void _check() {
    final correct = _challenge.isBalanced(_currentEquation);
    setState(() {
      _checked = true;
      _wasCorrect = correct;
      if (correct && !_alreadyCounted) {
        _solved += 1;
        _alreadyCounted = true;
      }
    });
  }

  void _advance() {
    if (_isLast) {
      widget.onFinished?.call(_solved);
      return;
    }
    setState(() {
      _index += 1;
      _coefficients = _allOnes(_challenge);
      _hintLevel = 0;
      _checked = false;
      _wasCorrect = null;
      _alreadyCounted = false;
    });
  }

  void _resetChallenge() {
    setState(() {
      _coefficients = _allOnes(_challenge);
      _hintLevel = 0;
      _checked = false;
      _wasCorrect = null;
      _alreadyCounted = false;
    });
  }

  void _nextHint() {
    if (_hintLevel < _challenge.hints.length) {
      setState(() => _hintLevel += 1);
    }
  }
}

/// The physical balance scale, driven by the real atom totals on each side.
///
/// PDF page 37 (V-36, Session 7 SIMULATE) draws the molecules themselves on the
/// pans — `2H₂ (4 H atoms)`, `O₂ (2 O atoms)` against
/// `2H₂O (4 H atoms + 2 O atoms)` — so the clusters and their atom captions
/// follow the coefficients the student is dialling in. Page 36 (V-35) adds the
/// coefficient steppers, which live in [EquationBanner] above.
class BalanceScaleRow extends StatelessWidget {
  final Equation equation;
  final List<int> coefficients;

  const BalanceScaleRow({
    super.key,
    required this.equation,
    required this.coefficients,
  });

  @override
  Widget build(BuildContext context) {
    final applied = equation.copyWithCoefficients(coefficients);
    final left = sideCounts(applied.reactants);
    final right = sideCounts(applied.products);

    final leftTotal = left.values.fold<int>(0, (sum, v) => sum + v);
    final rightTotal = right.values.fold<int>(0, (sum, v) => sum + v);

    final level = leftTotal == rightTotal;
    final total = leftTotal + rightTotal;

    final leftItems = _pan(applied.reactants);
    final rightItems = _pan(applied.products);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: level
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.surfaceWhite.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: level
              ? AppColors.success.withValues(alpha: 0.45)
              : AppColors.divider.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          MoleculeBalanceScale(
            left: leftItems,
            right: rightItems,
            leftWeight: total == 0 ? 1 : leftTotal / total,
            rightWeight: total == 0 ? 1 : rightTotal / total,
          ),
          MoleculePanCaptions(left: leftItems, right: rightItems),
          // V-36 (PDF page 37) labels the two pans at the foot of the scale.
          // They name the pans, while AtomCountComparison above names the two
          // count tables, so neither label duplicates the other.
          Row(
            children: [
              const Expanded(
                child: BalancePanChip('Reactants', AppColors.primaryBlue),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: BalancePanChip('Products', AppColors.success),
              ),
            ],
          ),
          Text(
            level
                ? 'Reactants ${_format(left)} • Products '
                      '${_format(right)} — the scale is level.'
                : 'Reactants ${_format(left)} • Products '
                      '${_format(right)} — not yet equal.',
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: level ? AppColors.success : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  static List<MoleculePanItem> _pan(List<Substance> side) => [
    for (final substance in side)
      MoleculePanItem.counted(substance, substance.totalAtomCounts),
  ];

  static String _format(Map<String, int> counts) {
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.map((e) => '${e.key}${e.value}').join(' + ');
  }
}

/// V-36's pale "Reactants" / "Products" chips at the foot of the scale.
class BalancePanChip extends StatelessWidget {
  final String label;
  final Color color;

  const BalancePanChip(this.label, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    final textColor = color == AppColors.primaryBlue
        ? AppColors.darkBlue
        : AppColors.successDark;

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class BalanceChallengeHeader extends StatelessWidget {
  final String title;
  const BalanceChallengeHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: AppTypography.cardTitle.copyWith(
          color: AppColors.darkBlue,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class BalanceHintBox extends StatelessWidget {
  final String text;
  final VoidCallback? onNext;

  const BalanceHintBox({super.key, required this.text, this.onNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFB27600).withValues(alpha: 0.5),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_rounded,
            size: 16,
            color: Color(0xFFB27600),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySecondary.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onNext != null)
            TextButton(
              onPressed: onNext,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF7A5000),
              ),
              child: const Text('Next Hint'),
            ),
        ],
      ),
    );
  }
}
