import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';
import '../models/activity_payloads.dart';
import '../models/session_content.dart';
import '../models/tpi_session.dart';
import 'session_builders.dart';

const String _competency =
    'Explain the rearrangement of atoms and apply the law of conservation in '
    'balancing chemical equations.';

final TpiSession session8 = TpiSession(
  number: 8,
  id: 'session_8',
  title: 'Balancing Simple Equations',
  subtitle: 'Two elements, one product',
  competency: _competency,
  objectives: const [
    'At the end of the session, students will be able to count atoms, '
        'identify balanced and unbalanced chemical equations, distinguish '
        'coefficients from subscripts, and balance simple chemical equations '
        'by adjusting coefficients without changing subscripts.',
  ],
  completionBadge: 'Simple Equation Starter',
  masteryBands: const [
    MasteryBand('Perfect Score', 25, 'Simple Equation Starter'),
    MasteryBand('Getting There', 15, ''),
    MasteryBand('Practice Needed', 0, ''),
  ],
  sourcePages: 'PDF pages 41-46',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'Four Cards to Start',
      instruction:
          'Tap each card to reveal its definition, example and illustration.',
      sourcePages: 'PDF pages 41-42',
      payload: RevealCardsPayload(
        _s8Cards,
        showAtomCountEquation: _waterUnbalanced,
        knowledgeCheck: _s8KnowledgeCheckPayload(),
      ),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Atom Detective',
      instruction:
          'Count the atoms on both sides, then choose BALANCED or NOT '
          'BALANCED.',
      sourcePages: 'PDF pages 42-43',
      payload: ClassifyPayload.balanced(
        balanceItems: _s8Classification,
        rules: rules(
          pointsPerItem: 5,
          maxScore: 25,
          bands: const [
            MasteryBand('Perfect Score', 25, 'Simple Equation Starter'),
            MasteryBand('Getting There', 15, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
      ),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Live Balancing Lab',
      instruction:
          'Adjust the coefficients and press Check Answer. Subscripts cannot '
          'be changed — doing so would change the substance.',
      sourcePages: 'PDF pages 43-44',
      payload: BalanceSimPayload(_s8Challenges),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Quick-Balance Challenge',
      instruction:
          'Five questions answered against a progress timer. Each correct '
          'answer earns 5 points.',
      sourcePages: 'PDF pages 44-46',
      payload: QuizPayload(
        _s8Quiz,
        rules(
          pointsPerItem: 5,
          maxScore: 25,
          bands: const [
            MasteryBand('Perfect Score', 25, 'Simple Equation Starter'),
            MasteryBand('Getting There', 15, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
        secondsPerQuestion: 30,
      ),
    ),
  ],
);

final TpiSession session9 = TpiSession(
  number: 9,
  id: 'session_9',
  title: 'Balancing Complex Equations',
  subtitle: 'More elements, more careful counting',
  competency: _competency,
  objectives: const [
    'At the end of the session, students will be able to balance more '
        'complex chemical equations by counting atoms, identifying unequal '
        'atom counts, and adjusting coefficients without changing chemical '
        'formulas or subscripts.',
  ],
  completionBadge: 'Complex Equation Expert',
  masteryBands: const [
    MasteryBand('Complex Equation Expert', 45, 'Complex Equation Expert'),
    MasteryBand('Skilled Balancer', 35, ''),
    MasteryBand('Developing Balancer', 25, ''),
    MasteryBand('Practice Needed', 0, ''),
  ],
  sourcePages: 'PDF pages 47-54',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'Four Steps to Balance',
      instruction:
          'Tap Next Step to follow the balancing process one stage at a time.',
      sourcePages: 'PDF pages 47-49',
      payload: GuidedBalancePayload(
        equation: _feEquation,
        verification: 'Fe = 4 on both sides.   O = 6 on both sides.',
        steps: [
          GuidedStep(
            'Start by counting. Reactants: Fe = 1, O = 2. Products: Fe = 2, '
                'O = 3. Two elements are unbalanced.',
            [1, 1, 1],
            'Nothing is balanced yet, so every coefficient starts at 1.',
          ),
          GuidedStep(
            'Fix the products first: place 2 before Fe\u2082O\u2083. That '
                'gives 4 iron atoms and 6 oxygen atoms.',
            [1, 1, 2],
            'Iron is now over-supplied, so the left side must catch up.',
          ),
          GuidedStep(
            'Place 4 before Fe to balance iron.',
            [4, 1, 2],
            'Fe is 4 on both sides now. Only oxygen remains.',
          ),
          GuidedStep(
            'Place 3 before O\u2082 to balance oxygen.',
            [4, 3, 2],
            'O is 2 \u00D7 3 = 6 on the left and 3 \u00D7 2 = 6 on the '
                'right. The scale is level.',
          ),
        ],
        knowledgeCheck: _s9KnowledgeCheckPayload(),
      ),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Imbalance Scanner',
      instruction:
          'Select an element in the equation to compare its atom counts on '
          'both sides.',
      sourcePages: 'PDF pages 49-50',
      payload: ClassifyPayload.balanced(
        balanceItems: _s9Classification,
        rules: rules(
          pointsPerItem: 5,
          maxScore: 25,
          bands: const [
            MasteryBand('Perfect Score', 25, 'Complex Equation Expert'),
            MasteryBand('Getting There', 15, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
      ),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Live Coefficient Controller',
      instruction:
          'Increase or decrease coefficients with the plus and minus buttons. '
          'Subscripts remain unchanged throughout.',
      sourcePages: 'PDF pages 50-51',
      payload: BalanceSimPayload(_s9Challenges),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Master Challenge Scoreboard',
      instruction:
          'Ten questions worth 5 points each. The scoreboard updates after '
          'every answer.',
      sourcePages: 'PDF pages 51-54',
      payload: QuizPayload(
        _s9Quiz,
        rules(
          pointsPerItem: 5,
          maxScore: 50,
          bands: const [
            MasteryBand(
              'Complex Equation Expert',
              45,
              'Complex Equation '
                  'Expert',
            ),
            MasteryBand('Skilled Balancer', 35, ''),
            MasteryBand('Developing Balancer', 25, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
      ),
    ),
  ],
);

final TpiSession session10 = TpiSession(
  number: 10,
  id: 'session_10',
  title: 'Mastery Challenge',
  subtitle: 'Atom Guardian Final Arena',
  competency: _competency,
  objectives: const [
    'At the end of the session, students will be able to independently apply '
        'their knowledge of atoms, the Law of Conservation of Mass, and '
        'balancing chemical equations by completing the mastery challenges.',
  ],
  completionBadge: 'Master Balancer',
  masteryBands: const [
    MasteryBand('Master Balancer', 90, 'Master Balancer'),
    MasteryBand('Skilled Balancer', 70, 'Skilled Balancer'),
    MasteryBand('Developing Balancer', 50, 'Developing Balancer'),
    MasteryBand('Practice Needed', 0, ''),
  ],
  sourcePages: 'PDF pages 55-63',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'Chemistry Power-Up',
      instruction:
          'Review the essential concepts from Sessions 1 to 9. Each card '
          'holds one question.',
      sourcePages: 'PDF pages 55-56',
      payload: QuizPayload(
        _s10PowerUp,
        rules(
          pointsPerItem: 5,
          maxScore: 20,
          bands: const [
            MasteryBand('Power-Up Complete', 20, ''),
            MasteryBand('Getting There', 10, ''),
            MasteryBand('Review Again', 0, ''),
          ],
        ),
        variant: QuizVariant.powerUpCards,
      ),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Atom Detective Cases',
      instruction:
          'Investigate each equation, count the atoms and find the '
          'mistake.',
      sourcePages: 'PDF pages 57-58',
      payload: QuizPayload(
        _s10Cases,
        rules(
          pointsPerItem: 5,
          maxScore: 20,
          bands: const [
            MasteryBand('Cases Closed', 20, ''),
            MasteryBand('Getting There', 10, ''),
            MasteryBand('Review Again', 0, ''),
          ],
        ),
        variant: QuizVariant.caseCards,
      ),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Virtual Lab',
      instruction:
          'Balance each equation using the coefficient boxes. Press Check and '
          'the atom counters update automatically.',
      sourcePages: 'PDF pages 58-59',
      payload: BalanceSimPayload(_s10Challenges),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Atom Guardian: Final Arena',
      instruction:
          'Defeat the Atom Guardian across three rounds. Ten questions, ten '
          'points each. Hints do not award points.',
      sourcePages: 'PDF pages 60-63',
      payload: QuizPayload(
        _s10Arena,
        rules(
          pointsPerItem: 10,
          maxScore: 100,
          bands: const [
            MasteryBand('Master Balancer', 90, 'Master Balancer'),
            MasteryBand('Skilled Balancer', 70, 'Skilled Balancer'),
            MasteryBand('Developing Balancer', 50, 'Developing Balancer'),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
        variant: QuizVariant.arenaRounds,
        roundTitles: const [
          'Round 1 \u2014 Atom Detective',
          'Round 2 \u2014 Balance Blitz',
          'Round 3 \u2014 Atom Guardian: Final Boss',
        ],
      ),
    ),
  ],
);

// --- Session 8 data --------------------------------------------------------

/// The unbalanced equation Session 8 highlights in red behind its Show Atom
/// Count button.
final Equation _waterUnbalanced = eq(
  reactants: const ['H2', 'O2'],
  products: const ['H2O'],
);

List<RevealCard> _s8Cards = [
  const RevealCard(
    title: 'Reactants',
    definition: 'Substances present before a chemical reaction.',
    exampleFormula: 'H\u2082 + O\u2082',
    exampleCaption: 'Written on the LEFT of the arrow.',
  ),
  const RevealCard(
    title: 'Products',
    definition: 'Substances formed after a chemical reaction.',
    exampleFormula: 'H\u2082O',
    exampleCaption: 'Written on the RIGHT of the arrow.',
  ),
  const RevealCard(
    title: 'Coefficients and Subscripts',
    definition:
        'Coefficients indicate the number of molecules or formula units, '
        'while subscripts indicate the number of atoms within a chemical '
        'formula.',
    exampleFormula: '2H\u2082O',
    exampleCaption:
        'Coefficient 2 in front, subscript 2 on the H. Only the subscript '
        'is editable when building a formula.',
  ),
  const RevealCard(
    title: 'Law of Conservation of Mass',
    definition:
        'Atoms are rearranged during a chemical reaction, so the number of '
        'atoms of each element must be equal on both sides of a balanced '
        'equation.',
    exampleFormula: '2H\u2082 + O\u2082 \u2192 2H\u2082O',
    exampleCaption: 'H 4 = 4 and O 2 = 2.',
  ),
];

List<BalanceClassItem> _s8Classification = [
  BalanceClassItem(
    id: 's8-c1',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    hint: 'Count the atoms of each element on both sides.',
    explanation:
        'H is 2 on both sides, but O is 2 on the left and 1 on the '
        'right.',
  ),
  BalanceClassItem(
    id: 's8-c2',
    equation: eq(
      reactants: const ['H2', 'O2'],
      products: const ['H2O'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint: 'Remember the coefficient multiplies every atom in the formula.',
    explanation: 'H is 4 and O is 2 on both sides.',
  ),
  BalanceClassItem(
    id: 's8-c3',
    equation: eq(
      reactants: const ['N2', 'H2'],
      products: const ['NH3'],
      reactantCoefficients: const [1, 3],
      productCoefficients: const [2],
    ),
    hint: 'Compare nitrogen first, then hydrogen.',
    explanation: 'N is 2 and H is 6 on both sides.',
  ),
  BalanceClassItem(
    id: 's8-c4',
    equation: eq(
      reactants: const ['Na', 'Cl2'],
      products: const ['NaCl'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint: 'Look at chlorine first.',
    explanation: 'Na is 2 and Cl is 2 on both sides.',
  ),
  BalanceClassItem(
    id: 's8-c5',
    equation: eq(reactants: const ['C', 'O2'], products: const ['CO2']),
    hint: 'Count the oxygen atoms.',
    explanation: 'C is 1 and O is 2 on both sides.',
  ),
];

List<BalanceChallenge> _s8Challenges = [
  balance(
    id: 's8-b1',
    title: 'Challenge 1: Formation of Water',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    hints: standardBalanceHints,
    correctFeedback: 'Both sides now contain 4 hydrogen and 2 oxygen atoms.',
  ),
  balance(
    id: 's8-b2',
    title: 'Challenge 2: Formation of Sodium Chloride',
    equation: eq(reactants: const ['Na', 'Cl2'], products: const ['NaCl']),
    hints: standardBalanceHints,
    correctFeedback: 'Both sides now contain 2 sodium and 2 chlorine atoms.',
  ),
  balance(
    id: 's8-b3',
    title: 'Challenge 3: Formation of Iron(III) Oxide',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
    hints: standardBalanceHints,
    correctFeedback: 'Both sides now contain 4 iron and 6 oxygen atoms.',
  ),
];

List<SessionQuestion> _s8Quiz = [
  q(
    id: 's8-q1',
    prompt: 'Why do we balance chemical equations?',
    choices: const [
      'To change substances',
      'To make the number of atoms of each element equal on both sides',
      'To remove reactants',
      'To change subscripts',
    ],
    answer: 'To make the number of atoms of each element equal on both sides',
    explanation:
        'Balancing conserves the atoms of each element, so mass is '
        'conserved.',
  ),
  q(
    id: 's8-q2',
    prompt: 'Which coefficients balance H\u2082 + O\u2082 \u2192 H\u2082O?',
    choices: const ['1, 1, 1', '2, 1, 2', '1, 2, 1', '2, 2, 1'],
    answer: '2, 1, 2',
    explanation: '2H\u2082 + O\u2082 \u2192 2H\u2082O gives 4 H and 2 O.',
  ),
  q(
    id: 's8-q3',
    prompt: 'Which equation is already balanced?',
    choices: const [
      'H\u2082 + O\u2082 \u2192 H\u2082O',
      'N\u2082 + H\u2082 \u2192 NH\u2083',
      '2Na + Cl\u2082 \u2192 2NaCl',
      'Fe + O\u2082 \u2192 Fe\u2082O\u2083',
    ],
    answer: '2Na + Cl\u2082 \u2192 2NaCl',
    explanation: 'Na is 2 and Cl is 2 on both sides.',
  ),
  q(
    id: 's8-q4',
    prompt: 'How many oxygen atoms are in 2CO\u2082?',
    choices: const ['1', '2', '4', '6'],
    answer: '4',
    explanation: '2 \u00D7 2 = 4 oxygen atoms.',
  ),
  q(
    id: 's8-q5',
    prompt:
        'Which part should be changed when balancing a chemical '
        'equation?',
    choices: const [
      'Subscripts',
      'Chemical symbols',
      'Coefficients',
      'Element identities',
    ],
    answer: 'Coefficients',
    explanation: 'Only coefficients may change when balancing an equation.',
  ),
];

// --- Session 9 data --------------------------------------------------------

final Equation _feEquation = Equation(
  reactants: [
    Substance(formula: FormulaParser.parse('Fe')),
    Substance(formula: FormulaParser.parse('O2')),
  ],
  products: [Substance(formula: FormulaParser.parse('Fe2O3'))],
);

List<BalanceClassItem> _s9Classification = [
  BalanceClassItem(
    id: 's9-c1',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
    hint: 'Count one element at a time.',
    explanation: 'Fe is 1 \u2192 2 and O is 2 \u2192 3.',
  ),
  BalanceClassItem(
    id: 's9-c2',
    equation: eq(reactants: const ['Al', 'O2'], products: const ['Al2O3']),
    hint: 'Aluminium appears twice in the product.',
    explanation: 'Al is 1 \u2192 2 and O is 2 \u2192 3.',
  ),
  BalanceClassItem(
    id: 's9-c3',
    equation: eq(reactants: const ['KClO3'], products: const ['KCl', 'O2']),
    hint: 'Oxygen is the only element that is not already equal.',
    explanation:
        'K and Cl are 1 on both sides; O is 3 on the left and 2 on '
        'the right.',
  ),
  BalanceClassItem(
    id: 's9-c4',
    equation: eq(
      reactants: const ['Na', 'H2O'],
      products: const ['NaOH', 'H2'],
    ),
    hint: 'Hydrogen is the element that differs.',
    explanation:
        'Na is 1 and O is 1 on both sides, but H is 2 on the left and 3 on '
        'the right.',
  ),
  BalanceClassItem(
    id: 's9-c5',
    equation: eq(
      reactants: const ['C3H8', 'O2'],
      products: const ['CO2', 'H2O'],
    ),
    hint: 'Check carbon, then hydrogen, then oxygen.',
    explanation:
        'C is 3 \u2192 1, H is 8 \u2192 2 and O is 2 \u2192 3 — all three '
        'elements are unbalanced.',
  ),
];

List<BalanceChallenge> _s9Challenges = [
  balance(
    id: 's9-b1',
    title: 'Challenge 1: Iron and Oxygen',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
    hints: [
      ...standardBalanceHints,
      'Balance iron first: 2 Fe\u2082O\u2083 needs 4 Fe, so use coefficient 4.',
    ],
    correctFeedback: 'Both sides contain 4 iron atoms and 6 oxygen atoms.',
  ),
  balance(
    id: 's9-b2',
    title: 'Challenge 2: Potassium Chlorate Decomposition',
    equation: eq(reactants: const ['KClO3'], products: const ['KCl', 'O2']),
    hints: [
      ...standardBalanceHints,
      'Oxygen is 3 on the left, so the O\u2082 coefficient must make it '
          'even and match.',
    ],
    correctFeedback:
        'Potassium, chlorine and oxygen are all equal on both sides.',
  ),
  balance(
    id: 's9-b3',
    title: 'Challenge 3: Propane Combustion',
    equation: eq(
      reactants: const ['C3H8', 'O2'],
      products: const ['CO2', 'H2O'],
    ),
    hints: [
      ...standardBalanceHints,
      'Balance carbon first, hydrogen second, and oxygen last.',
    ],
    correctFeedback:
        'Both sides contain 3 carbon, 8 hydrogen and 10 oxygen atoms.',
  ),
];

List<SessionQuestion> _s9Quiz = [
  q(
    id: 's9-q1',
    prompt: 'Which coefficients balance Al + O\u2082 \u2192 Al\u2082O\u2083?',
    choices: const ['2, 1, 1', '4, 3, 2', '1, 3, 2', '2, 3, 1'],
    answer: '4, 3, 2',
    explanation: '4Al + 3O\u2082 \u2192 2Al\u2082O\u2083 gives 4 Al and 6 O.',
  ),
  q(
    id: 's9-q2',
    prompt: 'Which coefficients balance KClO\u2083 \u2192 KCl + O\u2082?',
    choices: const ['1, 1, 1', '2, 2, 3', '3, 2, 1', '1, 2, 3'],
    answer: '2, 2, 3',
    explanation: '2KClO\u2083 \u2192 2KCl + 3O\u2082 gives 2 K, 2 Cl and 6 O.',
  ),
  q(
    id: 's9-q3',
    prompt: 'Which coefficients balance Na + H\u2082O \u2192 NaOH + H\u2082?',
    choices: const ['1, 1, 1, 1', '2, 2, 2, 1', '2, 1, 2, 2', '1, 2, 1, 2'],
    answer: '2, 2, 2, 1',
    explanation:
        '2Na + 2H\u2082O \u2192 2NaOH + H\u2082 gives 2 Na, 4 H and 2 O.',
  ),
  q(
    id: 's9-q4',
    prompt:
        'Which coefficients balance '
        'C\u2083H\u2088 + O\u2082 \u2192 CO\u2082 + H\u2082O?',
    choices: const ['1, 3, 3, 4', '1, 5, 3, 4', '2, 5, 3, 4', '1, 4, 3, 2'],
    answer: '1, 5, 3, 4',
    explanation:
        'C\u2083H\u2088 + 5O\u2082 \u2192 3CO\u2082 + 4H\u2082O gives 3 C, '
        '8 H and 10 O.',
  ),
  q(
    id: 's9-q5',
    prompt: 'How many oxygen atoms are in 3O\u2082?',
    choices: const ['2', '3', '5', '6'],
    answer: '6',
    explanation: '3 \u00D7 2 = 6 oxygen atoms.',
  ),
  q(
    id: 's9-q6',
    prompt:
        'Why should subscripts not be changed when balancing '
        'equations?',
    choices: const [
      'They are unnecessary.',
      'They define the chemical formula, and changing them changes the '
          'substance.',
      'They always equal the coefficients.',
      'They determine reaction speed.',
    ],
    answer:
        'They define the chemical formula, and changing them changes the '
        'substance.',
    explanation:
        'The subscript is part of the identity of the substance, so it must '
        'stay fixed.',
  ),
  q(
    id: 's9-q7',
    prompt: 'What should students do first when balancing an equation?',
    choices: const [
      'Change every subscript.',
      'Count the atoms on both sides.',
      'Remove the products.',
      'Make all coefficients equal to 2.',
    ],
    answer: 'Count the atoms on both sides.',
    explanation: 'You cannot fix an imbalance you have not located yet.',
  ),
  q(
    id: 's9-q8',
    prompt:
        'What does the Law of Conservation of Mass require in a '
        'balanced equation?',
    choices: const [
      'The same number of molecules on both sides.',
      'The same number of atoms of each element on both sides.',
      'Equal coefficients for every substance.',
      'Identical reactants and products.',
    ],
    answer: 'The same number of atoms of each element on both sides.',
    explanation:
        'Conservation is counted in atoms of each element, not in whole '
        'molecules.',
  ),
  q(
    id: 's9-q9',
    prompt: 'How can students verify that an equation is balanced?',
    choices: const [
      'Check that every coefficient is 1.',
      'Check that both sides contain identical substances.',
      'Count the atoms of every element on both sides.',
      'Make the equation shorter.',
    ],
    answer: 'Count the atoms of every element on both sides.',
    explanation: 'Recount every element to confirm that both sides match.',
  ),
  q(
    id: 's9-q10',
    prompt: 'Which equation is correctly balanced?',
    choices: const [
      'Fe + O\u2082 \u2192 Fe\u2082O\u2083',
      '2KClO\u2083 \u2192 2KCl + 3O\u2082',
      'H\u2082 + O\u2082 \u2192 H\u2082O',
      'Al + O\u2082 \u2192 Al\u2082O\u2083',
    ],
    answer: '2KClO\u2083 \u2192 2KCl + 3O\u2082',
    explanation:
        'It is the only option with the same number of K, Cl and O atoms on '
        'both sides.',
  ),
];

// --- Session 10 data -------------------------------------------------------

List<SessionQuestion> _s10PowerUp = [
  q(
    id: 's10-l1',
    prompt: 'What does Na represent?',
    choices: const ['Nitrogen', 'Sodium', 'Neon'],
    answer: 'Sodium',
    explanation: 'Na is the chemical symbol for sodium.',
    correctFeedback: 'Correct! Na is the chemical symbol for sodium.',
    incorrectFeedback: 'Not quite! Na represents sodium. Nitrogen is N.',
  ),
  q(
    id: 's10-l2',
    prompt: 'How many oxygen atoms are in 3CO\u2082?',
    choices: const ['2', '3', '6'],
    answer: '6',
    explanation: '3 \u00D7 2 = 6 oxygen atoms.',
    correctFeedback:
        'Great job! Each CO\u2082 contains two oxygen atoms, and 3 \u00D7 2 '
        '= 6.',
    incorrectFeedback:
        'Remember to multiply the coefficient by the subscript: '
        '3 \u00D7 2 = 6.',
  ),
  q(
    id: 's10-l3',
    prompt: 'What should be changed to balance a chemical equation?',
    choices: const ['Subscripts', 'Coefficients', 'Chemical symbols'],
    answer: 'Coefficients',
    explanation:
        'Coefficients change the number of molecules without changing the '
        'formula.',
    correctFeedback:
        'Correct! Coefficients change the number of molecules without '
        'changing their formulas.',
    incorrectFeedback:
        'Try again! Changing subscripts changes the substance. Adjust '
        'coefficients instead.',
  ),
  q(
    id: 's10-l4',
    prompt: 'What does the Law of Conservation of Mass state?',
    choices: const [
      'Atoms disappear during reactions.',
      'Matter is not created or destroyed during a chemical reaction.',
      'Products always contain more atoms.',
    ],
    answer: 'Matter is not created or destroyed during a chemical reaction.',
    explanation: 'Atoms are only rearranged.',
    correctFeedback:
        'Exactly! Atoms are rearranged, so the total mass is conserved.',
    incorrectFeedback:
        'Remember: atoms are rearranged, not created or destroyed.',
  ),
];

List<SessionQuestion> _s10Cases = [
  q(
    id: 's10-e1',
    prompt:
        'In H\u2082 + O\u2082 \u2192 H\u2082O, which element is unbalanced?',
    choices: const ['Hydrogen', 'Oxygen'],
    answer: 'Oxygen',
    explanation: 'O is 2 on the left and 1 on the right.',
    correctFeedback:
        'Correct! There are two oxygen atoms on the left but only one on the '
        'right.',
    incorrectFeedback:
        'Count each element on both sides. Hydrogen is equal, but oxygen is '
        'not.',
  ),
  q(
    id: 's10-e2',
    prompt: 'Is N\u2082 + 3H\u2082 \u2192 2NH\u2083 balanced?',
    choices: const ['Yes', 'No'],
    answer: 'Yes',
    explanation: 'N is 2 and H is 6 on both sides.',
    correctFeedback:
        'Correct! Both sides contain two nitrogen atoms and six hydrogen '
        'atoms.',
    incorrectFeedback: 'Check both elements: N = 2 and H = 6 on each side.',
  ),
  q(
    id: 's10-e3',
    prompt:
        'How many hydrogen atoms are on each side of '
        '2H\u2082 + O\u2082 \u2192 2H\u2082O?',
    choices: const ['2', '4', '6'],
    answer: '4',
    explanation: '2 \u00D7 2 = 4 hydrogen atoms on each side.',
    correctFeedback:
        'Correct! The coefficient 2 multiplies H\u2082, giving four hydrogen '
        'atoms.',
    incorrectFeedback:
        'Multiply the coefficient by the subscript: 2 \u00D7 2 = 4.',
  ),
  q(
    id: 's10-e4',
    prompt: 'What is wrong with H\u2082 + O\u2082 \u2192 H\u2082O?',
    choices: const [
      'Hydrogen is missing.',
      'Oxygen atoms are unequal.',
      'There are no reactants.',
    ],
    answer: 'Oxygen atoms are unequal.',
    explanation: 'O is 2 on the left and 1 on the right.',
    correctFeedback:
        'Correct! The oxygen count is 2 on the left and 1 on the right.',
    incorrectFeedback:
        'Compare the atom counts: hydrogen is equal, but oxygen is not.',
  ),
];

List<BalanceChallenge> _s10Challenges = [
  balance(
    id: 's10-b1',
    title: 'Balance H\u2082 + O\u2082 \u2192 H\u2082O',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    hints: standardBalanceHints,
    correctFeedback:
        'Excellent! Both sides have four hydrogen atoms and two oxygen '
        'atoms.',
    incorrectFeedback:
        'Start with oxygen. Place 2 before H\u2082O, then adjust H\u2082 to '
        'balance hydrogen.',
  ),
  balance(
    id: 's10-b2',
    title: 'Balance Fe + O\u2082 \u2192 Fe\u2082O\u2083',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
    hints: standardBalanceHints,
    correctFeedback:
        'Well done! Both sides contain four iron atoms and six oxygen atoms.',
    incorrectFeedback:
        'Balance oxygen using 3O\u2082 and 2Fe\u2082O\u2083, then balance iron '
        'with 4Fe.',
  ),
  balance(
    id: 's10-b3',
    title: 'Balance N\u2082 + H\u2082 \u2192 NH\u2083',
    equation: eq(reactants: const ['N2', 'H2'], products: const ['NH3']),
    hints: standardBalanceHints,
    correctFeedback:
        'Correct! Both sides contain two nitrogen atoms and six hydrogen '
        'atoms.',
    incorrectFeedback:
        'Place 2 before NH\u2083 to balance nitrogen, then place 3 before '
        'H\u2082.',
  ),
  // NOTE (CV-01): the source printed "N2 + 3H2 -> 2NH3" as the answer to
  // "Balance KClO3 -> KCl + O2" — a copy-paste error, and it made Challenge 4
  // a duplicate of Challenge 5. Per the approved correction this challenge is
  // Al + O2 -> Al2O3, which Session 9 already teaches, so the two sessions stay
  // consistent.
  balance(
    id: 's10-b4',
    title: 'Balance Al + O\u2082 \u2192 Al\u2082O\u2083',
    equation: eq(reactants: const ['Al', 'O2'], products: const ['Al2O3']),
    hints: standardBalanceHints,
    correctFeedback:
        'Great work! Aluminium and oxygen atoms are equal on both sides.',
    incorrectFeedback:
        'Balance oxygen first, then check aluminium on both sides.',
  ),
  balance(
    id: 's10-b5',
    title: 'Balance KClO\u2083 \u2192 KCl + O\u2082',
    equation: eq(reactants: const ['KClO3'], products: const ['KCl', 'O2']),
    hints: standardBalanceHints,
    correctFeedback: 'Great work! K, Cl, and O atoms are equal on both sides.',
    // Source text was truncated at "potassium and chlori"; completed to
    // "chlorine" (CV-02).
    incorrectFeedback:
        'Balance oxygen first, then check potassium and chlorine.',
  ),
];

List<SessionQuestion> _s10Arena = [
  q(
    id: 's10-r1',
    prompt: 'Round 1 — Which is a compound?',
    choices: const ['Fe', 'H\u2082O', 'O\u2082'],
    answer: 'H\u2082O',
    explanation:
        'A compound contains two different elements chemically combined.',
    correctFeedback:
        'Correct! H\u2082O contains two different elements chemically '
        'combined.',
  ),
  q(
    id: 's10-r2',
    prompt: 'Round 1 — How many oxygen atoms are in 3CO\u2082?',
    choices: const ['3', '5', '6'],
    answer: '6',
    explanation: '3 \u00D7 2 = 6 oxygen atoms.',
    correctFeedback:
        'Correct! Three CO\u2082 molecules contain six oxygen atoms.',
  ),
  q(
    id: 's10-r3',
    prompt:
        'Round 1 — If a balanced equation has six oxygen atoms on the '
        'reactant side, how many must be on the product side?',
    choices: const ['3', '6', '12'],
    answer: '6',
    explanation: 'A balanced equation has equal numbers of each type of atom.',
    correctFeedback:
        'Exactly! A balanced equation has equal numbers of each type of '
        'atom.',
    incorrectFeedback:
        'Review the formula and count each element carefully. Remember that '
        'coefficients multiply the entire formula.',
  ),
  // CV-07: the source gives the answer (Oxygen) but no choices for this item.
  q(
    id: 's10-r4',
    prompt:
        'Round 2 — In H\u2082 + O\u2082 \u2192 H\u2082O, which element is '
        'unbalanced?',
    choices: const ['Hydrogen', 'Oxygen'],
    answer: 'Oxygen',
    explanation: 'O is 2 on the left and 1 on the right.',
    correctFeedback:
        'Correct! There are two oxygen atoms on the left and one on the '
        'right.',
  ),
  q(
    id: 's10-r5',
    prompt: 'Round 2 — Balance H\u2082 + O\u2082 \u2192 H\u2082O',
    choices: const [
      '2H\u2082 + O\u2082 \u2192 2H\u2082O',
      'H\u2082 + 2O\u2082 \u2192 2H\u2082O',
      '2H\u2082 + 2O\u2082 \u2192 H\u2082O',
    ],
    answer: '2H\u2082 + O\u2082 \u2192 2H\u2082O',
    explanation: 'Both sides now contain 4 H and 2 O.',
    correctFeedback:
        'Perfect! Both sides now contain four hydrogen atoms and two oxygen '
        'atoms.',
  ),
  q(
    id: 's10-r6',
    prompt: 'Round 2 — Balance N\u2082 + H\u2082 \u2192 NH\u2083',
    choices: const [
      'N\u2082 + H\u2082 \u2192 NH\u2083',
      'N\u2082 + 2H\u2082 \u2192 NH\u2083',
      'N\u2082 + 3H\u2082 \u2192 2NH\u2083',
    ],
    answer: 'N\u2082 + 3H\u2082 \u2192 2NH\u2083',
    explanation: 'Both sides contain 2 N and 6 H.',
    correctFeedback:
        'Great! Both sides contain two nitrogen atoms and six hydrogen '
        'atoms.',
    incorrectFeedback:
        'Compare the number of each element on both sides, then adjust '
        'coefficients without changing subscripts.',
  ),
  q(
    id: 's10-r7',
    prompt: 'Round 3 — Balance Fe + O\u2082 \u2192 Fe\u2082O\u2083',
    choices: const [
      '2Fe + O\u2082 \u2192 Fe\u2082O\u2083',
      '4Fe + 3O\u2082 \u2192 2Fe\u2082O\u2083',
      '2Fe + 3O\u2082 \u2192 2Fe\u2082O\u2083',
    ],
    answer: '4Fe + 3O\u2082 \u2192 2Fe\u2082O\u2083',
    explanation: 'Both sides contain 4 Fe and 6 O.',
    correctFeedback:
        'Excellent! Four iron atoms and six oxygen atoms are present on each '
        'side.',
  ),
  q(
    id: 's10-r8',
    prompt: 'Round 3 — Balance KClO\u2083 \u2192 KCl + O\u2082',
    choices: const [
      'KClO\u2083 \u2192 KCl + O\u2082',
      '2KClO\u2083 \u2192 2KCl + 3O\u2082',
      '2KClO\u2083 \u2192 KCl + O\u2082',
    ],
    answer: '2KClO\u2083 \u2192 2KCl + 3O\u2082',
    explanation: 'Both sides contain 2 K, 2 Cl and 6 O.',
    correctFeedback: 'Correct! Potassium, chlorine, and oxygen are balanced.',
  ),
  q(
    id: 's10-r9',
    prompt:
        'Round 3 — Balance '
        'C\u2083H\u2088 + O\u2082 \u2192 CO\u2082 + H\u2082O',
    choices: const [
      'C\u2083H\u2088 + 3O\u2082 \u2192 3CO\u2082 + 4H\u2082O',
      'C\u2083H\u2088 + 5O\u2082 \u2192 3CO\u2082 + 4H\u2082O',
      '2C\u2083H\u2088 + 5O\u2082 \u2192 3CO\u2082 + 4H\u2082O',
    ],
    answer: 'C\u2083H\u2088 + 5O\u2082 \u2192 3CO\u2082 + 4H\u2082O',
    explanation: 'Both sides contain 3 C, 8 H and 10 O.',
    correctFeedback:
        'Outstanding! Both sides contain three carbon, eight hydrogen, and '
        'ten oxygen atoms.',
  ),
  q(
    id: 's10-r10',
    prompt:
        'Round 3 — Which rule must be followed when balancing chemical '
        'equations?',
    choices: const [
      'Change the subscripts.',
      'Change coefficients while keeping chemical formulas unchanged.',
      'Remove atoms that do not match.',
    ],
    answer: 'Change coefficients while keeping chemical formulas unchanged.',
    explanation:
        'Coefficients change how much you have; the formula defines what the '
        'substance is.',
    correctFeedback:
        'Correct! Changing coefficients balances the equation without '
        'changing the identity of the substances.',
  ),
];

/// Session 8, LEARN, Knowledge Check (PDF p. 42).
///
/// Stems and the answer key are printed in the source; the distractors are
/// authored here because the source prints the key without the choices.
/// Item 5 is the restored stem from correction CV-03.
List<SessionQuestion> _s8KnowledgeCheck = [
  q(
    id: 's8-kc1',
    prompt: 'Why do we balance chemical equations?',
    choices: const [
      'To conserve atoms of each element',
      'To make the reaction go faster',
      'To remove the reactants',
      'To change the subscripts',
    ],
    answer: 'To conserve atoms of each element',
    explanation:
        'Balancing keeps the number of atoms of each element the same on both '
        'sides, so mass is conserved.',
  ),
  q(
    id: 's8-kc2',
    prompt: 'Which coefficients balance H\u2082 + O\u2082 \u2192 H\u2082O?',
    choices: const ['1, 1, 1', '2, 1, 2', '1, 2, 1', '3, 2, 3'],
    answer: '2, 1, 2',
    explanation:
        '2H\u2082 + O\u2082 \u2192 2H\u2082O gives H 4 = 4 and O 2 = 2.',
  ),
  q(
    id: 's8-kc3',
    prompt: 'How many oxygen atoms are in 2CO\u2082?',
    choices: const ['Two', 'Three', 'Four', 'Six'],
    answer: 'Four',
    explanation: 'Each CO\u2082 contains two oxygen atoms, so 2 \u00D7 2 = 4.',
  ),
  q(
    id: 's8-kc4',
    prompt: 'Which part should be changed when balancing a chemical equation?',
    choices: const [
      'The subscripts',
      'The chemical symbols',
      'The coefficients',
      'The elements',
    ],
    answer: 'The coefficients',
    explanation:
        'Coefficients change the number of molecules without changing the '
        'substance.',
  ),
  q(
    id: 's8-kc5',
    prompt:
        'If a balanced equation contains six oxygen atoms on the reactant '
        'side, how many must be present among the products?',
    choices: const ['3', '6', '9', '12'],
    answer: '6',
    explanation:
        'A balanced equation has the same number of oxygen atoms on both '
        'sides.',
  ),
];

/// Session 9, LEARN, Knowledge Check (PDF pp. 48\u201349).
///
/// Stems and the answer key are printed in the source; the distractors are
/// authored here because the source prints the key without the choices.
List<SessionQuestion> _s9KnowledgeCheck = [
  q(
    id: 's9-kc1',
    prompt: 'Which coefficients balance Fe + O\u2082 \u2192 Fe\u2082O\u2083?',
    choices: const ['1, 1, 1', '2, 1, 2', '4, 3, 2', '3, 2, 4'],
    answer: '4, 3, 2',
    explanation:
        '4Fe + 3O\u2082 \u2192 2Fe\u2082O\u2083 gives Fe 4 = 4 and O 6 = 6.',
  ),
  q(
    id: 's9-kc2',
    prompt: 'Which coefficients balance Al + O\u2082 \u2192 Al\u2082O\u2083?',
    choices: const ['2, 1, 2', '4, 3, 2', '1, 2, 3', '3, 2, 4'],
    answer: '4, 3, 2',
    explanation:
        '4Al + 3O\u2082 \u2192 2Al\u2082O\u2083 gives Al 4 = 4 and O 6 = 6.',
  ),
  q(
    id: 's9-kc3',
    prompt: 'Which coefficients balance KClO\u2083 \u2192 KCl + O\u2082?',
    choices: const ['1, 1, 1', '2, 2, 3', '2, 1, 3', '3, 2, 2'],
    answer: '2, 2, 3',
    explanation:
        '2KClO\u2083 \u2192 2KCl + 3O\u2082 gives K 2 = 2, Cl 2 = 2 and O 6 = 6.',
  ),
  q(
    id: 's9-kc4',
    prompt: 'How many oxygen atoms are in 3O\u2082?',
    choices: const ['Three', 'Five', 'Six', 'Nine'],
    answer: 'Six',
    explanation: 'Each O\u2082 contains two oxygen atoms, so 3 \u00D7 2 = 6.',
  ),
  q(
    id: 's9-kc5',
    prompt: 'Why should subscripts not be changed when balancing equations?',
    choices: const [
      'Subscripts are harder to edit than coefficients',
      'Changing subscripts changes the chemical formula and identity of the '
          'substance',
      'Subscripts do not affect the number of atoms',
      'Coefficients and subscripts mean the same thing',
    ],
    answer:
        'Changing subscripts changes the chemical formula and identity of the '
        'substance',
    explanation:
        'A subscript is part of the formula, so editing it would create a '
        'different substance entirely.',
  ),
];

/// The Knowledge Check the source places at the end of Session 8 LEARN
/// (p. 42): 5 items, 5 points each, maximum 25.
QuizPayload _s8KnowledgeCheckPayload() =>
    QuizPayload(_s8KnowledgeCheck, rules(pointsPerItem: 5, maxScore: 25));

/// The Knowledge Check the source places at the end of Session 9 LEARN
/// (pp. 48\u201349): 5 items, 5 points each, maximum 25.
QuizPayload _s9KnowledgeCheckPayload() =>
    QuizPayload(_s9KnowledgeCheck, rules(pointsPerItem: 5, maxScore: 25));
