import '../../../chemistry/balancing/balancer.dart';
import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';
import '../../../chemistry/validation/validator.dart';
import '../utils/chemistry_text.dart';

// ---------------------------------------------------------------------------
// Lesson content blocks (LEARN / EXPLORE prose + worked examples)
// ---------------------------------------------------------------------------

/// A single renderable piece of lesson content.
///
/// The concrete type decides how the UI presents it, so lesson authoring stays
/// free of any presentation concerns.
sealed class LessonBlock {
  const LessonBlock();
}

class HeadingBlock extends LessonBlock {
  final String text;
  const HeadingBlock(this.text);
}

class ParagraphBlock extends LessonBlock {
  final String text;
  const ParagraphBlock(this.text);
}

/// A highlighted tip, rule or definition box.
class CalloutBlock extends LessonBlock {
  final String title;
  final String text;
  final CalloutTone tone;

  const CalloutBlock({
    required this.title,
    required this.text,
    this.tone = CalloutTone.info,
  });
}

enum CalloutTone { info, success, warning, danger }

class BulletsBlock extends LessonBlock {
  final List<String> items;
  const BulletsBlock(this.items);
}

/// A chemical formula. Atom counts are always derived from the Chemistry
/// Engine via [Substance.totalAtomCounts] rather than written by hand.
class FormulaBlock extends LessonBlock {
  final Substance substance;
  final String caption;
  const FormulaBlock(this.substance, {this.caption = ''});
}

/// The same formula, presented as an element-by-element atom inventory.
class AtomBreakdownBlock extends LessonBlock {
  final Substance substance;
  final String caption;
  const AtomBreakdownBlock(this.substance, {this.caption = ''});
}

class ExampleBlock extends LessonBlock {
  final String title;
  final String formula;
  final String note;
  const ExampleBlock({
    required this.title,
    required this.formula,
    this.note = '',
  });
}

/// Interactive compound expander block (Session 2 & Session 3 EXPLORE, PDF pp. 5 & 8).
///
/// Lets students select complex compounds (CaCO₃, Al₂(SO₄)₃, H₂SO₄), inspect
/// formulas, unpack parenthesized groups, and verify exact atom counts.
class CompoundExpandBlock extends LessonBlock {
  final String initialCompound;
  const CompoundExpandBlock({this.initialCompound = 'Al2(SO4)3'});
}

/// Interactive capitalization rules block (Session 1 LEARN, PDF p. 1).
///
/// Demonstrates Berzelius capitalization rules using comparisons:
/// Na (Sodium) vs NA (Invalid notation), Co (Cobalt) vs CO (Carbon Monoxide).
class CapitalizationComparisonBlock extends LessonBlock {
  const CapitalizationComparisonBlock();
}

/// Interactive 3D atomic model and element information viewer (Session 1 LEARN, PDF p. 1).
///
/// Features a split-screen / responsive layout:
/// - Left panel: Interactive atomic structure viewer with electron shells, nucleus,
///   interactive rotation (drag to rotate) and zoom tools.
/// - Right panel: Element information card detailing Berzelius notation rules,
///   atomic numbers, isotopic mass headers, and Latin historical origins.
/// - Element selector strip for required PDF callouts: Na, Cl, O, H, Fe.
class AtomicStructureBlock extends LessonBlock {
  const AtomicStructureBlock();
}

/// Interactive subscript vs coefficient comparison block (Session 3 LEARN, PDF p. 7).
///
/// Contrasts H₂O (1 water molecule) vs H₂O₂ (hydrogen peroxide) vs 2H₂O (2 water molecules).
class SubscriptVsCoefficientBlock extends LessonBlock {
  const SubscriptVsCoefficientBlock();
}

/// The source's "Animated chemical reaction" / "Labeled reactants and
/// products" screen (PDF pages 13-14, Session 5 LEARN): a ball-and-stick
/// molecule drawing of every substance, split into a Reactants panel and a
/// Products panel, with the Play Animation and Reset controls.
///
/// [names] carries the label the source prints under each cluster — for
/// `CH₄ + 2O₂ → CO₂ + 2H₂O` it reads Methane, Oxygen, Carbon Dioxide, Water,
/// reactants first. It is presentation text only; no atom count comes from it.
class MoleculeReactionBlock extends LessonBlock {
  final Equation equation;
  final List<String> names;

  MoleculeReactionBlock(this.equation, {List<String> names = const []})
    : names = List.unmodifiable(names) {
    final substances = equation.reactants.length + equation.products.length;
    if (this.names.isNotEmpty && this.names.length != substances) {
      throw ArgumentError(
        'MoleculeReactionBlock needs one name per substance: '
        '${this.names.length} names for $substances substances',
      );
    }
  }

  String nameAt(int index) => index < names.length ? names[index] : '';
}

/// Which of the source's two conservation-scale screens a
/// [BalanceScaleStageBlock] is reproducing. The two references are different
/// screens, so each keeps its own furniture rather than sharing one layout.
enum ConservationScaleStyle {
  /// V-30, PDF page 34 — Session 7 LEARN. Reactants / Products chips above the
  /// pans, a formula label under each side of the beam, and the closing line
  /// "Same number of atoms on both sides!".
  session7Learn,

  /// V-11, PDF page 20 — Session 6 LEARN. Each cluster carries its own atom
  /// count ("2 H₂ (4 H atoms)"), a `Key` panel names the element colours, an
  /// "Atom Count" summary states the totals, and a green BALANCED! pill closes
  /// the screen.
  session6Learn,
}

/// A balance scale whose pans carry the actual molecules, as the source draws
/// it in V-30 (PDF page 34, Session 7 LEARN) and V-11 (PDF page 20, Session 6
/// LEARN).
class BalanceScaleStageBlock extends LessonBlock {
  final Equation equation;
  final ConservationScaleStyle style;

  /// The line under the scale. V-30 prints "Same number of atoms on both
  /// sides!".
  final String caption;

  BalanceScaleStageBlock(
    this.equation, {
    this.style = ConservationScaleStyle.session7Learn,
    this.caption = '',
  });
}

/// The three-pane reaction player the source writes out for Session 4 LEARN
/// (PDF page 10): "Reactants (Before)", "Transition State (Bond Breaking)" and
/// "Products (After)", driven by play / pause / rewind / scrub / slow-motion
/// transport controls.
///
/// There is no screenshot for this screen, so only what the page's text states
/// is modelled: the three panes, the full equation, and the transport.
class ReactionTransitionBlock extends LessonBlock {
  final Equation equation;

  /// The sound/beat annotation the page pairs with the transport controls.
  final List<String> notes;

  const ReactionTransitionBlock(this.equation, {this.notes = const []});
}

/// A two-column reference table, e.g. the source's "Unbalanced / Balanced"
/// equation table (PDF page 25) and the colour-coded examples (PDF page 34).
class ReferenceTableBlock extends LessonBlock {
  final String leftHeader;
  final String rightHeader;
  final List<ReferenceRow> rows;
  final String? footnote;

  const ReferenceTableBlock({
    required this.leftHeader,
    required this.rightHeader,
    required this.rows,
    this.footnote,
  });
}

class ReferenceRow {
  final String? label;
  final String left;
  final String right;
  const ReferenceRow({this.label, required this.left, required this.right});
}

class QuestionsBlock extends LessonBlock {
  final List<String> questions;
  const QuestionsBlock(this.questions);
}

// ---------------------------------------------------------------------------
// Multiple choice
// ---------------------------------------------------------------------------

/// A multiple-choice item with a verified answer key.
///
/// Constructing a question validates that the key actually points at one of the
/// supplied choices and that the choices are not duplicated, so a mistyped key
/// fails loudly at app start-up instead of silently grading a student wrong.
class SessionQuestion {
  final String id;
  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final String explanation;

  /// Sessions 10 LEARN/EXPLORE print explicit feedback strings; earlier
  /// sessions only print an explanation.
  final String? correctFeedback;
  final String? incorrectFeedback;
  final String? difficulty;

  SessionQuestion({
    required this.id,
    required this.prompt,
    required List<String> choices,
    required this.correctIndex,
    required this.explanation,
    this.correctFeedback,
    this.incorrectFeedback,
    this.difficulty,
  }) : choices = List.unmodifiable(choices) {
    if (choices.length < 2) {
      throw ArgumentError('Question "$id" needs at least 2 choices');
    }
    if (correctIndex < 0 || correctIndex >= choices.length) {
      throw ArgumentError(
        'Question "$id": correctIndex $correctIndex is out of range '
        'for ${choices.length} choices',
      );
    }
    final unique = choices.map((c) => c.trim().toLowerCase()).toSet();
    if (unique.length != choices.length) {
      throw ArgumentError('Question "$id" has duplicate choices');
    }
  }

  String get correctChoice => choices[correctIndex];

  static String letterFor(int index) => String.fromCharCode(65 + index);
}

/// Scoring / mastery rules attached to a graded activity.
class ScoreRules {
  final int pointsPerItem;
  final int maxScore;

  /// Ordered high-to-low mastery bands.
  final List<MasteryBand> bands;

  const ScoreRules({
    required this.pointsPerItem,
    required this.maxScore,
    this.bands = const [],
  });

  /// How many scorable items the activity contains.
  ///
  /// Every rule set in the curriculum is authored as "n items, each worth
  /// [pointsPerItem]" — the source always states the per-item award and the
  /// maximum together (for example 5 points per item, maximum 25 for the
  /// Session 8 and 9 Knowledge Checks on PDF pages 42 and 49). Recovering the
  /// item count from that relation lets the results panel report a truthful
  /// "incorrect" tally without every activity having to persist its own
  /// counters, which the source never requires.
  int get itemCount => pointsPerItem <= 0 ? 0 : maxScore ~/ pointsPerItem;

  MasteryBand bandFor(int score) {
    for (final band in bands) {
      if (score >= band.minScore) return band;
    }
    return bands.isEmpty ? const MasteryBand('Complete', 0, '') : bands.last;
  }
}

class MasteryBand {
  final String label;
  final int minScore;
  final String badge;
  const MasteryBand(this.label, this.minScore, this.badge);
}

// ---------------------------------------------------------------------------
// Balancing (coefficient-only — subscripts are never editable)
// ---------------------------------------------------------------------------

/// A coefficient-balancing challenge.
///
/// The equation is stored in its unbalanced starting state. Correctness is
/// decided by [EquationValidator] against whatever coefficients the student
/// has dialled in — there is no stored "correct answer" that could drift out of
/// sync with the Chemistry Engine.
class BalanceChallenge {
  final String id;
  final String title;
  final Equation equation;
  final List<String> hints;
  final String correctFeedback;
  final String incorrectFeedback;

  BalanceChallenge({
    required this.id,
    required this.title,
    required this.equation,
    List<String> hints = const [],
    this.correctFeedback = '',
    this.incorrectFeedback = '',
  }) : hints = List.unmodifiable(hints) {
    // The equation must actually be solvable, otherwise the activity can never
    // be completed.
    final result = EquationBalancer.balance(equation);
    if (!result.success) {
      throw ArgumentError(
        'Balance challenge "$id" (${equation.toString()}) cannot be balanced: '
        '${result.errorMessage}',
      );
    }
  }

  /// The lowest whole-number ratio the engine produces, for reference text.
  List<int> get solutionCoefficients {
    final balanced = EquationBalancer.balance(equation).balancedEquation!;
    return [
      ...balanced.reactants.map((s) => s.coefficient),
      ...balanced.products.map((s) => s.coefficient),
    ];
  }

  String get solutionText =>
      EquationBalancer.balance(equation).balancedEquation!.toString();

  bool isBalanced(Equation candidate) =>
      EquationValidator.validate(candidate).isBalanced;
}

// ---------------------------------------------------------------------------
// Classification activities
// ---------------------------------------------------------------------------

enum ClassificationMode {
  /// "BALANCED" or "NOT BALANCED" — the answer is engine-derived.
  balanced,

  /// "REACTANT" or "PRODUCT" — answer stored explicitly.
  role,
}

/// Determine whether an equation is balanced or not.
class BalanceClassItem {
  final String id;
  final Equation equation;
  final String hint;
  final String explanation;

  BalanceClassItem({
    required this.id,
    required this.equation,
    this.hint = '',
    required this.explanation,
  }) {
    // Reject "trick" items that have no atoms to compare.
    if (EquationValidator.validate(equation).comparisons.isEmpty) {
      throw ArgumentError('Classification item "$id" compares no elements');
    }
  }

  /// Engine-derived ground truth — never written by hand.
  bool get isBalanced => EquationValidator.validate(equation).isBalanced;
}

/// Decide whether a highlighted substance is a reactant or a product.
class RoleClassItem {
  final String id;
  final Equation equation;
  final String symbol;
  final bool isProduct;
  final String explanation;

  const RoleClassItem({
    required this.id,
    required this.equation,
    required this.symbol,
    required this.isProduct,
    required this.explanation,
  });
}

// ---------------------------------------------------------------------------
// Atom counting
// ---------------------------------------------------------------------------

/// "How many [element] atoms are in [formula]?" — answer comes from the engine.
class AtomCountQuestion {
  final String id;
  final Substance substance;
  final String symbol;
  final String elementName;
  final List<String> choices;
  final String explanation;

  AtomCountQuestion({
    required this.id,
    required this.substance,
    required this.symbol,
    required this.elementName,
    required List<String> choices,
    required this.explanation,
  }) : choices = List.unmodifiable(choices) {
    final actual = correctCount;
    final matches = choices.where((c) => c.trim() == '$actual').length;
    if (matches != 1) {
      throw ArgumentError(
        'Atom count "$id": correct answer $actual must appear exactly once in '
        '$choices',
      );
    }
  }

  int get correctCount => substance.totalAtomCounts[symbol] ?? 0;

  int get correctIndex =>
      choices.indexWhere((c) => c.trim() == '$correctCount');
}

/// A true/false claim about an atom count, e.g. "H₂SO₄ has 3 Oxygen atoms".
/// The truth value is derived, never stored.
class AtomCountClaim {
  final String id;
  final Substance substance;
  final String symbol;
  final int claimedCount;
  final String elementName;

  const AtomCountClaim({
    required this.id,
    required this.substance,
    required this.symbol,
    required this.claimedCount,
    required this.elementName,
  });

  int get actualCount => substance.totalAtomCounts[symbol] ?? 0;

  bool get isTrue => actualCount == claimedCount;

  String get statement =>
      '${prettyFormula(substance.toString())} has $claimedCount '
      '$elementName atom${claimedCount == 1 ? '' : 's'}';

  String get explanation {
    final actual = actualCount;
    if (isTrue) {
      return 'Correct! $prettyFormula counts give $actual $elementName '
          'atom${actual == 1 ? '' : 's'}.';
    }
    final word = claimedCount > actual ? 'more' : 'fewer';
    return 'Not quite! $prettyFormula actually contains $actual '
        '$elementName atom${actual == 1 ? '' : 's'} — that is '
        '${(claimedCount - actual).abs()} $word than you claimed.';
  }
}

// ---------------------------------------------------------------------------
// Session 1 specific
// ---------------------------------------------------------------------------

/// An element summary used for browsing, matching and atom building.
class SymbolFact {
  final String symbol;
  final String name;
  final int atomicNumber;
  final String category;
  final int massNumber;
  final int protons;
  final int neutrons;
  final int electrons;
  final String? originName;
  final String? originNote;

  const SymbolFact({
    required this.symbol,
    required this.name,
    required this.atomicNumber,
    required this.category,
    required this.massNumber,
    required this.protons,
    required this.neutrons,
    required this.electrons,
    this.originName,
    this.originNote,
  }) : assert(symbol.length == 1 || symbol.length == 2, 'Bad symbol $symbol');

  bool get isSingleLetter => symbol.length == 1;

  /// Latin-derived symbols are spelled differently from their English names.
  bool get hasLatinOrigin => originName != null && originName != name;
}

class MatchPair {
  final String left;
  final String right;
  const MatchPair(this.left, this.right);
}

// ---------------------------------------------------------------------------
// Session 3 specific — FORMULA CONSTRUCTION (not equation balancing)
// ---------------------------------------------------------------------------

/// Build a formula that contains exactly [targetAtomCount] atoms of one element
/// by choosing a coefficient and a subscript.
///
/// This is deliberately a *formula construction* task: it is the only place in
/// the curriculum where a student adjusts a subscript. It is never used to
/// balance a chemical equation.
class FormulaBuildChallenge {
  final String id;
  final String symbol;
  final String elementName;
  final int targetAtomCount;
  final String question;
  final String explanation;

  /// The subscript of the unit the student is asked to build from, e.g. 2 for
  /// "O2 units". A build is only accepted when it keeps that unit, so
  /// 6 x O2 is right for 12 oxygen atoms but 4 x O3 is not.
  final int expectedSubscript;
  final int maxSubscript;
  final int maxCoefficient;

  const FormulaBuildChallenge({
    required this.id,
    required this.symbol,
    required this.elementName,
    required this.targetAtomCount,
    required this.question,
    required this.explanation,
    this.expectedSubscript = 2,
    this.maxSubscript = 12,
    this.maxCoefficient = 12,
  });

  /// Builds the real [Substance] the student has described, so the result is
  /// verified by the Chemistry Engine rather than by a hand-written formula.
  Substance build(int coefficient, int subscript) => Substance(
    formula: FormulaParser.parse('$symbol$subscript'),
    coefficient: coefficient,
  );

  /// True when the total matches *and* the student kept the intended unit.
  bool isCorrect(int coefficient, int subscript) =>
      subscript == expectedSubscript &&
      build(coefficient, subscript).totalAtomCounts[symbol] == targetAtomCount;

  /// True when the atom total is right but the subscript drifted away from the
  /// unit the question asked for (e.g. 4 x O3 instead of 6 x O2).
  bool usedWrongUnit(int coefficient, int subscript) =>
      subscript != expectedSubscript &&
      build(coefficient, subscript).totalAtomCounts[symbol] == targetAtomCount;
}

// ---------------------------------------------------------------------------
// Session 4 specific
// ---------------------------------------------------------------------------

/// Break the reactant bonds and rebuild the given products from the same atoms.
///
/// Used by the SIMULATE rearrangement bench and the PLAY "Reaction Master"
/// puzzle. Correctness is conservation plus the exact product formulas.
class RearrangeChallenge {
  final String id;
  final String title;
  final Equation equation;
  final String hint;

  RearrangeChallenge({
    required this.id,
    required this.title,
    required this.equation,
    this.hint = '',
  }) {
    final left = EquationValidator.countSide(equation.reactants);
    final right = EquationValidator.countSide(equation.products);
    if (!_sameAtoms(left, right)) {
      throw ArgumentError(
        'Rearrange challenge "$id" is not atom-conserving:\n'
        '  reactants $left\n  products  $right',
      );
    }
  }

  static bool _sameAtoms(Map<String, int> a, Map<String, int> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  List<String> get reactantFormulas =>
      equation.reactants.map((s) => prettyFormula(s.toString())).toList();

  List<String> get productFormulas =>
      equation.products.map((s) => prettyFormula(s.toString())).toList();

  int get totalReactantAtoms => _total(equation.reactants);
  int get totalProductAtoms => _total(equation.products);

  static int _total(List<Substance> side) => side
      .expand((s) => s.totalAtomCounts.values)
      .fold<int>(0, (sum, v) => sum + v);
}
