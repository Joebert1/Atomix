import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/validation/validator.dart';
import '../../../core/audio/audio_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../utils/chemistry_text.dart';
import 'element_chip.dart';

/// A coefficient lock message shown next to every balancing control.
class SubscriptLockNote extends StatelessWidget {
  final String? text;
  const SubscriptLockNote({super.key, this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_rounded, size: 14, color: AppColors.darkBlue),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text ??
                  'Change the coefficients (the numbers in front), not the '
                      'subscripts.',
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

/// Renders an equation as: `2[H2] + 1[O2] -> 2[H2O]`, optionally with ▲▼ steppers
/// on the coefficients (PDF visual references V-14 and V-35).
///
/// The stepper only ever touches `Substance.coefficient`. Subscripts are
/// rendered straight from the immutable formula, so they cannot be edited.
class EquationBanner extends StatelessWidget {
  final Equation equation;
  final List<int> coefficients;
  final bool interactive;
  final void Function(int index, int delta)? onCoefficientChanged;
  final int minCoefficient;
  final int maxCoefficient;

  const EquationBanner({
    super.key,
    required this.equation,
    required this.coefficients,
    this.interactive = false,
    this.onCoefficientChanged,
    this.minCoefficient = 1,
    this.maxCoefficient = 12,
  });

  Substance _substanceAt(int index) => index < equation.reactants.length
      ? equation.reactants[index]
      : equation.products[index - equation.reactants.length];

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    for (var i = 0; i < equation.reactants.length; i++) {
      if (i > 0) children.add(_operator('+'));
      children.add(_term(i, _substanceAt(i)));
    }

    children.add(_operator('\u2192'));

    for (var i = 0; i < equation.products.length; i++) {
      if (i > 0) children.add(_operator('+'));
      children.add(
        _term(
          equation.reactants.length + i,
          _substanceAt(equation.reactants.length + i),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _operator(String symbol) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Text(
      symbol,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: AppColors.darkBlue,
      ),
    ),
  );

  Widget _term(int slot, Substance substance) {
    final value = slot < coefficients.length ? coefficients[slot] : 1;
    final formula = substance.formula.toString();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (interactive)
          CoefficientStepper(
            value: value,
            onChanged: (delta) => onCoefficientChanged?.call(slot, delta),
            min: minCoefficient,
            max: maxCoefficient,
          )
        else
          _StaticCoefficient(value: value),
        const SizedBox(width: 4),
        Text(
          prettyFormula(formula),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.textNavy,
          ),
        ),
      ],
    );
  }
}

class _StaticCoefficient extends StatelessWidget {
  final int value;
  const _StaticCoefficient({required this.value});

  @override
  Widget build(BuildContext context) {
    if (value == 1) return const SizedBox(width: 6);
    return Container(
      width: 26,
      alignment: Alignment.center,
      child: Text(
        '$value',
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: AppColors.accentRed,
        ),
      ),
    );
  }
}

/// ▲ / value / ▼ control for a single coefficient.
class CoefficientStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  const CoefficientStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primaryBlue, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.keyboard_arrow_up_rounded,
            enabled: value < max,
            onTap: () => onChanged(1),
            tooltip: 'Increase coefficient',
          ),
          Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 2),
            alignment: Alignment.center,
            child: Text(
              '$value',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.darkBlue,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.keyboard_arrow_down_rounded,
            enabled: value > min,
            onTap: () => onChanged(-1),
            tooltip: 'Decrease coefficient',
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final String tooltip;

  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  AudioController.instance.playSfx(SfxType.buttonTap);
                  onTap();
                }
              : null,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Icon(
                  icon,
                  size: 22,
                  color: enabled
                      ? AppColors.darkBlue
                      : AppColors.disabled.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Side-by-side Reactants / Products atom counts (PDF references V-14 and
/// V-31). Mismatched elements are highlighted in red, matching elements in
/// green — the convention the source uses in its own tables.
class AtomCountComparison extends StatelessWidget {
  final Equation equation;
  final List<int>? coefficients;
  final String title;

  const AtomCountComparison({
    super.key,
    required this.equation,
    this.coefficients,
    this.title = 'Atom Count',
  });

  @override
  Widget build(BuildContext context) {
    final applied = coefficients == null
        ? equation
        : equation.copyWithCoefficients(coefficients!);
    final left = EquationValidator.countSide(applied.reactants);
    final right = EquationValidator.countSide(applied.products);
    final symbols = {...left.keys, ...right.keys}.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.primaryBlue.withValues(alpha: 0.35),
                    width: 1.2,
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calculate_rounded,
                      size: 16,
                      color: AppColors.darkBlue,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.darkBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _CountPanel(
                heading: 'Reactants',
                isReactants: true,
                rows: [
                  for (final symbol in symbols)
                    _CountRow(
                      symbol: symbol,
                      count: left[symbol] ?? 0,
                      matches: left[symbol] == right[symbol],
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _CountPanel(
                heading: 'Products',
                isReactants: false,
                rows: [
                  for (final symbol in symbols)
                    _CountRow(
                      symbol: symbol,
                      count: right[symbol] ?? 0,
                      matches: left[symbol] == right[symbol],
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CountPanel extends StatelessWidget {
  final String heading;
  final bool isReactants;
  final List<_CountRow> rows;

  const _CountPanel({
    required this.heading,
    required this.isReactants,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final headerColor = isReactants
        ? AppColors.darkBlue
        : AppColors.successDark;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: headerColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: headerColor.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Text(
              heading,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w900,
                color: headerColor,
              ),
            ),
          ),
          for (final row in rows) row,
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  final String symbol;
  final int count;
  final bool matches;

  const _CountRow({
    required this.symbol,
    required this.count,
    required this.matches,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: elementColor(symbol),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              symbol,
              style: TextStyle(
                color: elementTextColor(symbol),
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                count == 0 ? '\u2014' : '$count',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: matches
                      ? AppColors.successDark
                      : AppColors.errorDark,
                ),
              ),
            ),
          ),
          Icon(
            matches ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 15,
            color: matches ? AppColors.success : AppColors.accentRed,
          ),
        ],
      ),
    );
  }
}

/// Green "Balanced!" / red "Not balanced" verdict banner
/// (PDF references V-04 panel 3/4 and V-21).
class BalanceVerdictBanner extends StatelessWidget {
  final bool isBalanced;
  final String? message;

  const BalanceVerdictBanner({
    super.key,
    required this.isBalanced,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isBalanced ? AppColors.success : AppColors.accentRed;
    final textColor = isBalanced
        ? AppColors.successDark
        : AppColors.errorDark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor.withValues(alpha: 0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isBalanced ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: textColor,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBalanced ? 'Balanced!' : 'Not balanced yet',
                  style: AppTypography.cardTitle.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message ??
                      (isBalanced
                          ? 'The number of atoms of each element is equal on '
                                'both sides.'
                          : 'Look for the element whose counts differ.'),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    height: 1.35,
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
