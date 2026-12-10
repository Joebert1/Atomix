import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';
import '../models/practice_question.dart';

class PracticeRepository {
  static List<PracticeQuestion> getQuestionsForDifficulty(
    Difficulty difficulty,
  ) {
    switch (difficulty) {
      case Difficulty.easy:
        return _easyQuestions;
      case Difficulty.medium:
        return _mediumQuestions;
      case Difficulty.hard:
        return _hardQuestions;
    }
  }

  static Substance _s(String formula) =>
      Substance(formula: FormulaParser.parse(formula));

  static final List<PracticeQuestion> _easyQuestions = [
    PracticeQuestion(
      id: 1,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('H2'), _s('O2')],
        products: [_s('H2O')],
      ),
      hints: [
        'Count the oxygen atoms on both sides.',
        'Try changing the coefficient of H2O to balance oxygen.',
        'Now check if hydrogen is balanced.',
      ],
    ),
    PracticeQuestion(
      id: 2,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('N2'), _s('H2')],
        products: [_s('NH3')],
      ),
      hints: [
        'Nitrogen has 2 atoms on the left, but only 1 on the right.',
        'What coefficient for NH3 gives 2 nitrogen atoms?',
        'Now balance the hydrogen atoms.',
      ],
    ),
    PracticeQuestion(
      id: 3,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('Na'), _s('Cl2')],
        products: [_s('NaCl')],
      ),
      hints: ['Check the chlorine atoms.', 'Increase the NaCl coefficient.'],
    ),
    PracticeQuestion(
      id: 4,
      difficulty: Difficulty.easy,
      equation: Equation(reactants: [_s('C'), _s('O2')], products: [_s('CO')]),
      hints: ['Oxygen is unbalanced.', 'Increase CO.'],
    ),
    PracticeQuestion(
      id: 5,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('Mg'), _s('O2')],
        products: [_s('MgO')],
      ),
      hints: ['Check oxygen.', 'Increase MgO.'],
    ),
    PracticeQuestion(
      id: 6,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('P4'), _s('O2')],
        products: [_s('P2O5')],
      ),
      hints: ['Look at phosphorus first.', 'Then balance oxygen.'],
    ),
    PracticeQuestion(
      id: 7,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('Fe'), _s('O2')],
        products: [_s('Fe2O3')],
      ),
      hints: ['Try balancing oxygen using a common multiple of 2 and 3.'],
    ),
    PracticeQuestion(
      id: 8,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('Al'), _s('Cl2')],
        products: [_s('AlCl3')],
      ),
      hints: ['Use the least common multiple for chlorine.'],
    ),
    PracticeQuestion(
      id: 9,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('K'), _s('H2O')],
        products: [_s('KOH'), _s('H2')],
      ),
      hints: ['Look at hydrogen.', 'Increase KOH.'],
    ),
    PracticeQuestion(
      id: 10,
      difficulty: Difficulty.easy,
      equation: Equation(
        reactants: [_s('Zn'), _s('HCl')],
        products: [_s('ZnCl2'), _s('H2')],
      ),
      hints: ['Check hydrogen and chlorine on both sides.'],
    ),
  ];

  static final List<PracticeQuestion> _mediumQuestions = [
    // Provide a basic set of medium questions, mirroring easy for now for simplicity of demo
    ..._easyQuestions.map(
      (q) => PracticeQuestion(
        id: q.id + 10,
        difficulty: Difficulty.medium,
        equation: q.equation,
        hints: q.hints,
      ),
    ),
  ];

  static final List<PracticeQuestion> _hardQuestions = [
    // Provide a basic set of hard questions
    ..._easyQuestions.map(
      (q) => PracticeQuestion(
        id: q.id + 20,
        difficulty: Difficulty.hard,
        equation: q.equation,
        hints: q.hints,
      ),
    ),
  ];
}
