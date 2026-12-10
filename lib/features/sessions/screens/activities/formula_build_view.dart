import 'package:flutter/material.dart';

import '../../../../chemistry/models/substance.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../widgets/molecule_view.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/element_chip.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/state_views.dart';
import 'activity_gate.dart';

/// Session 3 SIMULATE — build a formula that contains a target number of atoms.
///
/// This is **formula construction, not equation balancing**, and the screen
/// says so explicitly. The only place in the whole curriculum where a student
/// adjusts a subscript. Correctness is still checked through the Chemistry
/// Engine: the student's coefficient/subscript pair is turned into a real
/// [Substance] by [FormulaBuildChallenge.build] and its atom count compared.
class FormulaBuildView extends StatefulWidget {
  final FormulaBuildPayload payload;
  final SessionController controller;

  const FormulaBuildView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<FormulaBuildView> createState() => _FormulaBuildViewState();
}

class _FormulaBuildViewState extends State<FormulaBuildView> {
  int _index = 0;
  int _solved = 0;
  int _coefficient = 1;
  int _subscript = 2;
  bool _checked = false;
  bool? _wasCorrect;
  bool _usedWrongUnit = false;

  FormulaBuildChallenge get _challenge => widget.payload.challenges[_index];

  bool get _isLast => _index == widget.payload.challenges.length - 1;

  int get _currentAtoms =>
      _challenge
          .build(_coefficient, _subscript)
          .totalAtomCounts[_challenge.symbol] ??
      0;

  @override
  Widget build(BuildContext context) {
    final challenges = widget.payload.challenges;
    if (challenges.isEmpty) {
      return const EmptyStateView(
        title: 'Nothing to build',
        message: 'This activity has no targets.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: ScoreRules(
        pointsPerItem: 10,
        maxScore: widget.payload.challenges.length * 10,
      ),
      completed: (result) => ActivityCompleteView(
        title: 'Targets reached',
        result: result,
        message: 'Formula building complete.',
        messageFor: (r) =>
            'You built ${r.score.correct} of ${r.rules.itemCount} target '
            'formulas.',
        nextHint:
            'Remember: a coefficient multiplies the whole unit, a subscript '
            'only the atom before it.',
        onRetry: _reset,
        onNext: widget.controller.isLastActivity
            ? null
            : widget.controller.next,
        nextLabel: 'Next Activity',
      ),
      active: _buildActive(),
    );
  }

  Widget _buildActive() {
    final challenge = _challenge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NotBalancingBanner(text: widget.payload.banner),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: ProgressCounterPill(
                label:
                    'Target ${_index + 1} of ${widget.payload.challenges.length}',
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusPill(
              label: '$_solved built',
              isPositive: true,
              showIcon: false,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.primaryBlue.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            children: [
              Text(
                challenge.question,
                textAlign: TextAlign.center,
                style: AppTypography.cardTitle,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '${challenge.targetAtomCount} '
                '${challenge.elementName} atoms',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accentRed,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // PDF page 8: "Target visual on top; construction area below with
        // increment (+/-) controls for coefficients and subscripts".
        _TargetArrangement(
          challenge: challenge,
          substance: _challenge.build(_coefficient, _subscript),
        ),
        const SizedBox(height: AppSpacing.md),
        _BuildControls(
          coefficient: _coefficient,
          subscript: _subscript,
          symbol: challenge.symbol,
          onCoefficient: (delta) => setState(() {
            _coefficient = (_coefficient + delta).clamp(
              1,
              challenge.maxCoefficient,
            );
            _resetAnswer();
          }),
          onSubscript: (delta) => setState(() {
            _subscript = (_subscript + delta).clamp(1, challenge.maxSubscript);
            _resetAnswer();
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        _AtomTally(
          symbol: challenge.symbol,
          coefficient: _coefficient,
          subscript: _subscript,
          atoms: _currentAtoms,
          target: challenge.targetAtomCount,
        ),
        const SizedBox(height: AppSpacing.md),
        if (_checked)
          FeedbackBanner(
            kind: _wasCorrect! ? FeedbackKind.correct : FeedbackKind.incorrect,
            message: _wasCorrect!
                ? 'Exactly right!'
                : (_usedWrongUnit ? 'Right total, wrong unit' : 'Not yet!'),
            explanation: _usedWrongUnit
                ? 'You have the right number of atoms, but the question asked '
                      'you to build from ${challenge.symbol}\u2082 units. '
                      '${challenge.explanation}'
                : challenge.explanation,
            actionLabel: _isLast ? 'See results' : 'Next target',
            onAction: _advance,
          )
        else
          PillButtonRow(
            actions: [
              PillAction(
                label: 'Reset',
                icon: Icons.refresh_rounded,
                color: AppColors.textSecondary,
                onPressed: () => setState(() {
                  _coefficient = 1;
                  _subscript = 2;
                }),
              ),
              PillAction(
                label: 'Check',
                icon: Icons.check_rounded,
                onPressed: _check,
              ),
            ],
          ),
      ],
    );
  }

  void _resetAnswer() {
    _checked = false;
    _wasCorrect = null;
    _usedWrongUnit = false;
  }

  void _check() {
    final correct = _challenge.isCorrect(_coefficient, _subscript);
    final wrongUnit = _challenge.usedWrongUnit(_coefficient, _subscript);
    setState(() {
      _checked = true;
      _wasCorrect = correct;
      _usedWrongUnit = wrongUnit;
      if (correct) _solved += 1;
    });
  }

  void _advance() {
    if (_isLast) {
      widget.controller.recordResult(
        key: widget.controller.activityKey,
        score: _solved * 10,
      );
      setState(() {});
      return;
    }
    setState(() {
      _index += 1;
      _coefficient = 1;
      _subscript = 2;
      _checked = false;
      _wasCorrect = null;
    });
  }

  void _reset() {
    widget.controller.clearCurrentActivity();
    setState(() {
      _index = 0;
      _solved = 0;
      _coefficient = 1;
      _subscript = 2;
      _checked = false;
      _wasCorrect = null;
    });
  }
}

/// The "target molecular arrangement card at top" of PDF page 8.
///
/// It shows what the student's current coefficient and subscript actually add
/// up to, drawn as a molecule cluster, so the two controls below it have an
/// immediate visual consequence. The cluster comes from
/// [FormulaBuildChallenge.build], i.e. from the Chemistry Engine — the widget
/// only chooses how big to draw it.
class _TargetArrangement extends StatelessWidget {
  final FormulaBuildChallenge challenge;
  final Substance substance;

  const _TargetArrangement({required this.challenge, required this.substance});

  @override
  Widget build(BuildContext context) {
    final counts = substance.totalAtomCounts;
    final atoms = counts[challenge.symbol] ?? 0;
    final matches = atoms == challenge.targetAtomCount;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: matches
            ? Color.alphaBlend(
                AppColors.success.withValues(alpha: 0.14),
                Colors.white,
              )
            : AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: matches
              ? AppColors.success
              : AppColors.primaryBlue.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.track_changes_rounded,
                size: 18,
                color: AppColors.darkBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Target arrangement',
                  style: AppTypography.cardTitle.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '$atoms of ${challenge.targetAtomCount} '
                  '${challenge.elementName} atoms',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w800,
                    color: matches
                        ? AppColors.successDark
                        : AppColors.errorDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(child: MoleculeView(substance: substance, atomSize: 22)),
        ],
      ),
    );
  }
}

/// Banner making the construction/balancing distinction explicit.
class _NotBalancingBanner extends StatelessWidget {
  final String text;
  const _NotBalancingBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.accentRed.withValues(alpha: 0.5),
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
          const Icon(Icons.info_rounded, size: 16, color: AppColors.errorDark),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text.isEmpty
                  ? 'You are BUILDING A FORMULA here, not balancing an '
                        'equation.'
                  : text,
              style: AppTypography.caption.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BuildControls extends StatelessWidget {
  final int coefficient;
  final int subscript;
  final String symbol;
  final ValueChanged<int> onCoefficient;
  final ValueChanged<int> onSubscript;

  const _BuildControls({
    required this.coefficient,
    required this.subscript,
    required this.symbol,
    required this.onCoefficient,
    required this.onSubscript,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Slot(
              label: 'Coefficient',
              value: '$coefficient',
              hint: 'molecules',
              onIncrement: () => onCoefficient(1),
              onDecrement: () => onCoefficient(-1),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              prettyFormula('$symbol$subscript'),
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: AppColors.darkBlue,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _Slot(
              label: 'Subscript',
              value: '$subscript',
              hint: 'atoms each',
              onIncrement: () => onSubscript(1),
              onDecrement: () => onSubscript(-1),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  final String label;
  final String value;
  final String hint;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _Slot({
    required this.label,
    required this.value,
    required this.hint,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onDecrement,
              icon: const Icon(Icons.remove_circle_outline_rounded),
              iconSize: 26,
              color: AppColors.accentRed,
              tooltip: 'Decrease $label',
            ),
            SizedBox(
              width: 34,
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.darkBlue,
                ),
              ),
            ),
            IconButton(
              onPressed: onIncrement,
              icon: const Icon(Icons.add_circle_outline_rounded),
              iconSize: 26,
              color: AppColors.success,
              tooltip: 'Increase $label',
            ),
          ],
        ),
        Text(hint, style: AppTypography.caption.copyWith(fontSize: 10)),
      ],
    );
  }
}

class _AtomTally extends StatelessWidget {
  final String symbol;
  final int coefficient;
  final int subscript;
  final int atoms;
  final int target;

  const _AtomTally({
    required this.symbol,
    required this.coefficient,
    required this.subscript,
    required this.atoms,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final matches = atoms == target;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: matches
            ? Color.alphaBlend(
                AppColors.success.withValues(alpha: 0.14),
                Colors.white,
              )
            : AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: matches
              ? AppColors.success
              : AppColors.divider.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          ElementChip(symbol: symbol),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '$coefficient \u00D7 $subscript = $atoms atoms',
              style: AppTypography.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            'Target $target',
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w800,
              color: matches
                  ? AppColors.successDark
                  : AppColors.errorDark,
            ),
          ),
        ],
      ),
    );
  }
}
