import '../models/activity_payloads.dart';
import '../models/session_content.dart';
import '../models/tpi_session.dart';
import '../widgets/difficulty_selector.dart';
import 'session_builders.dart';

const String _competency =
    'Explain the rearrangement of atoms and apply the law of conservation of '
    'mass in balancing chemical equations.';

final TpiSession session5 = TpiSession(
  number: 5,
  id: 'session_5',
  title: 'Chemical Reactions',
  subtitle: 'Reactants become products',
  competency: _competency,
  objectives: const [
    'At the end of the lesson, students will be able to identify reactants '
        'and products in a chemical reaction and distinguish their roles '
        'using simple chemical equations.',
  ],
  completionBadge: 'Reaction Classifier',
  masteryBands: const [],
  sourcePages: 'PDF pages 13-19',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'What Is a Chemical Reaction?',
      instruction: 'Reactants change into new substances called products.',
      sourcePages: 'PDF pages 13-14',
      payload: LessonPayload([
        HeadingBlock('Reactants \u2192 Products'),
        CalloutBlock(
          title: 'Short definition',
          text:
              'A chemical reaction is a process in which substances called '
              'reactants change into new substances called products.',
          tone: CalloutTone.info,
        ),
        FormulaBlock(_hydrogenPlusOxygen, caption: 'Hydrogen + Oxygen'),
        MoleculeReactionBlock(
          _methaneCombustion,
          names: const ['Methane', 'Oxygen', 'Carbon Dioxide', 'Water'],
        ),
        ExampleBlock(
          title: '1. Formation of Water',
          formula: '2H\u2082 + O\u2082 \u2192 2H\u2082O',
          note:
              'Hydrogen and oxygen are the reactants. Water is the '
              'product.',
        ),
        ExampleBlock(
          title: '2. Formation of Carbon Dioxide',
          formula: 'C + O\u2082 \u2192 CO\u2082',
        ),
        ExampleBlock(
          title: '3. Rusting of Iron',
          formula: '4Fe + 3O\u2082 \u2192 2Fe\u2082O\u2083',
        ),
        ExampleBlock(
          title: '4. Vinegar and Baking Soda Reaction',
          formula:
              'NaHCO\u2083 + CH\u2083COOH \u2192 CH\u2083COONa + '
              'H\u2082O + CO\u2082',
        ),
        ExampleBlock(
          title: '5. Decomposition of Hydrogen Peroxide',
          formula: '2H\u2082O\u2082 \u2192 2H\u2082O + O\u2082',
        ),
        BulletsBlock([
          'Everything on the LEFT of the arrow is a reactant.',
          'Everything on the RIGHT of the arrow is a product.',
          'The arrow itself means "produces" or "forms".',
        ]),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Tap to Reveal',
      instruction:
          'Tap a substance to check whether it is a reactant or a product.',
      sourcePages: 'PDF pages 14-15',
      payload: ClassifyPayload.role(roleItems: _roleItems),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Build the Reaction',
      instruction:
          'Drag the substances into the reactant and product boxes, then '
          'check your work.',
      sourcePages: 'PDF pages 15-16',
      // PDF page 15 (V-05): this screen opens with the "Available Molecules"
      // tray of H2 / O2 / H2O cards beside the drop zones.
      payload: RearrangePayload(_simulateChallenges, showMoleculeTray: true),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Reactant or Product?',
      instruction:
          'Read the equation, look at the highlighted substance and decide '
          'whether it is a reactant or a product.',
      sourcePages: 'PDF pages 16-19',
      payload: QuizPayload(
        _quiz,
        rules(
          pointsPerItem: 5,
          maxScore: 50,
          bands: const [
            MasteryBand('Reaction Expert', 45, 'Reaction Classifier'),
            MasteryBand('Quick Learner', 35, ''),
            MasteryBand('Getting There', 25, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
        difficultyOptions: sessionDifficultyOptions,
      ),
    ),
  ],
);

final TpiSession session6 = TpiSession(
  number: 6,
  id: 'session_6',
  title: 'Law of Conservation of Mass',
  subtitle: 'Nothing is lost',
  competency:
      'Apply the principles of conservation of mass to balance chemical '
      'equations.',
  objectives: const [
    'At the end of the lesson, students will be able to explain the Law of '
        'Conservation of Mass and apply it to balance simple chemical '
        'equations correctly.',
  ],
  completionBadge: 'Equation Balancer',
  masteryBands: const [
    MasteryBand('Perfect Score', 50, 'Equation Balancer'),
    MasteryBand('High Achiever', 40, ''),
    MasteryBand('Quick Learner', 30, ''),
    MasteryBand('Practice Needed', 0, ''),
  ],
  sourcePages: 'PDF pages 20-32',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'Mass Before = Mass After',
      instruction:
          'Count the atoms of each element on the reactant and product sides '
          'and write the numbers in the blanks.',
      sourcePages: 'PDF pages 20-23',
      payload: LessonPayload([
        HeadingBlock('The Law of Conservation of Mass'),
        CalloutBlock(
          title: 'Definition',
          text:
              'The Law of Conservation of Mass states that mass cannot be '
              'created or destroyed during a chemical reaction. The total '
              'mass of the reactants is equal to the total mass of the '
              'products.',
          tone: CalloutTone.info,
        ),
        ParagraphBlock(
          'On a balance scale, the reactant pan and the product pan settle '
          'at the same level when the equation is balanced.',
        ),
        HeadingBlock('Atom Counting Activity'),
        ParagraphBlock(
          'Instructions: Count the atoms of each element on the reactant and '
          'product sides. Write the numbers in the blanks.',
        ),
        ReferenceTableBlock(
          leftHeader: 'Equation',
          rightHeader: 'Count and result',
          footnote:
              'Balanced: the number of atoms of each element is equal on both '
              'sides. Unbalanced: the number of atoms of at least one '
              'element is different on each side.',
          rows: [
            ReferenceRow(
              label: '1',
              left: 'H\u2082 + O\u2082 \u2192 H\u2082O',
              right:
                  'H: 2 \u2192 2  |  O: 2 \u2192 1\nUnbalanced — the '
                  'number of oxygen atoms is not equal.',
            ),
            ReferenceRow(
              label: '2',
              left: '2H\u2082 + O\u2082 \u2192 2H\u2082O',
              right:
                  'H: 4 \u2192 4  |  O: 2 \u2192 2\nBoth hydrogen and '
                  'oxygen atoms are equal.',
            ),
            ReferenceRow(
              label: '3',
              left: 'N\u2082 + 3H\u2082 \u2192 2NH\u2083',
              right:
                  'N: 2 \u2192 2  |  H: 6 \u2192 6\nThe nitrogen and '
                  'hydrogen atoms are equal on both sides.',
            ),
            ReferenceRow(
              label: '4',
              left: '2Na + Cl\u2082 \u2192 2NaCl',
              right:
                  'Na: 2 \u2192 2  |  Cl: 2 \u2192 2\nThe sodium and '
                  'chlorine atoms are equal.',
            ),
            ReferenceRow(
              label: '5',
              left: 'C + O\u2082 \u2192 CO\u2082',
              right:
                  'C: 1 \u2192 1  |  O: 2 \u2192 2\nThe carbon and '
                  'oxygen atoms are equal on both sides.',
            ),
          ],
        ),
        BalanceScaleStageBlock(
          _s6Conservation,
          style: ConservationScaleStyle.session6Learn,
        ),
        CalloutBlock(
          title: 'Examples of simple equations',
          text:
              'H\u2082 + O\u2082 \u2192 H\u2082O\n'
              'H\u2082 + Cl\u2082 \u2192 2HCl\n'
              '2Na + Cl\u2082 \u2192 2NaCl\n'
              '2Mg + O\u2082 \u2192 2MgO\n'
              'N\u2082 + 3H\u2082 \u2192 2NH\u2083\n'
              '4Fe + 3O\u2082 \u2192 2Fe\u2082O\u2083\n'
              'C + O\u2082 \u2192 CO\u2082\n'
              '2Ca + O\u2082 \u2192 2CaO\n'
              'Zn + 2HCl \u2192 ZnCl\u2082 + H\u2082\n'
              'CH\u2084 + 2O\u2082 \u2192 CO\u2082 + 2H\u2082O',
          tone: CalloutTone.success,
        ),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Balanced or Unbalanced?',
      instruction:
          'Count the atoms of each element and decide whether the equation is '
          'balanced.',
      sourcePages: 'PDF pages 23-25',
      payload: ClassifyPayload.balanced(
        balanceItems: _s6Classification,
        rules: rules(
          pointsPerItem: 5,
          maxScore: 25,
          bands: const [
            MasteryBand('Perfect Score', 25, 'Equation Balancer'),
            MasteryBand('Quick Learner', 15, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
      ),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Balance the Chemical Equation',
      instruction:
          'Tap \u25B2 or \u25BC to change the coefficients until the number of '
          'atoms is equal on both sides.',
      sourcePages: 'PDF pages 25-27',
      payload: BalanceSimPayload(
        _s6Challenges,
        rules: rules(pointsPerItem: 10, maxScore: 30),
      ),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Balancing Challenge',
      instruction:
          'Ten questions on the Law of Conservation of Mass. Choose Easy, '
          'Medium or Hard to set the pace.',
      sourcePages: 'PDF pages 27-29',
      payload: QuizPayload(
        _s6Quiz,
        rules(
          pointsPerItem: 5,
          maxScore: 50,
          bands: const [
            MasteryBand('Perfect Score', 50, 'Equation Balancer'),
            MasteryBand('High Achiever', 40, ''),
            MasteryBand('Quick Learner', 30, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
        difficultyOptions: session6DifficultyOptions,
      ),
    ),
  ],
);

final TpiSession session7 = TpiSession(
  number: 7,
  id: 'session_7',
  title: 'Introduction to Balancing',
  subtitle: 'Make the atoms equal on both sides',
  competency:
      'Identify the number of atoms of each element in a chemical equation '
      'and balance simple chemical equations using coefficients.',
  objectives: const [
    'At the end of the lesson, students will be able to identify the number '
        'of atoms of each element in a chemical equation and balance simple '
        'chemical equations using coefficients.',
  ],
  completionBadge: 'Atom Equalizer',
  masteryBands: const [
    MasteryBand('Perfect Score', 50, 'Atom Equalizer'),
    MasteryBand('Quick Learner', 35, ''),
    MasteryBand('Getting There', 20, ''),
    MasteryBand('Practice Needed', 0, ''),
  ],
  sourcePages: 'PDF pages 33-40',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'What Balancing Means',
      instruction:
          'Balancing a chemical equation means making the number of atoms '
          'equal on both sides.',
      sourcePages: 'PDF pages 33-34',
      payload: LessonPayload([
        HeadingBlock('Making the atoms equal'),
        ParagraphBlock(
          'Balancing chemical equations means making the number of atoms '
          'equal on both sides of a chemical equation. This follows the Law '
          'of Conservation of Mass, which states that matter cannot be '
          'created or destroyed.',
        ),
        CalloutBlock(
          title: 'Atom-counting guide',
          text:
              '1. Identify each element in the chemical formula.\n'
              '2. Check the subscripts to count the atoms.\n'
              '3. If there is no subscript, count it as 1 atom.\n'
              '4. Multiply the subscript by the coefficient, if present.\n'
              '5. Count the atoms on both sides of the equation and compare.',
          tone: CalloutTone.info,
        ),
        FormulaBlock(_h2PlusO2, caption: 'H\u2082 + O\u2082 \u2192 H\u2082O'),
        AtomBreakdownBlock(
          _h2PlusO2,
          caption: 'Unbalanced: H 2 = 2 but O 2 \u2260 1',
        ),
        BalanceScaleStageBlock(
          _s7Conservation,
          style: ConservationScaleStyle.session7Learn,
          caption: 'Same number of atoms on both sides!',
        ),
        HeadingBlock('Examples of Balanced and Unbalanced Chemical Equations'),
        // PDF page 34, V-31: the five-row table with per-element counts.
        //
        // Source defect: row 5 prints `O: 1` for the product side of
        // CH4 + O2 -> CO2 + H2O, but CO2 + H2O holds three oxygen atoms. The
        // app prints the chemically correct `O: 3` so that every count in this
        // lesson agrees with the balancing engine. Recorded as an open
        // curriculum decision in AUDIT_stage_g_final.md.
        ReferenceTableBlock(
          leftHeader: 'Unbalanced Equation',
          rightHeader: 'Balanced Equation',
          rows: _s7BalancedExamples,
        ),
        CalloutBlock(
          title: 'Balanced',
          text: 'The number of atoms of each element is equal on both sides.',
          tone: CalloutTone.success,
        ),
        CalloutBlock(
          title: 'Unbalanced',
          text:
              'The number of atoms of at least one element is different on '
              'each side.',
          tone: CalloutTone.danger,
        ),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Interactive Atom Counter',
      instruction:
          'Count the atoms of each element on both sides and decide whether '
          'the equation is balanced.',
      sourcePages: 'PDF pages 34-35',
      payload: ClassifyPayload.balanced(
        balanceItems: _s7Classification,
        // PDF page 35 (V-34): molecule clusters and per-element steppers.
        interactiveAtomCounter: true,
        rules: rules(
          pointsPerItem: 5,
          maxScore: 25,
          bands: const [
            MasteryBand('Atom Counter', 25, 'Atom Equalizer'),
            MasteryBand('Getting There', 15, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
      ),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Adjust the Coefficients',
      instruction:
          'Change the coefficients in front of the formulas and watch the '
          'atom counts update until both sides are equal.',
      sourcePages: 'PDF pages 36-37',
      payload: BalanceSimPayload(_s7Challenges),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Make the Atoms Equal',
      instruction:
          'Balance five equations, then test your understanding with ten '
          'questions.',
      sourcePages: 'PDF pages 37-40',
      payload: QuizPayload(
        _s7Quiz,
        rules(
          pointsPerItem: 5,
          maxScore: 50,
          bands: const [
            MasteryBand('Perfect Score', 50, 'Atom Equalizer'),
            MasteryBand('Quick Learner', 35, ''),
            MasteryBand('Getting There', 20, ''),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
        balanceTasks: _s7PlayBalanceTasks,
        difficultyOptions: sessionDifficultyOptions,
      ),
    ),
  ],
);

// --- Session 5 data --------------------------------------------------------

final _hydrogenPlusOxygen = s('H2O', 2);

/// The equation the Session 6 LEARN conservation scale weighs (PDF page 20,
/// reference V-11): `2 H2 + O2 -> 2 H2O`, with the "4 H atoms" / "2 O atoms"
/// captions and the "Atom Count: H = 4, O = 2 (Both sides)" summary V-11
/// prints. Engine-verified as balanced (H 4/4, O 2/2).
final _s6Conservation = eq(
  reactants: const ['H2', 'O2'],
  reactantCoefficients: const [2, 1],
  products: const ['H2O'],
  productCoefficients: const [2],
);

/// The reaction drawn on the Session 5 LEARN screen (PDF page 13): the
/// "Animated chemical reaction" / "Labeled reactants and products" figure,
/// which shows methane burning in oxygen to give carbon dioxide and water.
/// Engine-verified as already balanced — C 1/1, H 4/4, O 4/4.
final _methaneCombustion = eq(
  reactants: const ['CH4', 'O2'],
  reactantCoefficients: const [1, 2],
  products: const ['CO2', 'H2O'],
  productCoefficients: const [1, 2],
);

List<RoleClassItem> _roleItems = [
  RoleClassItem(
    id: 's5-e1',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    symbol: 'H2O',
    isProduct: true,
    explanation: 'H\u2082O is on the right of the arrow, so it is a product.',
  ),
  RoleClassItem(
    id: 's5-e2',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    symbol: 'O2',
    isProduct: false,
    explanation: 'O\u2082 is on the left of the arrow, so it is a reactant.',
  ),
  RoleClassItem(
    id: 's5-e3',
    equation: eq(reactants: const ['C', 'O2'], products: const ['CO2']),
    symbol: 'CO2',
    isProduct: true,
    explanation: 'Carbon dioxide forms, so it is a product.',
  ),
  RoleClassItem(
    id: 's5-e4',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
    symbol: 'Fe',
    isProduct: false,
    explanation: 'Iron is a starting substance, so it is a reactant.',
  ),
  RoleClassItem(
    id: 's5-e5',
    equation: eq(
      reactants: const ['CH4', 'O2'],
      products: const ['CO2', 'H2O'],
    ),
    symbol: 'H2O',
    isProduct: true,
    explanation: 'Water appears on the product side of the equation.',
  ),
  RoleClassItem(
    id: 's5-e6',
    equation: eq(
      reactants: const ['CH4', 'O2'],
      products: const ['CO2', 'H2O'],
    ),
    symbol: 'CH4',
    isProduct: false,
    explanation: 'Methane is consumed, so it is a reactant.',
  ),
];

List<RearrangeChallenge> _simulateChallenges = [
  RearrangeChallenge(
    id: 's5-s1',
    title: 'Hydrogen + Oxygen',
    equation: eq(
      reactants: const ['H2', 'O2'],
      products: const ['H2O'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint: 'Water needs twice as many H atoms as O atoms.',
  ),
  RearrangeChallenge(
    id: 's5-s2',
    title: 'Sodium + Chlorine',
    equation: eq(
      reactants: const ['Na', 'Cl2'],
      products: const ['NaCl'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint: 'Cl\u2082 supplies two chlorine atoms.',
  ),
  RearrangeChallenge(
    id: 's5-s3',
    title: 'Carbon + Oxygen',
    equation: eq(reactants: const ['C', 'O2'], products: const ['CO2']),
    hint: 'Both carbon and oxygen arrive in the right ratio for one CO\u2082.',
  ),
];

List<SessionQuestion> _quiz = [
  q(
    id: 's5-q1',
    prompt: 'What are reactants in a chemical reaction?',
    choices: const [
      'Substances present before the reaction',
      'Substances formed after the reaction',
      'Energy released by the reaction',
      'Tools used to observe the reaction',
    ],
    answer: 'Substances present before the reaction',
    explanation:
        'Reactants are the starting substances, written on the left of the '
        'arrow.',
    difficulty: 'easy',
  ),
  q(
    id: 's5-q2',
    prompt: 'What are products in a chemical reaction?',
    choices: const [
      'Substances present before the reaction',
      'New substances formed by the reaction',
      'Atoms that never change',
      'Materials used to start the reaction',
    ],
    answer: 'New substances formed by the reaction',
    explanation:
        'Products are the new substances, written on the right of the arrow.',
    difficulty: 'easy',
  ),
  q(
    id: 's5-q3',
    prompt:
        'In the equation H\u2082 + O\u2082 \u2192 H\u2082O, which '
        'substances are the reactants?',
    choices: const [
      'H\u2082 and O\u2082',
      'H\u2082O only',
      'H\u2082 and H\u2082O',
      'O\u2082 and H\u2082O',
    ],
    answer: 'H\u2082 and O\u2082',
    explanation: 'Both are on the left of the arrow.',
    difficulty: 'medium',
  ),
  q(
    id: 's5-q4',
    prompt:
        'In the equation 2H\u2082 + O\u2082 \u2192 2H\u2082O, which '
        'substance is the product?',
    choices: const ['H\u2082', 'O\u2082', 'H\u2082O', 'H\u2082 and O\u2082'],
    answer: 'H\u2082O',
    explanation: 'Water is the only substance on the right of the arrow.',
    difficulty: 'medium',
  ),
  q(
    id: 's5-q5',
    prompt:
        'What does the arrow (\u2192) in a chemical equation generally mean?',
    choices: const [
      'Produces or forms',
      'Equals in mass',
      'Mixes without reacting',
      'Separates the atoms',
    ],
    answer: 'Produces or forms',
    explanation: 'The arrow is read as "produces" or "gives".',
    difficulty: 'easy',
  ),
  q(
    id: 's5-q6',
    prompt:
        'Which side of a simple chemical equation usually contains the '
        'reactants?',
    choices: const [
      'Left side',
      'Right side',
      'Above the arrow',
      'Below the arrow',
    ],
    answer: 'Left side',
    explanation: 'Reactants are always written to the left of the arrow.',
    difficulty: 'easy',
  ),
  q(
    id: 's5-q7',
    prompt: 'Which side of a chemical equation usually contains the products?',
    choices: const [
      'Left side',
      'Right side',
      'Above the arrow',
      'Below the arrow',
    ],
    answer: 'Right side',
    explanation: 'Products are always written to the right of the arrow.',
    difficulty: 'easy',
  ),
  q(
    id: 's5-q8',
    prompt:
        'In the reaction carbon + oxygen \u2192 carbon dioxide, what is '
        'carbon dioxide?',
    choices: const ['A reactant', 'A product', 'A catalyst', 'An indicator'],
    answer: 'A product',
    explanation:
        'Carbon dioxide is formed by the reaction, so it is a product.',
    difficulty: 'medium',
  ),
  q(
    id: 's5-q9',
    prompt:
        'Which equation correctly shows reactants and products in the '
        'usual order?',
    choices: const [
      'Water \u2192 hydrogen + oxygen',
      'Hydrogen + oxygen \u2192 water',
      'Water + oxygen \u2192 hydrogen',
      'Oxygen \u2192 hydrogen + water',
    ],
    answer: 'Hydrogen + oxygen \u2192 water',
    explanation: 'Reactants come first, then the arrow, then the product.',
    difficulty: 'hard',
  ),
  q(
    id: 's5-q10',
    prompt: 'Why is it important to identify reactants and products?',
    choices: const [
      'To understand what changes during a reaction',
      'To make every reaction happen faster',
      'To prevent atoms from changing position',
      'To remove all energy from the reaction',
    ],
    answer: 'To understand what changes during a reaction',
    explanation:
        'Knowing what goes in and what comes out is the first step to '
        'balancing an equation.',
    difficulty: 'hard',
  ),
];

// --- Session 6 data --------------------------------------------------------

List<BalanceClassItem> _s6Classification = [
  BalanceClassItem(
    id: 's6-c1',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    hint: 'Count the atoms of each element on both sides.',
    explanation:
        'H is 2 on both sides, but O is 2 on the left and 1 on the right.',
  ),
  BalanceClassItem(
    id: 's6-c2',
    equation: eq(
      reactants: const ['H2', 'O2'],
      products: const ['H2O'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint: 'Remember the coefficient multiplies every atom in the formula.',
    explanation: 'H is 4 on both sides and O is 2 on both sides.',
  ),
  BalanceClassItem(
    id: 's6-c3',
    equation: eq(
      reactants: const ['N2', 'H2'],
      products: const ['NH3'],
      reactantCoefficients: const [1, 3],
      productCoefficients: const [2],
    ),
    hint: 'Compare nitrogen first, then hydrogen.',
    explanation: 'N is 2 on both sides and H is 6 on both sides.',
  ),
  BalanceClassItem(
    id: 's6-c4',
    equation: eq(
      reactants: const ['Na', 'Cl2'],
      products: const ['NaCl'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint: 'Look at chlorine first — it only appears in Cl\u2082 and NaCl.',
    explanation: 'Na is 2 on both sides and Cl is 2 on both sides.',
  ),
  BalanceClassItem(
    id: 's6-c5',
    equation: eq(reactants: const ['C', 'O2'], products: const ['CO2']),
    hint: 'Count the oxygen atoms.',
    explanation:
        'C is 1 and O is 2 on both sides, so it is already '
        'balanced.',
  ),
];

List<BalanceChallenge> _s6Challenges = [
  balance(
    id: 's6-b1',
    title: 'Formation of Water',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    hints: standardBalanceHints,
    correctFeedback:
        'Correct! The atoms are balanced. You understand the Law of '
        'Conservation of Mass.',
    incorrectFeedback:
        'Check the number of atoms on both sides of the equation and try '
        'again.',
  ),
  balance(
    id: 's6-b2',
    title: 'Formation of Ammonia',
    equation: eq(reactants: const ['N2', 'H2'], products: const ['NH3']),
    hints: standardBalanceHints,
    correctFeedback:
        'Correct! Both sides now contain two nitrogen atoms and six hydrogen '
        'atoms.',
    incorrectFeedback:
        'Count nitrogen first — you need two nitrogen atoms on the right.',
  ),
  balance(
    id: 's6-b3',
    title: 'Formation of Sodium Chloride',
    equation: eq(reactants: const ['Na', 'Cl2'], products: const ['NaCl']),
    hints: standardBalanceHints,
    correctFeedback:
        'Correct! Sodium and chlorine atoms are equal on both sides.',
    incorrectFeedback:
        'Chlorine arrives as Cl\u2082, so check the chlorine count first.',
  ),
];

List<SessionQuestion> _s6Quiz = [
  q(
    id: 's6-q1',
    prompt:
        'What does the Law of Conservation of Mass state during a '
        'chemical reaction?',
    choices: const [
      'Mass is created during the reaction',
      'Mass is destroyed during the reaction',
      'The total mass of reactants equals the total mass of products',
      'The mass of products is always greater than reactants',
    ],
    answer: 'The total mass of reactants equals the total mass of products',
    explanation:
        'Mass can neither be created nor destroyed, so what goes in equals '
        'what comes out.',
    difficulty: 'easy',
  ),
  q(
    id: 's6-q2',
    prompt: 'Why must chemical equations be balanced?',
    choices: const [
      'To change the chemical formulas',
      'To show equal numbers of each type of atom on both sides',
      'To increase the amount of products',
      'To make reactions happen faster',
    ],
    answer: 'To show equal numbers of each type of atom on both sides',
    explanation:
        'A balanced equation shows that no atoms have been lost or invented.',
    difficulty: 'easy',
  ),
  q(
    id: 's6-q3',
    prompt:
        'Which set of coefficients balances H\u2082 + O\u2082 \u2192 H\u2082O?',
    choices: const ['1, 1, 1', '2, 1, 2', '1, 2, 1', '2, 2, 1'],
    answer: '2, 1, 2',
    explanation:
        '2H\u2082 + O\u2082 \u2192 2H\u2082O gives 4 H and 2 O on both '
        'sides.',
    difficulty: 'easy',
  ),
  q(
    id: 's6-q4',
    prompt:
        'Which equation is correctly balanced for the formation of '
        'ammonia?',
    choices: const [
      'N\u2082 + H\u2082 \u2192 NH\u2083',
      'N\u2082 + 3H\u2082 \u2192 2NH\u2083',
      '2N\u2082 + H\u2082 \u2192 2NH\u2083',
      'N\u2082 + 2H\u2082 \u2192 2NH\u2083',
    ],
    answer: 'N\u2082 + 3H\u2082 \u2192 2NH\u2083',
    explanation: 'N is 2 and H is 6 on both sides.',
    difficulty: 'medium',
  ),
  q(
    id: 's6-q5',
    prompt: 'What should you change when balancing a chemical equation?',
    choices: const [
      'The subscripts in chemical formulas',
      'The element symbols',
      'The coefficients in front of formulas',
      'The chemical formulas themselves',
    ],
    answer: 'The coefficients in front of formulas',
    explanation: 'Changing a subscript would change the substance itself.',
    difficulty: 'easy',
  ),
  q(
    id: 's6-q6',
    prompt: 'How many oxygen atoms are present in 2CO\u2082?',
    choices: const ['2', '3', '4', '6'],
    answer: '4',
    explanation: 'Each CO\u2082 has 2 oxygen atoms, so 2 \u00D7 2 = 4.',
    difficulty: 'medium',
  ),
  q(
    id: 's6-q7',
    prompt:
        'Which equation correctly represents the conservation of mass '
        'for carbon reacting with oxygen to form carbon dioxide?',
    choices: const [
      'C + O\u2082 \u2192 CO\u2082',
      '2C + O\u2082 \u2192 CO\u2082',
      'C + 2O\u2082 \u2192 CO\u2082',
      '2C + 2O\u2082 \u2192 CO\u2082',
    ],
    answer: 'C + O\u2082 \u2192 CO\u2082',
    explanation:
        'C is 1 and O is 2 on both sides already, so no coefficient change is '
        'needed.',
    difficulty: 'easy',
  ),
  q(
    id: 's6-q8',
    prompt:
        'A student balances an equation by changing H\u2082O into '
        'H\u2082O\u2082. Why is this incorrect?',
    choices: const [
      'It changes the number of molecules only',
      'It changes the identity of the substance',
      'It removes all oxygen atoms',
      'It makes the equation automatically balanced',
    ],
    answer: 'It changes the identity of the substance',
    explanation:
        'H\u2082O is water; H\u2082O\u2082 is hydrogen peroxide. A different '
        'substance cannot be substituted into an equation.',
    difficulty: 'medium',
  ),
  q(
    id: 's6-q9',
    prompt:
        'Which set of coefficients balances Fe + O\u2082 \u2192 Fe\u2082O\u2083?',
    choices: const ['2, 1, 1', '3, 2, 1', '4, 3, 2', '2, 3, 2'],
    answer: '4, 3, 2',
    explanation:
        '4Fe + 3O\u2082 \u2192 2Fe\u2082O\u2083 gives 4 Fe and 6 O on both '
        'sides.',
    difficulty: 'hard',
  ),
  q(
    id: 's6-q10',
    prompt:
        'A balanced chemical equation shows 6 oxygen atoms among the '
        'reactants. According to the Law of Conservation of Mass, how many '
        'oxygen atoms must be present among the products?',
    choices: const ['3', '6', '9', '12'],
    answer: '6',
    explanation:
        'A balanced equation has the same number of each type of atom on '
        'both sides.',
    difficulty: 'hard',
  ),
];

// --- Session 7 data --------------------------------------------------------

final _h2PlusO2 = s('H2O');

/// The equation the Session 7 LEARN conservation scale weighs (PDF page 34,
/// reference V-30).
///
/// V-30's own artwork prints `2CO + 2H2 -> 2CO2 + 2H2O` under the caption
/// "Same number of atoms on both sides!", but that equation is not
/// atom-conserving (O is 2 on the left and 6 on the right) and CO cannot form
/// CO2 by adding oxygen. The screen therefore shows Session 7's own worked
/// example in its balanced form instead: same layout, same caption, same
/// species types (a diatomic and two waters), and an equality the Chemistry
/// Engine agrees with (H 4/4, O 2/2).
final _s7Conservation = eq(
  reactants: const ['H2', 'O2'],
  reactantCoefficients: const [2, 1],
  products: const ['H2O'],
  productCoefficients: const [2],
);

/// PDF page 34 (V-31) — "Examples of Balanced and Unbalanced Chemical
/// Equations". Five rows, each pairing an unbalanced equation with its balanced
/// form and printing the per-element atom counts for both sides, separated by a
/// vertical bar.
///
/// Row 5's product-side oxygen count is corrected from the source's printed
/// `O: 1` to the true `O: 3`; see the block comment at the call site.
List<ReferenceRow> _s7BalancedExamples = [
  ReferenceRow(
    label: '1',
    left: 'H₂ + O₂ → H₂O\nH: 2   O: 2   |   H: 2   O: 1',
    right: '2H₂ + O₂ → 2H₂O\nH: 4   O: 2   |   H: 4   O: 2',
  ),
  ReferenceRow(
    label: '2',
    left: 'H₂ + Cl₂ → HCl\nH: 2   Cl: 2   |   H: 1   Cl: 1',
    right: 'H₂ + Cl₂ → 2HCl\nH: 2   Cl: 2   |   H: 2   Cl: 2',
  ),
  ReferenceRow(
    label: '3',
    left: 'N₂ + H₂ → NH₃\nN: 2   H: 2   |   N: 1   H: 3',
    right: 'N₂ + 3H₂ → 2NH₃\nN: 2   H: 6   |   N: 2   H: 6',
  ),
  ReferenceRow(
    label: '4',
    left: 'Fe + O₂ → Fe₂O₃\nFe: 1   O: 2   |   Fe: 2   O: 3',
    right: '4Fe + 3O₂ → 2Fe₂O₃\nFe: 4   O: 6   |   Fe: 4   O: 6',
  ),
  ReferenceRow(
    label: '5',
    left: 'CH₄ + O₂ → CO₂ + H₂O\nC: 1   H: 4   O: 2   |   C: 1   H: 2   O: 3',
    right:
        'CH₄ + 2O₂ → CO₂ + 2H₂O\nC: 1   H: 4   O: 4   |   C: 1   H: 4   O: 4',
  ),
];

/// The five practice equations the source lists for Session 7 EXPLORE
/// (PDF pages 35-36). Every one of them is unbalanced.
List<BalanceClassItem> _s7Classification = [
  BalanceClassItem(
    id: 's7-c1',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    hint: 'Hydrogen is already equal. Look at oxygen.',
    explanation:
        'H is 2 on both sides, but O is 2 on the left and 1 on the '
        'right.',
  ),
  BalanceClassItem(
    id: 's7-c2',
    equation: eq(reactants: const ['N2', 'H2'], products: const ['NH3']),
    hint: 'Compare nitrogen and hydrogen one at a time.',
    explanation:
        'N is 2 on the left but 1 on the right, and H is 2 on the '
        'left but 3 on the right.',
  ),
  BalanceClassItem(
    id: 's7-c3',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
    hint: 'Iron appears twice as often in the product.',
    explanation:
        'Fe is 1 on the left but 2 on the right, and O is 2 on the '
        'left but 3 on the right.',
  ),
  BalanceClassItem(
    id: 's7-c4',
    equation: eq(
      reactants: const ['CH4', 'O2'],
      products: const ['CO2', 'H2O'],
    ),
    hint: 'Carbon already matches. Check hydrogen and oxygen.',
    explanation:
        'C is 1 on both sides, but H is 4 \u2192 2 and O is 2 \u2192 3.',
  ),
  BalanceClassItem(
    id: 's7-c5',
    equation: eq(reactants: const ['Na', 'Cl2'], products: const ['NaCl']),
    hint: 'Chlorine arrives as Cl\u2082.',
    explanation:
        'Na is 1 on the left but 1 on the right, while Cl is 2 on '
        'the left and 1 on the right.',
  ),
];

List<BalanceChallenge> _s7Challenges = [
  balance(
    id: 's7-b1',
    title: 'Balance the equation: H\u2082 + O\u2082 \u2192 H\u2082O',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
    hints: standardBalanceHints,
  ),
  balance(
    id: 's7-b2',
    title: 'Balance the equation: N\u2082 + H\u2082 \u2192 NH\u2083',
    equation: eq(reactants: const ['N2', 'H2'], products: const ['NH3']),
    hints: standardBalanceHints,
  ),
  balance(
    id: 's7-b3',
    title: 'Balance the equation: Fe + O\u2082 \u2192 Fe\u2082O\u2083',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
    hints: standardBalanceHints,
  ),
  balance(
    id: 's7-b4',
    title:
        'Balance the equation: CH\u2084 + O\u2082 \u2192 CO\u2082 + H\u2082O',
    equation: eq(
      reactants: const ['CH4', 'O2'],
      products: const ['CO2', 'H2O'],
    ),
    hints: [
      ...standardBalanceHints,
      'Start with carbon: there is 1 C on the left, so CO\u2082 already has '
          'the right coefficient.',
    ],
  ),
  balance(
    id: 's7-b5',
    title: 'Balance the equation: Na + Cl\u2082 \u2192 NaCl',
    equation: eq(reactants: const ['Na', 'Cl2'], products: const ['NaCl']),
    hints: standardBalanceHints,
  ),
];

/// PDF page 37, Session 7 PLAY "Make the Atoms Equal" — the printed sample
/// questions: "Balance: …". Transcribed verbatim, in the printed order.
///
/// These five equations are NOT the same list as [_s7Challenges] above (the
/// "Practice examples" of PDF pages 35-36): `Mg + O₂ → MgO` appears only here,
/// and the Page 37 order differs. Page 37 prints no hints, no worked solutions
/// and no point value for them, so none are supplied — the correct
/// coefficients follow uniquely from the Law of Conservation of Mass and are
/// verified by the balancing engine at construction.
List<BalanceChallenge> _s7PlayBalanceTasks = [
  balance(
    id: 's7-p1',
    title: 'Balance: H₂ + O₂ → H₂O',
    equation: eq(reactants: const ['H2', 'O2'], products: const ['H2O']),
  ),
  balance(
    id: 's7-p2',
    title: 'Balance: Na + Cl₂ → NaCl',
    equation: eq(reactants: const ['Na', 'Cl2'], products: const ['NaCl']),
  ),
  balance(
    id: 's7-p3',
    title: 'Balance: Mg + O₂ → MgO',
    equation: eq(reactants: const ['Mg', 'O2'], products: const ['MgO']),
  ),
  balance(
    id: 's7-p4',
    title: 'Balance: Fe + O₂ → Fe₂O₃',
    equation: eq(reactants: const ['Fe', 'O2'], products: const ['Fe2O3']),
  ),
  balance(
    id: 's7-p5',
    title: 'Balance: N₂ + H₂ → NH₃',
    equation: eq(reactants: const ['N2', 'H2'], products: const ['NH3']),
  ),
];

List<SessionQuestion> _s7Quiz = [
  q(
    id: 's7-q1',
    prompt: 'What is the main goal when balancing a chemical equation?',
    choices: const [
      'Make atoms equal on both sides',
      'Make products disappear',
      'Change the elements',
      'Remove the reactants',
    ],
    answer: 'Make atoms equal on both sides',
    explanation:
        'Conservation of mass means the atom count must match on both sides.',
    difficulty: 'easy',
  ),
  q(
    id: 's7-q2',
    prompt:
        'What do we call the substances present before a chemical '
        'reaction?',
    choices: const ['Products', 'Reactants', 'Coefficients', 'Elements'],
    answer: 'Reactants',
    explanation: 'Reactants are the starting substances.',
    difficulty: 'easy',
  ),
  q(
    id: 's7-q3',
    prompt:
        'What are the substances formed during a chemical reaction '
        'called?',
    choices: const ['Reactants', 'Coefficients', 'Products', 'Subscripts'],
    answer: 'Products',
    explanation: 'Products are the substances formed by the reaction.',
    difficulty: 'easy',
  ),
  q(
    id: 's7-q4',
    prompt:
        'Which part of a chemical equation can be changed when '
        'balancing?',
    choices: const [
      'Chemical formula',
      'Element symbols',
      'Subscripts',
      'Coefficients',
    ],
    answer: 'Coefficients',
    explanation:
        'Only coefficients may change. Everything else defines the '
        'substance.',
    difficulty: 'easy',
  ),
  q(
    id: 's7-q5',
    prompt: 'Which equation is balanced?',
    choices: const [
      'H\u2082 + O\u2082 \u2192 H\u2082O',
      '2H\u2082 + O\u2082 \u2192 2H\u2082O',
      'H\u2082 + O\u2082 \u2192 2H\u2082O',
      '2H\u2082 + 2O\u2082 \u2192 H\u2082O',
    ],
    answer: '2H\u2082 + O\u2082 \u2192 2H\u2082O',
    explanation: 'H is 4 and O is 2 on both sides.',
    difficulty: 'medium',
  ),
  q(
    id: 's7-q6',
    prompt:
        'In the equation 2H\u2082 + O\u2082 \u2192 2H\u2082O, what does '
        'the coefficient 2 before H\u2082 mean?',
    choices: const [
      'Two hydrogen molecules',
      'Two hydrogen atoms only',
      'Two oxygen molecules',
      'Two new elements',
    ],
    answer: 'Two hydrogen molecules',
    explanation: 'A coefficient counts whole molecules, not single atoms.',
    difficulty: 'medium',
  ),
  q(
    id: 's7-q7',
    prompt:
        'Why should subscripts not be changed when balancing an '
        'equation?',
    choices: const [
      'They are always ignored',
      'They change the substance',
      'They only show coefficients',
      'They remove products',
    ],
    answer: 'They change the substance',
    explanation:
        'Changing a subscript creates a different chemical substance with '
        'different properties.',
    difficulty: 'medium',
  ),
  q(
    id: 's7-q8',
    prompt:
        'Which principle explains why the number of atoms must be equal '
        'on both sides?',
    choices: const [
      'Law of Conservation of Mass',
      'Law of Gravity',
      'Law of Motion',
      'Law of Inertia',
    ],
    answer: 'Law of Conservation of Mass',
    explanation: 'Matter is neither created nor destroyed during a reaction.',
    difficulty: 'hard',
  ),
  q(
    id: 's7-q9',
    prompt: 'How many oxygen atoms are present in 2O\u2082?',
    choices: const ['2', '3', '4', '6'],
    answer: '4',
    explanation: '2 \u00D7 2 = 4 oxygen atoms.',
    difficulty: 'hard',
  ),
  q(
    id: 's7-q10',
    prompt:
        'What should you do first when balancing a simple chemical '
        'equation?',
    choices: const [
      'Change the subscripts',
      'Count each element\u2019s atoms',
      'Remove the products',
      'Change the element symbols',
    ],
    answer: 'Count each element\u2019s atoms',
    explanation: 'You must know where the imbalance is before you can fix it.',
    difficulty: 'hard',
  ),
];
