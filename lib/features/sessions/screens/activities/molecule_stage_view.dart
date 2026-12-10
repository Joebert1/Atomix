import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../chemistry/models/equation.dart';
import '../../../../chemistry/models/substance.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../widgets/molecule_view.dart';
import '../../models/session_content.dart';
import '../../utils/chemistry_text.dart';
import '../../widgets/equation_banner.dart';
import '../../widgets/feedback_banner.dart';
import '../../widgets/molecule_balance_scale.dart';

/// Diameter of one atom sphere in the stage, in logical pixels. Small enough
/// that the widest cluster the source draws (methane, three spheres across)
/// still fits a 360-wide phone panel.
const double _atomSize = 24;

/// PDF pages 13-14 (Session 5 LEARN, visual references V-01 and V-02):
/// "Animated chemical reaction" and "Labeled reactants and products".
///
/// The screen draws every substance as a ball-and-stick molecule cluster —
/// methane with a carbon in the middle and a hydrogen above, below, left and
/// right; two separate oxygen molecules for `2O₂`; a straight `O=C=O` for
/// carbon dioxide; two bent water clusters for `2H₂O`. Reactants sit in a blue
/// panel on the left, products in a green panel on the right, and the C / O / H
/// colour key sits underneath, exactly as the source prints it.
///
/// **Play Animation** runs the reactant-to-product morph and **Reset** restores
/// the before state. Both controls are on the source screen; nothing else is
/// added.
class MoleculeStageView extends StatefulWidget {
  final MoleculeReactionBlock block;

  const MoleculeStageView({super.key, required this.block});

  @override
  State<MoleculeStageView> createState() => _MoleculeStageViewState();
}

class _MoleculeStageViewState extends State<MoleculeStageView> {
  /// How long the reactant → product morph takes.
  static const Duration _morph = Duration(milliseconds: 900);

  bool _revealed = false;
  bool _running = false;
  Timer? _timer;

  Equation get _equation => widget.block.equation;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _play() {
    if (_running) return;
    _timer?.cancel();
    setState(() {
      _running = true;
      _revealed = false;
    });
    _timer = Timer(_morph, () {
      if (!mounted) return;
      setState(() {
        _running = false;
        _revealed = true;
      });
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final block = widget.block;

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
          EquationBanner(
            equation: _equation,
            coefficients: [
              for (final substance in _equation.reactants)
                substance.coefficient,
              for (final substance in _equation.products) substance.coefficient,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _SidePanel(
                  heading: 'Reactants',
                  accent: AppColors.primaryBlue,
                  substances: _equation.reactants,
                  nameAt: (i) => block.nameAt(i),
                  bright: !_revealed,
                ),
              ),
              _Arrow(running: _running),
              Expanded(
                child: _SidePanel(
                  heading: 'Products',
                  accent: AppColors.success,
                  substances: _equation.products,
                  nameAt: (i) => block.nameAt(_equation.reactants.length + i),
                  bright: _revealed,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _AtomKey(symbols: _keySymbols()),
          const SizedBox(height: AppSpacing.sm),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              _statusText,
              key: ValueKey('$_running-$_revealed'),
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PillButtonRow(
            actions: [
              PillAction(
                label: 'Play Animation',
                icon: Icons.play_arrow_rounded,
                color: AppColors.primaryBlue,
                onPressed: _running ? null : _play,
              ),
              PillAction(
                label: 'Reset',
                icon: Icons.refresh_rounded,
                color: AppColors.textSecondary,
                onPressed: _reset,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String get _statusText {
    if (_running) {
      return 'The old bonds break and the very same atoms join up again\u2026';
    }
    if (_revealed) {
      return 'The same atoms, rearranged into new molecules \u2014 nothing was '
          'created and nothing was destroyed.';
    }
    return 'Press Play Animation to turn the reactants into products.';
  }

  /// The C / O / H colour key, taken from the elements actually present in the
  /// equation. Heavy atoms first, hydrogen last, which is how the source orders
  /// its own key.
  List<String> _keySymbols() {
    final seen = MoleculeAtomKey.elementsOf(_equation);
    seen.sort((a, b) {
      if (a == 'H') return 1;
      if (b == 'H') return -1;
      return 0;
    });
    return seen;
  }
}

/// Reactants or Products: the heading chip, the molecule clusters and the label
/// the source prints under each of them.
class _SidePanel extends StatelessWidget {
  final String heading;
  final Color accent;
  final List<Substance> substances;
  final String Function(int index) nameAt;
  final bool bright;

  const _SidePanel({
    required this.heading,
    required this.accent,
    required this.substances,
    required this.nameAt,
    required this.bright,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: bright ? 1 : 0.92,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: bright ? 1 : 0.42,
        duration: const Duration(milliseconds: 450),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  heading,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.sm,
                children: [
                  for (var i = 0; i < substances.length; i++) ...[
                    if (i > 0)
                      Text(
                        '+',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.darkBlue,
                        ),
                      ),
                    _Substance(
                      substance: substances[i],
                      name: nameAt(i),
                      atomSize: _atomSize,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One substance: the molecule cluster with its formula and name underneath,
/// as in V-02 ("Methane (CH₄)", "Oxygen (2O₂)").
class _Substance extends StatelessWidget {
  final Substance substance;
  final String name;
  final double atomSize;

  const _Substance({
    required this.substance,
    required this.name,
    required this.atomSize,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MoleculeView(substance: substance, atomSize: atomSize),
        const SizedBox(height: 2),
        FittedBox(
          child: Text(
            prettyFormula(substance.toString()),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.darkBlue,
            ),
          ),
        ),
        if (name.isNotEmpty)
          FittedBox(child: Text('($name)', style: AppTypography.caption)),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  final bool running;

  const _Arrow({required this.running});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Icon(
        running ? Icons.auto_awesome_rounded : Icons.arrow_forward_rounded,
        color: running ? AppColors.accentYellow : AppColors.darkBlue,
        size: 26,
      ),
    );
  }
}

/// The element colour key printed under the source's molecule screen:
/// a coloured sphere followed by "Carbon (C)".
class _AtomKey extends StatelessWidget {
  final List<String> symbols;

  const _AtomKey({required this.symbols});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.darkBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: MoleculeAtomKey(symbols: symbols),
    );
  }
}
