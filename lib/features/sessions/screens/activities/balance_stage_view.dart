import 'package:flutter/material.dart';

import '../../../../chemistry/models/equation.dart';
import '../../../../chemistry/models/substance.dart';
import '../../../../chemistry/validation/validator.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../models/session_content.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/molecule_balance_scale.dart';

/// Reproduces the two conservation-scale screens in the source.
///
/// * [ConservationScaleStyle.session7Learn] — V-30, PDF page 34.
/// * [ConservationScaleStyle.session6Learn] — V-11, PDF page 20.
///
/// Both put real molecule clusters on the pans; only V-11 adds the `Key` panel,
/// the "Atom Count" summary and the BALANCED! pill, so those are drawn only for
/// that style. Every number on screen comes from the Chemistry Engine.
class BalanceScaleStageView extends StatelessWidget {
  final BalanceScaleStageBlock block;

  const BalanceScaleStageView({super.key, required this.block});

  @override
  Widget build(BuildContext context) {
    final equation = block.equation;
    final left = EquationValidator.countSide(equation.reactants);
    final right = EquationValidator.countSide(equation.products);
    final leftTotal = left.values.fold<int>(0, (a, b) => a + b);
    final rightTotal = right.values.fold<int>(0, (a, b) => a + b);
    final balanced = EquationValidator.validate(equation).isBalanced;
    final counted = block.style == ConservationScaleStyle.session6Learn;
    final leftItems = _panItems(equation.reactants, counted);
    final rightItems = _panItems(equation.products, counted);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!counted) ...[
            Row(
              children: [
                const Expanded(
                  child: _SideChip(
                    label: 'Reactants',
                    color: AppColors.primaryBlue,
                  ),
                ),
                const Expanded(
                  child: _SideChip(label: 'Products', color: AppColors.success),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          MoleculeBalanceScale(
            left: leftItems,
            right: rightItems,
            leftWeight: _weight(leftTotal, leftTotal + rightTotal),
            rightWeight: _weight(rightTotal, leftTotal + rightTotal),
          ),
          MoleculePanCaptions(left: leftItems, right: rightItems),
          if (!counted) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _FormulaLabel(
                    text: prettyFormula(
                      equation.reactants.map((s) => s.toString()).join(' + '),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _FormulaLabel(
                    text: prettyFormula(
                      equation.products.map((s) => s.toString()).join(' + '),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (counted) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _KeyPanel(equation: equation)),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _AtomCountPanel(left: left, right: right),
                ),
              ],
            ),
          ],
          if (block.caption.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _CaptionBar(text: block.caption),
          ],
          if (counted && balanced) ...[
            const SizedBox(height: AppSpacing.sm),
            const _BalancedPill(),
          ],
        ],
      ),
    );
  }

  static double _weight(int part, int total) => total == 0 ? 1 : part / total;

  static List<MoleculePanItem> _panItems(List<Substance> side, bool counted) =>
      [
        for (final substance in side)
          counted
              ? MoleculePanItem.counted(substance, substance.totalAtomCounts)
              : MoleculePanItem(substance),
      ];
}

class _SideChip extends StatelessWidget {
  final String label;
  final Color color;

  const _SideChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

/// The cream formula box the source hangs under each side of the beam (V-30).
class _FormulaLabel extends StatelessWidget {
  final String text;

  const _FormulaLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF1DC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4C79A)),
      ),
      child: FittedBox(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// V-30's closing line, printed in an amber bar under the scale.
class _CaptionBar extends StatelessWidget {
  final String text;

  const _CaptionBar({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.accentYellow.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accentYellow),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.cardTitle.copyWith(fontSize: 15),
      ),
    );
  }
}

/// V-11's `Key` panel: a coloured sphere per element with its name.
class _KeyPanel extends StatelessWidget {
  final Equation equation;

  const _KeyPanel({required this.equation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Key:',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          MoleculeAtomKey(
            symbols: MoleculeAtomKey.elementsOf(equation),
            describe: (symbol) =>
                '$symbol = ${symbol == 'H' ? 'Hydrogen' : 'Oxygen'} atom',
            atomSize: 18,
          ),
        ],
      ),
    );
  }
}

/// V-11's "Atom Count" summary. When both sides hold the same total for every
/// element it reads `H = 4 / O = 2 / (Both sides)`, otherwise it spells the two
/// counts out so the screen can never claim an equality the engine rejects.
class _AtomCountPanel extends StatelessWidget {
  final Map<String, int> left;
  final Map<String, int> right;

  const _AtomCountPanel({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final symbols = {...left.keys, ...right.keys}.toList()..sort();
    final allEqual = symbols.every((s) => left[s] == right[s]);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Atom Count:',
            style: AppTypography.caption.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          for (final symbol in symbols)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                allEqual
                    ? '$symbol = ${left[symbol]}'
                    : '$symbol = ${left[symbol]} \u2192 ${right[symbol]}',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const Divider(height: AppSpacing.sm),
          Text(
            allEqual ? '(Both sides)' : '(Sides differ)',
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: allEqual ? AppColors.success : AppColors.accentRed,
            ),
          ),
        ],
      ),
    );
  }
}

/// V-11's green BALANCED! pill.
class _BalancedPill extends StatelessWidget {
  const _BalancedPill();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.success,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 6),
                Text(
                  'BALANCED!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
