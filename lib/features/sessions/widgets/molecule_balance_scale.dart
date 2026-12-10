import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../chemistry/models/equation.dart';
import '../../../../chemistry/models/substance.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../widgets/balance_scale.dart';
import '../../../../widgets/molecule_view.dart';
import '../../periodic_table/data/periodic_table_repository.dart';
import '../utils/chemistry_text.dart';

/// One substance standing on a balance pan, with the atom-count caption the
/// source prints under its cluster.
class MoleculePanItem {
  final Substance substance;
  final String caption;

  const MoleculePanItem(this.substance, {this.caption = ''});

  /// `"2H₂O (4 H atoms + 2 O atoms)"` — the caption style of V-11 (page 20)
  /// and V-36 (page 37). Counts come from the engine, in formula order, which
  /// is how both references order them.
  factory MoleculePanItem.counted(
    Substance substance,
    Map<String, int> counts,
  ) {
    final detail = counts.entries
        .map((e) => '${e.value} ${e.key} atom${e.value == 1 ? '' : 's'}')
        .join(' + ');
    return MoleculePanItem(
      substance,
      caption: '${prettyFormula(substance.toString())} ($detail)',
    );
  }
}

/// A balance scale whose pans actually carry the molecules they weigh.
///
/// PDF references V-30 (page 34, Session 7 LEARN), V-36 (page 37, Session 7
/// SIMULATE) and V-11 (page 20, Session 6 LEARN) all draw ball-and-stick
/// clusters **sitting on the pans**, over a level or tilted beam. The tilt is
/// driven by the same [leftWeight] / [rightWeight] ratio [BalanceScale] uses, so
/// the clusters stay on the pans as the scale tips.
class MoleculeBalanceScale extends StatelessWidget {
  final List<MoleculePanItem> left;
  final List<MoleculePanItem> right;
  final double leftWeight;
  final double rightWeight;
  final double atomSize;
  final double height;

  const MoleculeBalanceScale({
    super.key,
    required this.left,
    required this.right,
    required this.leftWeight,
    required this.rightWeight,
    this.atomSize = 20,
    this.height = 220,
  });

  /// The same ratio → tilt rule `BalanceScale` animates with.
  double get _tilt =>
      leftWeight == rightWeight ? 0.0 : (leftWeight > rightWeight ? -0.2 : 0.2);

  /// Geometry copied from [ScalePainter] so the clusters land on the pans
  /// rather than beside them.
  static const double _pivotLift = 20;
  static const double _panDrop = 80;
  static const double _panHalfHeight = 9;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: _tilt),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, angle, _) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final pivot = Offset(width / 2, height / 2 - _pivotLift);
          final beamWidth = math.min(width * 0.7, 300.0);
          final half = beamWidth / 2;
          final drop = half * math.sin(angle);
          final horizontal = half * math.cos(angle);

          // Pan centres, taken straight from ScalePainter.
          final leftPan = Offset(pivot.dx - horizontal, pivot.dy - drop);
          final rightPan = Offset(pivot.dx + horizontal, pivot.dy + drop);

          // Each pan gets half the beam to work in, so the two clusters can
          // never collide, and the box is clamped to the widget so a cluster
          // can never run off the side of the screen.
          final budget = math.min(half, width / 2);

          // Clear band between the beam and a pan's surface. Keeping a cluster
          // inside it is what stops a tall substance such as 2H2O from being
          // drawn straight through the beam.
          final band = _surface(leftPan) - pivot.dy;
          final maxHeight = math.max(_minClusterHeight, band);

          return SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: ScalePainter(tiltAngle: angle)),
                ),
                _pan(
                  left,
                  leftPan.dx,
                  budget,
                  width,
                  _surface(leftPan),
                  maxHeight,
                ),
                _pan(
                  right,
                  rightPan.dx,
                  budget,
                  width,
                  _surface(rightPan),
                  maxHeight,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The y of a pan's upper surface: chain drop below the beam, less half the
  /// pan's own height.
  double _surface(Offset panCentre) => panCentre.dy + _panDrop - _panHalfHeight;

  /// Floor for the beam-to-pan band, so a very shallow scale still shows a
  /// readable molecule instead of collapsing it to nothing.
  static const double _minClusterHeight = 44;

  Widget _pan(
    List<MoleculePanItem> items,
    double centreX,
    double budget,
    double width,
    double surfaceY,
    double maxHeight,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();
    final left = (centreX - budget / 2)
        .clamp(0.0, math.max(0.0, width - budget))
        .toDouble();
    return Positioned(
      left: left,
      width: budget,
      bottom: math.max(0.0, height - surfaceY),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomCenter,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                MoleculeView(
                  substance: items[i].substance,
                  atomSize: atomSize,
                  // The balance-pan references (V-11, V-30, V-36) stand a
                  // coefficient's extra molecules side by side, not stacked.
                  copyAxis: Axis.horizontal,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The per-substance atom captions the source prints beside the pan contents
/// ("2H₂ (4 H atoms)", "2H₂O (4 H atoms + 2 O atoms)" in V-11 and V-36).
///
/// They sit under the scale rather than inside the pan cluster: the pan box is
/// scaled to fit between the beam and the bowl, so a caption placed there would
/// be shrunk along with the molecules and become unreadable at phone widths.
class MoleculePanCaptions extends StatelessWidget {
  final List<MoleculePanItem> left;
  final List<MoleculePanItem> right;

  const MoleculePanCaptions({
    super.key,
    required this.left,
    required this.right,
  });

  @override
  Widget build(BuildContext context) {
    final all = [...left, ...right];
    if (!all.any((item) => item.caption.isNotEmpty)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: 4,
        children: [
          for (final item in all)
            if (item.caption.isNotEmpty)
              Text(
                item.caption,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkBlue,
                ),
              ),
        ],
      ),
    );
  }
}

/// The element colour key the source prints beside its molecule screens: a
/// coloured sphere followed by the element's name.
class MoleculeAtomKey extends StatelessWidget {
  final List<String> symbols;
  final String Function(String symbol)? describe;
  final double atomSize;

  const MoleculeAtomKey({
    super.key,
    required this.symbols,
    this.describe,
    this.atomSize = 16,
  });

  /// Elements in the order the equation first mentions them, which is how the
  /// source orders its own key (V-11 lists H before O for `2H₂ + O₂ → 2H₂O`).
  static List<String> elementsOf(Equation equation) {
    final seen = <String>[];
    for (final substance in [...equation.reactants, ...equation.products]) {
      substance.formula.atomCounts.forEach((symbol, _) {
        if (!seen.contains(symbol)) seen.add(symbol);
      });
    }
    return seen;
  }

  @override
  Widget build(BuildContext context) {
    final repository = PeriodicTableRepository();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: 6,
      children: [
        for (final symbol in symbols)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AtomSphere(symbol: symbol, size: atomSize),
              const SizedBox(width: 4),
              // Flexible so a narrow panel (the Session 6 `Key` box shares
              // its row with the atom-count summary) wraps the description
              // instead of overflowing.
              Flexible(
                child: Text(
                  describe?.call(symbol) ??
                      '${repository.getBySymbol(symbol)?.name ?? symbol} '
                          '($symbol)',
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
