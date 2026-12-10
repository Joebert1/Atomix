import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';
import '../../../chemistry/validation/validator.dart';
import '../models/quiz_question.dart';

class QuizRepository {
  static Substance _s(String formula, int coeff) =>
      Substance(formula: FormulaParser.parse(formula), coefficient: coeff);

  static List<QuizQuestion> getQuestions() {
    return [
      _buildEquationQuestion(
        id: 1,
        category: 'BALANCING EQUATIONS',
        text: 'Which of these is a balanced equation?',
        equations: [
          Equation(
            reactants: [_s('H2', 1), _s('O2', 1)],
            products: [_s('H2O', 1)],
          ),
          Equation(
            reactants: [_s('H2', 2), _s('O2', 1)],
            products: [_s('H2O', 2)],
          ),
          Equation(
            reactants: [_s('H3', 1), _s('O2', 2)],
            products: [_s('H2O', 1)],
          ), // Not chemically valid usually but okay for distractors
          Equation(
            reactants: [_s('H2', 2), _s('O2', 2)],
            products: [_s('H2O', 1)],
          ),
        ],
        explanation:
            '2H2 + O2 → 2H2O has 4 Hydrogen atoms and 2 Oxygen atoms on both sides.',
      ),
      QuizQuestion(
        id: 2,
        category: 'VOCABULARY',
        text:
            'In a chemical equation, the substances on the left side of the arrow are called:',
        choices: ['Products', 'Reactants', 'Coefficients', 'Yields'],
        correctChoiceIndex: 1,
        explanation:
            'The starting substances in a chemical reaction are called reactants.',
      ),
      _buildEquationQuestion(
        id: 3,
        category: 'BALANCING EQUATIONS',
        text: 'Which of these correctly balances Na + Cl2 → NaCl?',
        equations: [
          Equation(
            reactants: [_s('Na', 1), _s('Cl2', 1)],
            products: [_s('NaCl', 1)],
          ),
          Equation(
            reactants: [_s('Na', 2), _s('Cl2', 1)],
            products: [_s('NaCl', 2)],
          ),
          Equation(
            reactants: [_s('Na', 1), _s('Cl2', 2)],
            products: [_s('NaCl', 2)],
          ),
          Equation(
            reactants: [_s('Na', 2), _s('Cl2', 2)],
            products: [_s('NaCl', 4)],
          ),
        ],
        explanation:
            '2Na + Cl2 → 2NaCl balances the sodium and chlorine atoms.',
      ),
      QuizQuestion(
        id: 4,
        category: 'COUNTING ATOMS',
        text: 'How many total oxygen atoms are in 3CO2?',
        choices: ['2', '3', '5', '6'],
        correctChoiceIndex: 3,
        explanation: '3 molecules of CO2 each have 2 oxygen atoms. 3 × 2 = 6.',
      ),
      QuizQuestion(
        id: 5,
        category: 'CONSERVATION OF MASS',
        text:
            'The Law of Conservation of Mass states that in a chemical reaction:',
        choices: [
          'Mass can be created but not destroyed.',
          'Mass is neither created nor destroyed.',
          'Reactants always weigh less than products.',
          'Atoms can change into different elements.',
        ],
        correctChoiceIndex: 1,
        explanation:
            'Mass is neither created nor destroyed, which is why equations must be balanced.',
      ),
      QuizQuestion(
        id: 6,
        category: 'SUBSCRIPTS VS COEFFICIENTS',
        text: 'When balancing a chemical equation, you can only change the:',
        choices: [
          'Subscripts',
          'Coefficients',
          'Element symbols',
          'Chemical formulas',
        ],
        correctChoiceIndex: 1,
        explanation:
            'Changing subscripts changes the substance itself. Only coefficients can be changed to balance the equation.',
      ),
      _buildEquationQuestion(
        id: 7,
        category: 'BALANCING EQUATIONS',
        text: 'Which equation correctly shows the formation of ammonia (NH3)?',
        equations: [
          Equation(
            reactants: [_s('N2', 1), _s('H2', 3)],
            products: [_s('NH3', 2)],
          ),
          Equation(
            reactants: [_s('N2', 2), _s('H2', 3)],
            products: [_s('NH3', 2)],
          ),
          Equation(
            reactants: [_s('N2', 1), _s('H2', 1)],
            products: [_s('NH3', 2)],
          ),
          Equation(
            reactants: [_s('N2', 2), _s('H2', 6)],
            products: [_s('NH3', 3)],
          ),
        ],
        explanation:
            'N2 + 3H2 → 2NH3 balances the 2 nitrogen atoms and 6 hydrogen atoms.',
      ),
      QuizQuestion(
        id: 8,
        category: 'COUNTING ATOMS',
        text:
            'In the formula 2Fe2O3, how many total iron (Fe) atoms are there?',
        choices: ['2', '3', '4', '6'],
        correctChoiceIndex: 2,
        explanation:
            'The coefficient 2 multiplies the subscript 2 for Fe. 2 × 2 = 4 iron atoms.',
      ),
      _buildEquationQuestion(
        id: 9,
        category: 'BALANCING EQUATIONS',
        text: 'Which is the balanced form of Mg + O2 → MgO?',
        equations: [
          Equation(
            reactants: [_s('Mg', 1), _s('O2', 1)],
            products: [_s('MgO', 1)],
          ),
          Equation(
            reactants: [_s('Mg', 1), _s('O2', 2)],
            products: [_s('MgO', 2)],
          ),
          Equation(
            reactants: [_s('Mg', 2), _s('O2', 1)],
            products: [_s('MgO', 2)],
          ),
          Equation(
            reactants: [_s('Mg', 2), _s('O2', 2)],
            products: [_s('MgO', 4)],
          ),
        ],
        explanation: '2Mg + O2 → 2MgO balances the magnesium and oxygen atoms.',
      ),
      QuizQuestion(
        id: 10,
        category: 'CHEMISTRY BASICS',
        text:
            'A number written slightly below and to the right of an element symbol is a:',
        choices: ['Coefficient', 'Superscript', 'Subscript', 'Charge'],
        correctChoiceIndex: 2,
        explanation:
            'A subscript indicates the number of atoms of that element in the molecule.',
      ),
    ];
  }

  static QuizQuestion _buildEquationQuestion({
    required int id,
    required String category,
    required String text,
    required List<Equation> equations,
    required String explanation,
  }) {
    // Use Chemistry Engine to find the correct one
    int correctIndex = -1;
    for (int i = 0; i < equations.length; i++) {
      if (EquationValidator.validate(equations[i]).isBalanced) {
        if (correctIndex != -1) {
          throw Exception('Multiple balanced equations found in question $id');
        }
        correctIndex = i;
      }
    }

    if (correctIndex == -1) {
      throw Exception('No balanced equations found in question $id');
    }

    return QuizQuestion(
      id: id,
      category: category,
      text: text,
      choices: equations.map((e) => e.toString()).toList(),
      correctChoiceIndex: correctIndex,
      explanation: explanation,
    );
  }
}
