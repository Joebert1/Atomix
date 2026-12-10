import 'package:flutter/material.dart';

import '../../../../chemistry/models/equation.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/activity_payloads.dart';
import '../../models/session_content.dart';
import '../../state/session_controller.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/equation_banner.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/state_views.dart';
import 'activity_gate.dart';
import 'molecule_atom_counter.dart';

/// BALANCED / NOT BALANCED classification and REACTANT / PRODUCT identification.
///
/// Drives Session 5 EXPLORE (tap to reveal roles), Session 6 EXPLORE, Session 7
/// EXPLORE, Session 8 Atom Detective and Session 9 Imbalance Scanner.
class ClassifyActivityView extends StatefulWidget {
  final ClassifyPayload payload;
  final SessionController controller;

  const ClassifyActivityView({
    super.key,
    required this.payload,
    required this.controller,
  });

  @override
  State<ClassifyActivityView> createState() => _ClassifyActivityViewState();
}

class _ClassifyActivityViewState extends State<ClassifyActivityView> {
  int _index = 0;
  int _correct = 0;
  bool _answered = false;
  bool? _wasCorrect;
  bool _showCounts = true;

  /// PDF page 42 (Session 8 EXPLORE) and page 49 (Session 9 EXPLORE) both list
  /// a "Hint" control on this screen, so the student can ask for the hint
  /// before committing to an answer. Page 43 additionally requires the hint to
  /// appear automatically when an answer is wrong.
  bool _hintShown = false;

  bool get _isRoleMode => widget.payload.mode == ClassificationMode.role;

  int get _total => widget.payload.itemCount;

  int get _pointsEach => widget.payload.rules?.pointsPerItem ?? 5;

  @override
  Widget build(BuildContext context) {
    if (_total == 0) {
      return const EmptyStateView(
        title: 'Nothing to classify',
        message: 'This activity has no items yet.',
      );
    }

    return ActivityGate(
      controller: widget.controller,
      rules: widget.payload.rules,
      completed: (result) => ActivityCompleteView(
        title: 'Activity complete',
        result: result,
        message: 'Activity complete.',
        messageFor: (r) =>
            'You classified ${r.score.correct} of ${r.rules.itemCount} '
            'correctly and scored ${r.score.total} points.',
        nextHint: 'Use Next to carry on with the session.',
        onRetry: _reset,
        onNext: widget.controller.isLastActivity
            ? null
            : widget.controller.next,
        nextLabel: 'Next Activity',
      ),
      active: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            index: _index,
            total: _total,
            correct: _correct,
            pointsEach: _pointsEach,
          ),
          const SizedBox(height: AppSpacing.md),
          if (_isRoleMode) _buildRoleItem() else _buildBalanceItem(),
        ],
      ),
    );
  }

  // --- BALANCED / NOT BALANCED -------------------------------------------

  Widget _buildBalanceItem() {
    final items = widget.payload.balanceItems;
    final item = items[_index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EquationCard(
          equation: item.equation,
          trailing: _IndexChip(index: _index, total: _total),
        ),
        const SizedBox(height: AppSpacing.sm),
        SubscriptLockNote(
          text: _showCounts
              ? 'Count the atoms on both sides, then decide.'
              : 'Atom counts are hidden. Count them yourself.',
        ),
        if (_showCounts) ...[
          const SizedBox(height: AppSpacing.sm),
          if (widget.payload.interactiveAtomCounter)
            // PDF page 35 (V-34, Session 7 EXPLORE) replaces the plain count
            // table with the molecule + stepper "Interactive Atom Counter".
            // The key rebuilds the counter for each new case so a student's
            // experiment never leaks into the next equation.
            MoleculeAtomCounter(
              key: ValueKey('counter_${item.id}'),
              equation: item.equation,
            )
          else
            AtomCountComparison(equation: item.equation, title: 'Atom Count'),
        ],
        const SizedBox(height: AppSpacing.md),
        if (!_answered && item.hint.isNotEmpty)
          PillButtonRow(
            actions: [
              PillAction(
                label: 'Hint',
                icon: Icons.lightbulb_rounded,
                color: AppColors.accentYellow,
                onPressed: _hintShown
                    ? null
                    : () => setState(() => _hintShown = true),
              ),
            ],
          ),
        if (!_answered && _hintShown && item.hint.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          _HintBox(text: item.hint),
        ],
        if (!_answered)
          Row(
            children: [
              Expanded(
                child: _BigChoice(
                  label: 'Balanced',
                  color: AppColors.success,
                  icon: Icons.check_rounded,
                  onTap: () => _answer(true),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _BigChoice(
                  label: 'Not Balanced',
                  color: AppColors.accentRed,
                  icon: Icons.close_rounded,
                  onTap: () => _answer(false),
                ),
              ),
            ],
          )
        else ...[
          FeedbackBanner(
            kind: _wasCorrect! ? FeedbackKind.correct : FeedbackKind.incorrect,
            message: _wasCorrect! ? 'Correct!' : 'Not quite!',
            explanation: item.explanation,
            actionLabel: _index == _total - 1 ? 'See results' : 'Next Equation',
            onAction: _advance,
          ),
          if (item.hint.isNotEmpty && (_hintShown || !_wasCorrect!)) ...[
            const SizedBox(height: AppSpacing.sm),
            _HintBox(text: item.hint),
          ],
        ],
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: () => setState(() => _showCounts = !_showCounts),
          icon: Icon(
            _showCounts
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            size: 16,
          ),
          label: Text(_showCounts ? 'Hide Atom Count' : 'Show Atom Count'),
        ),
      ],
    );
  }

  // --- REACTANT / PRODUCT ------------------------------------------------

  Widget _buildRoleItem() {
    final items = widget.payload.roleItems;
    final item = items[_index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EquationCard(
          equation: item.equation,
          highlight: item.symbol,
          trailing: _IndexChip(index: _index, total: _total),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Is ${prettyFormula(item.symbol)} a reactant or a product?',
          style: AppTypography.cardTitle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        if (!_answered)
          Row(
            children: [
              Expanded(
                child: _BigChoice(
                  label: 'Reactant',
                  color: AppColors.primaryBlue,
                  icon: Icons.science_rounded,
                  onTap: () => _answer(!item.isProduct),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _BigChoice(
                  label: 'Product',
                  color: AppColors.success,
                  icon: Icons.emoji_events_rounded,
                  onTap: () => _answer(item.isProduct),
                ),
              ),
            ],
          )
        else ...[
          FeedbackBanner(
            kind: _wasCorrect! ? FeedbackKind.correct : FeedbackKind.incorrect,
            message: _wasCorrect! ? 'Correct!' : 'Not quite!',
            explanation: item.explanation,
            actionLabel: _index == _total - 1 ? 'See results' : 'Next',
            onAction: _advance,
          ),
        ],
      ],
    );
  }

  // --- shared behaviour --------------------------------------------------

  void _answer(bool value) {
    final bool actual;
    if (_isRoleMode) {
      final item = widget.payload.roleItems[_index];
      actual = value == item.isProduct;
    } else {
      final item = widget.payload.balanceItems[_index];
      // Ground truth comes from the Chemistry Engine, never from a stored key.
      actual = value == item.isBalanced;
    }

    setState(() {
      _answered = true;
      _wasCorrect = actual;
      if (actual) _correct += 1;
    });
  }

  void _advance() {
    if (_index == _total - 1) {
      widget.controller.recordResult(
        key: widget.controller.activityKey,
        score: _correct * _pointsEach,
      );
      setState(() {});
      return;
    }
    setState(() {
      _index += 1;
      _answered = false;
      _wasCorrect = null;
      _hintShown = false;
    });
  }

  void _reset() {
    widget.controller.clearCurrentActivity();
    setState(() {
      _index = 0;
      _correct = 0;
      _answered = false;
      _wasCorrect = null;
      _hintShown = false;
    });
  }
}

class _Header extends StatelessWidget {
  final int index;
  final int total;
  final int correct;
  final int pointsEach;

  const _Header({
    required this.index,
    required this.total,
    required this.correct,
    required this.pointsEach,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Case ${index + 1} of $total',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
            StatusPill(
              label: '$correct correct \u2022 ${correct * pointsEach} pts',
              isPositive: true,
              showIcon: false,
            ),
          ],
        ),
        // PDF page 42 (Session 8 EXPLORE) and page 49 (Session 9 EXPLORE) both
        // list "a progress bar" as part of this screen's appearance.
        const SizedBox(height: AppSpacing.xs),
        LinearProgressIndicator(
          value: total == 0 ? 0 : (index + 1) / total,
          minHeight: 6,
          backgroundColor: Colors.white.withValues(alpha: 0.35),
          valueColor: const AlwaysStoppedAnimation(Colors.white),
        ),
      ],
    );
  }
}

class _IndexChip extends StatelessWidget {
  final int index;
  final int total;
  const _IndexChip({required this.index, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.darkBlue,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${index + 1}/$total',
        style: AppTypography.caption.copyWith(
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _EquationCard extends StatelessWidget {
  final Equation equation;
  final String? highlight;
  final Widget? trailing;

  const _EquationCard({required this.equation, this.highlight, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          if (trailing != null) ...[
            Align(alignment: Alignment.centerLeft, child: trailing!),
            const SizedBox(height: AppSpacing.sm),
          ],
          HighlightedFormula(
            rawFormula: equation.toString(),
            highlightSymbol: highlight,
            fontSize: 26,
          ),
        ],
      ),
    );
  }
}

class _BigChoice extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _BigChoice({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  Color get _textColor {
    if (color == AppColors.primaryBlue) return AppColors.darkBlue;
    if (color == AppColors.success) return AppColors.successDark;
    if (color == AppColors.accentRed) return AppColors.errorDark;
    return color;
  }

  @override
  Widget build(BuildContext context) {
    final textColor = _textColor;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              color.withValues(alpha: 0.12),
              Colors.white,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: textColor, size: 28),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: textColor,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HintBox extends StatelessWidget {
  final String text;
  const _HintBox({required this.text});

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
        ],
      ),
    );
  }
}
