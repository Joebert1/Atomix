import 'package:flutter/material.dart';

import '../../../../chemistry/models/equation.dart';
import '../../../../chemistry/models/substance.dart';
import '../../../../chemistry/validation/validator.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../widgets/molecule_view.dart';
import '../../utils/chemistry_text.dart';

/// The "Interactive Atom Counter" of PDF page 35 (V-34, Session 7 EXPLORE).
///
/// The source screen shows, for the equation `H₂ + O₂ → H₂O`:
///
///  * a Reactants panel listing each reactant with its **molecule cluster**
///    (`H₂`, `O₂`) and an "Atoms" row of `− value +` steppers;
///  * a Products panel doing the same for each product (`H₂O`);
///  * a footer reading "Atoms on both sides:" with one chip per element
///    showing `2 = 2`.
///
/// The steppers change only what is **displayed**. The true counts always come
/// from [EquationValidator], and the footer chips therefore turn red and show a
/// `✗` the moment a displayed count stops matching — a hypothesis the student
/// is testing, never an accepted answer. Grading stays with
/// [BalanceClassItem.isBalanced]
///
/// Documented source contradiction (Stage D, PDF page 35): V-34's own footer
/// prints `O 1 = 1` for `H₂ + O₂ → H₂O`, which contradicts the `O₂` reactant
/// printed directly above it on the same screen — O is 2 on the left and 1 on
/// the right. That chip value is reproduced here as the engine actually
/// reports it (`2 = 1`) rather than copied from the mock-up, so the screen
/// never asserts an equality the Chemistry Engine rejects. on the classify screen.
class MoleculeAtomCounter extends StatefulWidget {
  final Equation equation;
  final String title;

  const MoleculeAtomCounter({
    super.key,
    required this.equation,
    this.title = 'Atom Counter',
  });

  @override
  State<MoleculeAtomCounter> createState() => _MoleculeAtomCounterState();
}

class _MoleculeAtomCounterState extends State<MoleculeAtomCounter> {
  /// Student-touched display counts, keyed `left:H` / `right:O`. Anything not
  /// listed here shows the engine's own count.
  final Map<String, int> _displayed = {};

  static const int _maxDisplayCount = 12;

  Equation get _equation => widget.equation;

  @override
  void didUpdateWidget(covariant MoleculeAtomCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new case must never inherit the previous case's experiment.
    if (!identical(oldWidget.equation, _equation)) _displayed.clear();
  }

  int _count(String side, String symbol, int actual) =>
      _displayed['$side:$symbol'] ?? actual;

  void _step(String side, String symbol, int actual, int delta) {
    setState(() {
      final next = (_count(side, symbol, actual) + delta).clamp(
        0,
        _maxDisplayCount,
      );
      _displayed['$side:$symbol'] = next;
    });
  }

  void _reset() => setState(_displayed.clear);

  @override
  Widget build(BuildContext context) {
    final equation = _equation;
    final left = EquationValidator.countSide(equation.reactants);
    final right = EquationValidator.countSide(equation.products);
    final symbols = {...left.keys, ...right.keys}.toList()..sort();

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
          FittedBox(
            child: Text(
              prettyFormula(equation.toString()),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.darkBlue,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _SidePanel(
                  heading: 'Reactants',
                  isReactants: true,
                  substances: equation.reactants,
                  side: 'left',
                  truth: left,
                  count: _count,
                  step: _step,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _SidePanel(
                  heading: 'Products',
                  isReactants: false,
                  substances: equation.products,
                  side: 'right',
                  truth: right,
                  count: _count,
                  step: _step,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _BothSidesFooter(
            symbols: symbols,
            left: left,
            right: right,
            count: _count,
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _displayed.isEmpty ? null : _reset,
              icon: const Icon(Icons.restart_alt_rounded, size: 16),
              label: const Text('Reset counts'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const MoleculeQuickGuide(),
        ],
      ),
    );
  }
}

/// The "Quick Guide" panel of PDF page 35 (V-34).
///
/// The source prints it in the right-hand column as a pale blue card with a
/// navy heading and five numbered steps. The wording below is transcribed
/// verbatim from that screenshot — nothing here is invented.
///
/// It is rendered full width below the counter rather than beside it: at 360 px
/// the two side-by-side columns of the mock-up would leave neither the
/// Reactants/Products panels nor this guide enough room to stay legible.
class MoleculeQuickGuide extends StatelessWidget {
  const MoleculeQuickGuide({super.key});

  /// V-34's five steps, verbatim.
  static const List<String> steps = [
    'Identify each element in the formula.',
    'Check the subscripts to count the atoms.',
    'If there is no subscript, count it as 1 atom.',
    'Multiply by the coefficient (if present).',
    'Compare the atoms on both sides.',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_rounded,
                size: 18,
                color: AppColors.darkBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Quick Guide',
                  style: AppTypography.cardTitle.copyWith(
                    fontSize: 15,
                    color: AppColors.darkBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.darkBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: AppTypography.bodySecondary.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  final String heading;
  final bool isReactants;
  final List<Substance> substances;
  final String side;
  final Map<String, int> truth;
  final int Function(String side, String symbol, int actual) count;
  final void Function(String side, String symbol, int actual, int delta) step;

  const _SidePanel({
    required this.heading,
    required this.isReactants,
    required this.substances,
    required this.side,
    required this.truth,
    required this.count,
    required this.step,
  });

  @override
  Widget build(BuildContext context) {
    final color = isReactants ? AppColors.primaryBlue : AppColors.success;
    final symbols = <String>[];
    for (final substance in substances) {
      substance.formula.atomCounts.forEach((symbol, _) {
        if (!symbols.contains(symbol)) symbols.add(symbol);
      });
    }

    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
            ),
            child: Text(
              heading,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          for (final substance in substances)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prettyFormula(substance.toString()),
                    style: AppTypography.cardTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: FittedBox(
                      child: MoleculeView(substance: substance, atomSize: 22),
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final symbol in substance.formula.atomCounts.keys)
                    _AtomRow(
                      symbol: symbol,
                      value: count(side, symbol, truth[symbol] ?? 0),
                      onChanged: (delta) =>
                          step(side, symbol, truth[symbol] ?? 0, delta),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AtomRow extends StatelessWidget {
  final String symbol;
  final int value;
  final ValueChanged<int> onChanged;

  const _AtomRow({
    required this.symbol,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AtomSphere(symbol: symbol, size: 20),
        const SizedBox(width: 4),
        _StepButton(
          icon: Icons.remove_rounded,
          tooltip: 'Fewer $symbol',
          onPressed: () => onChanged(-1),
        ),
        SizedBox(
          width: 26,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTypography.cardTitle.copyWith(fontSize: 15),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          tooltip: 'More $symbol',
          onPressed: () => onChanged(1),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: AppColors.primaryBlue),
          ),
        ),
      ),
    );
  }
}

/// V-34's footer: one chip per element reading `2 = 2`.
class _BothSidesFooter extends StatelessWidget {
  final List<String> symbols;
  final Map<String, int> left;
  final Map<String, int> right;
  final int Function(String side, String symbol, int actual) count;

  const _BothSidesFooter({
    required this.symbols,
    required this.left,
    required this.right,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: AppColors.success,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Atoms on both sides:',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: 6,
            children: [
              for (final symbol in symbols)
                Builder(
                  builder: (context) {
                    final l = count('left', symbol, left[symbol] ?? 0);
                    final r = count('right', symbol, right[symbol] ?? 0);
                    final equal = l == r;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: equal
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.accentRed.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: equal
                              ? AppColors.success
                              : AppColors.accentRed,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AtomSphere(symbol: symbol, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '$l = $r',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: equal
                                  ? AppColors.success
                                  : AppColors.accentRed,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
