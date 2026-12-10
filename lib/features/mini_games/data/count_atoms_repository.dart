import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';

class CountAtomsQuestion {
  final int id;
  final Substance substance;
  final String targetElement;
  final List<int> choices;
  final int correctChoiceIndex;
  final String explanation;

  CountAtomsQuestion({
    required this.id,
    required this.substance,
    required this.targetElement,
    required this.choices,
    required this.correctChoiceIndex,
    required this.explanation,
  });
}

class CountAtomsRepository {
  static Substance _s(String f, int c) =>
      Substance(formula: FormulaParser.parse(f), coefficient: c);

  static List<CountAtomsQuestion> getQuestions() {
    return [
      _buildQuestion(
        id: 1,
        substance: _s('H2O', 2),
        targetElement: 'Hydrogen',
        targetSymbol: 'H',
        choices: [2, 3, 4, 6],
        explanation:
            'The coefficient 2 multiplies the subscript 2 for Hydrogen (2 × 2 = 4).',
      ),
      _buildQuestion(
        id: 2,
        substance: _s('CO2', 3),
        targetElement: 'Oxygen',
        targetSymbol: 'O',
        choices: [2, 3, 5, 6],
        explanation:
            'The coefficient 3 multiplies the subscript 2 for Oxygen (3 × 2 = 6).',
      ),
      _buildQuestion(
        id: 3,
        substance: _s('NaCl', 4),
        targetElement: 'Sodium',
        targetSymbol: 'Na',
        choices: [1, 2, 4, 8],
        explanation:
            'The coefficient 4 multiplies the implied subscript 1 for Sodium (4 × 1 = 4).',
      ),
      _buildQuestion(
        id: 4,
        substance: _s('Fe2O3', 2),
        targetElement: 'Iron',
        targetSymbol: 'Fe',
        choices: [2, 4, 6, 8],
        explanation:
            'The coefficient 2 multiplies the subscript 2 for Iron (2 × 2 = 4).',
      ),
      _buildQuestion(
        id: 5,
        substance: _s('NH3', 5),
        targetElement: 'Hydrogen',
        targetSymbol: 'H',
        choices: [3, 5, 8, 15],
        explanation:
            'The coefficient 5 multiplies the subscript 3 for Hydrogen (5 × 3 = 15).',
      ),
    ];
  }

  static CountAtomsQuestion _buildQuestion({
    required int id,
    required Substance substance,
    required String targetElement,
    required String targetSymbol,
    required List<int> choices,
    required String explanation,
  }) {
    // Engine validation
    final actualCount = substance.totalAtomCounts[targetSymbol] ?? 0;
    final correctChoiceIndex = choices.indexOf(actualCount);
    if (correctChoiceIndex == -1) {
      throw Exception(
        'Correct answer $actualCount not in choices for question $id',
      );
    }
    return CountAtomsQuestion(
      id: id,
      substance: substance,
      targetElement: targetElement,
      choices: choices,
      correctChoiceIndex: correctChoiceIndex,
      explanation: explanation,
    );
  }
}
