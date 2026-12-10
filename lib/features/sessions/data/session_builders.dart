import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';
import '../models/session_content.dart';

/// Shared constructors for authoring session content.
///
/// Every helper routes through the Chemistry Engine, so lesson data is
/// validated the moment it is built rather than being trusted at runtime.

Substance s(String formula, [int coefficient = 1]) =>
    Substance(formula: FormulaParser.parse(formula), coefficient: coefficient);

Equation eq({
  required List<String> reactants,
  required List<String> products,
  List<int>? reactantCoefficients,
  List<int>? productCoefficients,
}) {
  assert(
    reactantCoefficients == null ||
        reactantCoefficients.length == reactants.length,
    'reactantCoefficients length must match reactants',
  );
  assert(
    productCoefficients == null ||
        productCoefficients.length == products.length,
    'productCoefficients length must match products',
  );
  return Equation(
    reactants: [
      for (var i = 0; i < reactants.length; i++)
        s(reactants[i], reactantCoefficients?[i] ?? 1),
    ],
    products: [
      for (var i = 0; i < products.length; i++)
        s(products[i], productCoefficients?[i] ?? 1),
    ],
  );
}

SessionQuestion q({
  required String id,
  required String prompt,
  required List<String> choices,
  required String answer,
  String? explanation,
  String? correctFeedback,
  String? incorrectFeedback,
  String? difficulty,
}) {
  final index = choices.indexWhere(
    (c) => c.trim().toLowerCase() == answer.trim().toLowerCase(),
  );
  if (index < 0) {
    throw ArgumentError(
      'Question "$id": answer "$answer" is not one of $choices',
    );
  }
  return SessionQuestion(
    id: id,
    prompt: prompt,
    choices: choices,
    correctIndex: index,
    explanation: explanation ?? 'The correct answer is $answer.',
    correctFeedback: correctFeedback,
    incorrectFeedback: incorrectFeedback,
    difficulty: difficulty,
  );
}

BalanceChallenge balance({
  required String id,
  required String title,
  required Equation equation,
  List<String> hints = const [],
  String correctFeedback = '',
  String incorrectFeedback = '',
}) => BalanceChallenge(
  id: id,
  title: title,
  equation: equation,
  hints: hints,
  correctFeedback: correctFeedback,
  incorrectFeedback: incorrectFeedback,
);

ScoreRules rules({
  required int pointsPerItem,
  required int maxScore,
  List<MasteryBand> bands = const [],
}) =>
    ScoreRules(pointsPerItem: pointsPerItem, maxScore: maxScore, bands: bands);

/// The four progressive hints the source gives for balancing (Session 6).
const List<String> standardBalanceHints = [
  'Count the atoms of each element on both sides.',
  'Look for the element whose number of atoms is different.',
  'Adjust the coefficient in front of the chemical formula.',
  'Remember: never change the subscripts in a chemical formula.',
];

const String subscriptsLockedNotice =
    'Change the coefficients (the numbers in front). '
    'The subscripts are fixed because they define the substance.';
