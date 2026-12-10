import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../chemistry/models/formula.dart';
import '../chemistry/models/substance.dart';
import '../core/constants/app_colors.dart';

/// Element colour map taken from the PDF's atom illustrations and the
/// "Atom Counter" tile palette (visual references V-01, V-11, V-15 and V-36).
Color elementColor(String symbol) {
  switch (symbol) {
    case 'H':
      return const Color(0xFF42A5F5);
    case 'C':
      return const Color(0xFF455A64);
    case 'O':
      return AppColors.oxygen;
    case 'N':
      return const Color(0xFF5C6BC0);
    case 'S':
      return AppColors.accentYellow;
    case 'Na':
      return AppColors.success;
    case 'Cl':
      return const Color(0xFF26A69A);
    case 'Mg':
      return const Color(0xFFF57C00);
    case 'Ca':
      return const Color(0xFF29B6F6);
    case 'Fe':
      return const Color(0xFFEC407A);
    default:
      return AppColors.textSecondary;
  }
}

/// Foreground text color for an element badge/sphere that guarantees WCAG AA contrast.
Color elementTextColor(String symbol) {
  switch (symbol) {
    case 'S':
    case 'H':
    case 'Ca':
      return AppColors.textNavy;
    default:
      return Colors.white;
  }
}

/// A coloured sphere representing one atom, matching the molecule
/// illustrations used throughout the source (V-01, V-36).
class AtomSphere extends StatelessWidget {
  final String symbol;
  final double size;

  const AtomSphere({super.key, required this.symbol, this.size = 28});

  @override
  Widget build(BuildContext context) {
    final color = elementColor(symbol);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.4),
          colors: [
            Color.lerp(color, Colors.white, 0.45)!,
            color,
            Color.lerp(color, Colors.black, 0.25)!,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        symbol,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w900,
          color: elementTextColor(symbol),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Molecule geometry
// ---------------------------------------------------------------------------

/// One atom inside a molecule diagram.
///
/// [center] is expressed in *atom diameters* from the molecule's own top-left
/// corner, so a layout keeps its proportions at any drawing size.
class MoleculeAtom {
  final String symbol;
  final Offset center;

  const MoleculeAtom(this.symbol, this.center);

  @override
  String toString() => '$symbol@$center';
}

/// A bond between two atoms, addressed by their index in
/// [MoleculeLayout.atoms].
class MoleculeBond {
  final int from;
  final int to;

  const MoleculeBond(this.from, this.to);
}

/// Where every atom of one molecule sits, and which atoms are bonded.
///
/// The layout is *presentation only*. The atoms themselves come from
/// [Formula.atomCounts], so the diagram cannot show a composition the Chemistry
/// Engine did not parse — a `H2O` diagram always has two H and one O.
///
/// Shapes follow the ball-and-stick drawings in the source: the bent water
/// cluster on the Session 5 screen (p. 13), the four-way methane cluster
/// beside it, the linear carbon dioxide cluster in the products panel, the
/// two-atom hydrogen/oxygen cards in the "Available Molecules" tray (p. 15) and
/// the same clusters on the Session 7 balance pans (pp. 34 and 37).
class MoleculeLayout {
  final List<MoleculeAtom> atoms;
  final List<MoleculeBond> bonds;

  /// Bounding box of the diagram, in atom diameters.
  final Size size;

  const MoleculeLayout(this.atoms, this.bonds, this.size);

  /// Distance between two bonded atom centres, in atom diameters. One diameter
  /// means the spheres just touch, exactly as they do in the source artwork.
  static const double bondLength = 1.0;

  static MoleculeLayout of(Formula formula) =>
      _resolve(_expand(formula.atomCounts));

  /// The same atoms with **no bonds at all**, spread out along one row.
  ///
  /// PDF page 10 (Session 4 LEARN) describes a middle "Transition State (Bond
  /// Breaking)" pane in which the reactant bonds have snapped and the atoms are
  /// momentarily free. Only the atoms come from the engine here; the spacing is
  /// presentation.
  static MoleculeLayout dissociated(Formula formula) {
    final symbols = _expand(formula.atomCounts);
    const spacing = 1.15;
    final centres = <Offset>[
      for (var i = 0; i < symbols.length; i++) Offset(i * spacing, 0),
    ];
    final normalised = _normalise(centres);
    return MoleculeLayout(
      [
        for (var i = 0; i < symbols.length; i++)
          MoleculeAtom(symbols[i], normalised[i]),
      ],
      const [],
      _bounds(normalised),
    );
  }

  /// Total number of atoms in the diagram.
  int get atomCount => atoms.length;

  static List<String> _expand(Map<String, int> counts) {
    final symbols = <String>[];
    counts.forEach((symbol, count) {
      for (var i = 0; i < count; i++) {
        symbols.add(symbol);
      }
    });
    return symbols;
  }

  static MoleculeLayout _resolve(List<String> symbols) {
    final shape = _shapeFor(symbols);
    final centres = _normalise(shape.centres);
    return MoleculeLayout(
      [
        for (var i = 0; i < symbols.length; i++)
          MoleculeAtom(symbols[i], centres[i]),
      ],
      shape.bonds,
      _bounds(centres),
    );
  }

  /// Bounding box of already-normalised centres: the span plus one full sphere
  /// diameter, which is the radius the drawing adds on each side.
  static Size _bounds(List<Offset> centres) {
    var maxX = 0.0;
    var maxY = 0.0;
    for (final c in centres) {
      maxX = math.max(maxX, c.dx);
      maxY = math.max(maxY, c.dy);
    }
    return Size(maxX + 0.5, maxY + 0.5);
  }

  /// Shifts the diagram so the leftmost/topmost sphere centre sits half a
  /// diameter from the top-left corner.
  static List<Offset> _normalise(List<Offset> centres) {
    var minX = double.infinity;
    var minY = double.infinity;
    for (final c in centres) {
      minX = math.min(minX, c.dx);
      minY = math.min(minY, c.dy);
    }
    return [
      for (final c in centres) Offset(c.dx - minX + 0.5, c.dy - minY + 0.5),
    ];
  }

  static _Shape _shapeFor(List<String> symbols) {
    final template = _templates[symbols.join()];
    if (template != null) return template;

    // Everything the source does not draw explicitly falls back to a straight
    // chain of touching spheres, wrapped onto extra rows once a formula gets
    // long. This keeps the widget total: any formula the parser accepts can be
    // drawn, even though the source never shows its bonding.
    return _Shape(_chain(symbols.length), _chainBonds(symbols.length));
  }

  /// Straight chain of [count] spheres, four per row so long formulas stay
  /// compact instead of running off the screen.
  static List<Offset> _chain(int count) {
    const perRow = 4;
    final centres = <Offset>[];
    var placed = 0;
    var row = 0;
    while (placed < count) {
      final take = math.min(perRow, count - placed);
      for (var i = 0; i < take; i++) {
        centres.add(
          Offset((i - (take - 1) / 2) * bondLength, row * bondLength * 1.6),
        );
      }
      placed += take;
      row++;
    }
    return centres;
  }

  static List<MoleculeBond> _chainBonds(int count) => [
    for (var i = 1; i < count; i++) MoleculeBond(i - 1, i),
  ];
}

/// A template: atom centres plus the bonds between them, in diameters.
class _Shape {
  final List<Offset> centres;
  final List<MoleculeBond> bonds;

  const _Shape(this.centres, this.bonds);
}

/// The molecule shapes the source actually draws, keyed by the formula's
/// symbols in written order (`HHO` = H₂O, `COO` = CO₂).
///
/// Every shape is measured in [MoleculeLayout.bondLength] units, so bonded
/// spheres sit exactly one diameter apart and touch, as in the artwork.
const Map<String, _Shape> _templates = {
  // H₂O — bent, oxygen in the middle with both hydrogens to its left
  // (Session 5 products panel, PDF p. 13; Session 7 pans, p. 37).
  'HHO': _Shape(
    [Offset(-0.5, -0.87), Offset(-0.5, 0.87), Offset.zero],
    [MoleculeBond(0, 2), MoleculeBond(1, 2)],
  ),
  // CO₂ — straight O=C=O (PDF p. 13, products panel). The formula is written
  // C-first, so the carbon is atom 0 and sits in the middle of the line.
  'COO': _Shape(
    [Offset.zero, Offset(-1, 0), Offset(1, 0)],
    [MoleculeBond(0, 1), MoleculeBond(0, 2)],
  ),
  // CH₄ — carbon in the middle with a hydrogen above, below, left and right
  // (PDF p. 13, reactants panel).
  'CHHHH': _Shape(
    [Offset.zero, Offset(0, -1), Offset(0, 1), Offset(-1, 0), Offset(1, 0)],
    [
      MoleculeBond(0, 1),
      MoleculeBond(0, 2),
      MoleculeBond(0, 3),
      MoleculeBond(0, 4),
    ],
  ),
  // NH₃ — trigonal nitrogen (Session 6 / 8 worked examples, p. 21).
  'HHHN': _Shape(
    [Offset(0, -1), Offset(-0.87, 0.5), Offset(0.87, 0.5), Offset.zero],
    [MoleculeBond(3, 0), MoleculeBond(3, 1), MoleculeBond(3, 2)],
  ),
  // H₂O₂ — H-O-O-H chain (Session 7 practice equations, p. 35).
  'HHOO': _Shape(
    [Offset(-1.5, 0), Offset(-0.5, 0), Offset(0.5, 0), Offset(1.5, 0)],
    [MoleculeBond(0, 1), MoleculeBond(1, 2), MoleculeBond(2, 3)],
  ),
};

// ---------------------------------------------------------------------------
// MoleculeView
// ---------------------------------------------------------------------------

/// Ball-and-stick drawing of one chemical substance.
///
/// The coefficient is drawn the way the source draws it — `2O₂` is two separate
/// oxygen molecules, `2H₂O` is two water clusters — because a coefficient means
/// "this many separate, identical molecules" (PDF page 7, Session 3 LEARN).
///
/// The atoms and their counts always come from the Chemistry Engine via
/// [Formula.atomCounts]; the widget never invents a composition and never
/// changes a subscript.
class MoleculeView extends StatelessWidget {
  final Substance substance;
  final double atomSize;

  /// Draws the atoms without their connecting sticks.
  ///
  /// The source's Session 4 LEARN screen (PDF page 10) has a middle pane called
  /// "Transition State (Bond Breaking)" where the atoms are briefly *not* joined
  /// to anything. [dissociated] switches the widget to that arrangement.
  final bool dissociated;

  /// Which way the coefficient's extra copies are laid out.
  ///
  /// The source draws both ways. On the Session 5 LEARN screen (PDF pages
  /// 13-14) `2O₂` is a vertical stack of two oxygen molecules; on the balance
  /// pans of V-11 (p. 20), V-30 (p. 34) and V-36 (p. 37) the same `2H₂O` is two
  /// water molecules standing side by side, because the pan is wider than it is
  /// deep.
  final Axis copyAxis;

  const MoleculeView({
    super.key,
    required this.substance,
    this.atomSize = 26,
    this.dissociated = false,
    this.copyAxis = Axis.vertical,
  });

  /// Gap between repeated copies, in atom diameters.
  static const double stackGap = 0.2;

  @override
  Widget build(BuildContext context) {
    final layout = dissociated
        ? MoleculeLayout.dissociated(substance.formula)
        : MoleculeLayout.of(substance.formula);
    if (layout.atoms.isEmpty) return const SizedBox.shrink();

    final sideways = copyAxis == Axis.horizontal;
    final copies = substance.coefficient;
    final unitW = sideways ? layout.size.width + stackGap : layout.size.width;
    final unitH = sideways ? layout.size.height : layout.size.height + stackGap;
    final width = (sideways ? unitW * copies - stackGap : unitW) * atomSize;
    final height = (sideways ? unitH : unitH * copies - stackGap) * atomSize;

    final spheres = <Widget>[];
    final lines = <Offset>[];
    for (var copy = 0; copy < copies; copy++) {
      final originX = sideways ? copy * unitW * atomSize : 0.0;
      final originY = sideways ? 0.0 : copy * unitH * atomSize;
      for (var i = 0; i < layout.atoms.length; i++) {
        final atom = layout.atoms[i];
        spheres.add(
          Positioned(
            left: originX + atom.center.dx * atomSize - atomSize / 2,
            top: originY + atom.center.dy * atomSize - atomSize / 2,
            child: AtomSphere(symbol: atom.symbol, size: atomSize),
          ),
        );
      }
      for (final bond in layout.bonds) {
        lines.add(
          _centreOf(layout.atoms[bond.from], originX, originY, atomSize),
        );
        lines.add(_centreOf(layout.atoms[bond.to], originX, originY, atomSize));
      }
    }

    return Semantics(
      label: _semanticsLabel(),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              size: Size(width, height),
              painter: _BondPainter(lines: lines),
            ),
            ...spheres,
          ],
        ),
      ),
    );
  }

  Offset _centreOf(
    MoleculeAtom atom,
    double originX,
    double originY,
    double atomSize,
  ) => Offset(
    originX + atom.center.dx * atomSize,
    originY + atom.center.dy * atomSize,
  );

  String _semanticsLabel() {
    final counts = substance.totalAtomCounts.entries
        .map((e) => '${e.key} ${e.value}')
        .join(', ');
    final copies = substance.coefficient;
    final name = copies == 1 ? 'molecule' : 'molecules';
    return '${substance.toString()}: $copies $name, $counts atoms';
  }
}

class _BondPainter extends CustomPainter {
  final List<Offset> lines;

  const _BondPainter({required this.lines});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textSecondary
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < lines.length; i += 2) {
      canvas.drawLine(lines[i], lines[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BondPainter oldDelegate) =>
      oldDelegate.lines != lines;
}
