import '../models/activity_payloads.dart';
import '../models/session_content.dart';
import '../models/tpi_session.dart';
import 'session_builders.dart';

const String _competency =
    'Explain the rearrangement of atoms and apply the law of conservation of '
    'mass in balancing chemical equations.';

/// Symbols the source calls out by name, plus enough neighbours to browse.
const List<SymbolFact> _facts = [
  SymbolFact(
    symbol: 'H',
    name: 'Hydrogen',
    atomicNumber: 1,
    category: 'Nonmetal',
    massNumber: 1,
    protons: 1,
    neutrons: 0,
    electrons: 1,
  ),
  SymbolFact(
    symbol: 'O',
    name: 'Oxygen',
    atomicNumber: 8,
    category: 'Nonmetal',
    massNumber: 16,
    protons: 8,
    neutrons: 8,
    electrons: 8,
  ),
  SymbolFact(
    symbol: 'N',
    name: 'Nitrogen',
    atomicNumber: 7,
    category: 'Nonmetal',
    massNumber: 14,
    protons: 7,
    neutrons: 7,
    electrons: 7,
  ),
  SymbolFact(
    symbol: 'C',
    name: 'Carbon',
    atomicNumber: 6,
    category: 'Nonmetal',
    massNumber: 12,
    protons: 6,
    neutrons: 6,
    electrons: 6,
  ),
  SymbolFact(
    symbol: 'S',
    name: 'Sulfur',
    atomicNumber: 16,
    category: 'Nonmetal',
    massNumber: 32,
    protons: 16,
    neutrons: 16,
    electrons: 16,
  ),
  SymbolFact(
    symbol: 'Na',
    name: 'Sodium',
    atomicNumber: 11,
    category: 'Alkali Metal',
    massNumber: 23,
    protons: 11,
    neutrons: 12,
    electrons: 11,
    originName: 'Natrium',
    originNote: 'Sodium\'s symbol comes from the Latin name Natrium.',
  ),
  SymbolFact(
    symbol: 'Cl',
    name: 'Chlorine',
    atomicNumber: 17,
    category: 'Halogen',
    massNumber: 35,
    protons: 17,
    neutrons: 18,
    electrons: 17,
  ),
  SymbolFact(
    symbol: 'Fe',
    name: 'Iron',
    atomicNumber: 26,
    category: 'Transition Metal',
    massNumber: 56,
    protons: 26,
    neutrons: 30,
    electrons: 26,
    originName: 'Ferrum',
    originNote: 'Iron\'s symbol comes from the Latin name Ferrum.',
  ),
  SymbolFact(
    symbol: 'He',
    name: 'Helium',
    atomicNumber: 2,
    category: 'Noble Gas',
    massNumber: 4,
    protons: 2,
    neutrons: 2,
    electrons: 2,
  ),
  SymbolFact(
    symbol: 'Ne',
    name: 'Neon',
    atomicNumber: 10,
    category: 'Noble Gas',
    massNumber: 20,
    protons: 10,
    neutrons: 10,
    electrons: 10,
  ),
  SymbolFact(
    symbol: 'Ca',
    name: 'Calcium',
    atomicNumber: 20,
    category: 'Alkaline Earth Metal',
    massNumber: 40,
    protons: 20,
    neutrons: 20,
    electrons: 20,
  ),
  SymbolFact(
    symbol: 'Cu',
    name: 'Copper',
    atomicNumber: 29,
    category: 'Transition Metal',
    massNumber: 64,
    protons: 29,
    neutrons: 35,
    electrons: 29,
    originName: 'Cuprum',
    originNote: 'Copper\'s symbol comes from the Latin name Cuprum.',
  ),
  SymbolFact(
    symbol: 'Ag',
    name: 'Silver',
    atomicNumber: 47,
    category: 'Transition Metal',
    massNumber: 108,
    protons: 47,
    neutrons: 61,
    electrons: 47,
    originName: 'Argentum',
    originNote: 'Silver\'s symbol comes from the Latin name Argentum.',
  ),
  SymbolFact(
    symbol: 'Au',
    name: 'Gold',
    atomicNumber: 79,
    category: 'Transition Metal',
    massNumber: 197,
    protons: 79,
    neutrons: 118,
    electrons: 79,
    originName: 'Aurum',
    originNote: 'Gold\'s symbol comes from the Latin name Aurum.',
  ),
  SymbolFact(
    symbol: 'K',
    name: 'Potassium',
    atomicNumber: 19,
    category: 'Alkali Metal',
    massNumber: 39,
    protons: 19,
    neutrons: 20,
    electrons: 19,
    originName: 'Kalium',
    originNote: 'Potassium\'s symbol comes from the Latin name Kalium.',
  ),
  SymbolFact(
    symbol: 'Hg',
    name: 'Mercury',
    atomicNumber: 80,
    category: 'Transition Metal',
    massNumber: 201,
    protons: 80,
    neutrons: 121,
    electrons: 80,
    originName: 'Hydrargyrum',
    originNote: 'Mercury\'s symbol comes from the Latin name Hydrargyrum.',
  ),
];

final TpiSession session1 = TpiSession(
  number: 1,
  id: 'session_1',
  title: 'Chemical Formulas and Symbols',
  subtitle: 'Reading the letters and numbers',
  competency: _competency,
  objectives: const [
    'Explain how chemical symbols represent elements and differentiate '
        'single-letter and two-letter symbols based on atomic structure.',
    'Construct basic atomic structures and correctly match element names with '
        'their corresponding chemical symbols using an interactive 3D model.',
    'Demonstrate focus and curiosity when exploring elemental structures and '
        'interactive digital representations.',
  ],
  completionBadge: 'Symbol Scholar',
  masteryBands: const [],
  sourcePages: 'PDF pages 1-3',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'How Symbols Are Written',
      instruction:
          'Every element has a symbol. The capitalization rule is fixed.',
      sourcePages: 'PDF page 1',
      guidingQuestions: const [
        'Why is the second letter in a chemical symbol like Na or He written '
            'in lowercase rather than uppercase?',
        'How do chemical symbols help scientists across different countries '
            'communicate clearly without language barriers?',
        "What is the difference between an element's English name and its "
            'symbol derived from Latin (e.g., Iron = Fe)?',
      ],
      payload: LessonPayload([
        HeadingBlock('Chemical symbols: one code for every language'),
        ParagraphBlock(
          'A chemical symbol is the short, agreed code for an element. It is '
          'the same in every country, so a scientist in Manila and a scientist '
          'in Berlin read exactly the same symbol.',
        ),
        const AtomicStructureBlock(),
        CalloutBlock(
          title: 'The capitalization rule',
          text:
              'The first letter is ALWAYS a capital letter. The second letter '
              'is ALWAYS lowercase. There is no symbol that uses two capital '
              'letters.',
          tone: CalloutTone.info,
        ),
        const CapitalizationComparisonBlock(),
        BulletsBlock([
          'One letter only — the whole symbol is a single capital letter: '
              'H, O, N, C, S, K.',
          'Two letters — capital first, lowercase second: Na, Cl, Fe, He, '
              'Cu, Au.',
          'It is the number of letters, not the name, that decides the style.',
        ]),
        HeadingBlock('Symbols that come from Latin'),
        ParagraphBlock(
          'Four elements keep a symbol taken from their old Latin name, so the '
          'symbol no longer looks like the English name students know. These '
          'are the ones that cause the most mistakes.',
        ),
        ExampleBlock(
          title: 'Na — Sodium',
          formula: 'Na',
          note: 'From the Latin Natrium. N is nitrogen; Na is sodium.',
        ),
        ExampleBlock(
          title: 'Fe — Iron',
          formula: 'Fe',
          note: 'From the Latin Ferrum. F is fluorine; Fe is iron.',
        ),
        ExampleBlock(
          title: 'K — Potassium',
          formula: 'K',
          note:
              'From the Latin Kalium. It is the only symbol whose English '
              'name starts with a different letter.',
        ),
        ExampleBlock(
          title: 'Au — Gold',
          formula: 'Au',
          note: 'From the Latin Aurum. Ag is silver.',
        ),
        CalloutBlock(
          title: 'Careful',
          text:
              'Na and N are different elements. Fe and F are different '
              'elements. Always read both letters.',
          tone: CalloutTone.warning,
        ),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Browse the Symbols',
      instruction:
          'Find single-letter and two-letter symbols across metals, non-metals '
          'and noble gases.',
      sourcePages: 'PDF page 2',
      guidingQuestions: const [
        'Can you find three elements that use a single uppercase letter and '
            'three that use two letters?',
        'What patterns do you notice in how chemical symbols are categorized '
            'on the periodic grid?',
      ],
      payload: SymbolBrowsePayload(_facts),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Build an Atom, Watch the Symbol Appear',
      instruction:
          'Add protons to the nucleus. The symbol updates the moment the '
          'proton count changes.',
      sourcePages: 'PDF pages 2-3',
      guidingQuestions: const [
        'How does adding a proton immediately change the chemical symbol '
            'displayed on the screen?',
        'What happens to the symbol display if you add electrons without '
            'changing the number of protons?',
      ],
      payload: AtomBuilderPayload(_facts),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Symbol Match',
      instruction:
          'Pair each element name with its chemical symbol before the clock '
          'runs out. Consecutive matches build a streak multiplier.',
      sourcePages: 'PDF page 3',
      guidingQuestions: const [
        'Which chemical symbols were easiest to confuse during the timed game, '
            'and why?',
        'How quickly were you able to match Latin-derived chemical symbols '
            'compared to standard English ones?',
      ],
      payload: const MatchGamePayload(
        [
          MatchPair('Hydrogen', 'H'),
          MatchPair('Oxygen', 'O'),
          MatchPair('Nitrogen', 'N'),
          MatchPair('Carbon', 'C'),
          MatchPair('Sulfur', 'S'),
          MatchPair('Sodium', 'Na'),
          MatchPair('Chlorine', 'Cl'),
          MatchPair('Iron', 'Fe'),
          MatchPair('Helium', 'He'),
          MatchPair('Neon', 'Ne'),
          MatchPair('Calcium', 'Ca'),
          MatchPair('Copper', 'Cu'),
          MatchPair('Silver', 'Ag'),
          MatchPair('Gold', 'Au'),
          MatchPair('Potassium', 'K'),
          MatchPair('Mercury', 'Hg'),
        ],
        boardSize: 4,
        secondsPerRound: 90,
      ),
    ),
  ],
);

final TpiSession session2 = TpiSession(
  number: 2,
  id: 'session_2',
  title: 'Counting Atoms',
  subtitle: 'Count, do not guess',
  competency: _competency,
  objectives: const [
    'Identify and break down the exact number and type of individual atoms '
        'contained in a chemical formula (e.g., CaCO\u2083, H\u2082SO\u2084).',
    'Calculate total atom counts using a digital atom counter tool and verify '
        'formula accuracy in interactive exercises.',
    'Exhibit attention to accuracy and perseverance when inspecting complex '
        'chemical formulas for errors.',
  ],
  completionBadge: 'Atom Counter',
  masteryBands: const [],
  sourcePages: 'PDF pages 4-6',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'Breaking a Formula Apart',
      instruction:
          'Capital letters start a new element. A digit counts the atom right '
          'before it.',
      sourcePages: 'PDF page 4',
      guidingQuestions: const [
        'How many total elements and total individual atoms are present in a '
            'molecule of Water (H\u2082O)?',
        'How do capital letters indicate when one element ends and another '
            'begins in a complex formula like CaCO\u2083?',
        'If an element symbol in a formula has no written number next to it, '
            'how many atoms of that element are present?',
      ],
      payload: LessonPayload([
        HeadingBlock('Reading a formula from left to right'),
        CalloutBlock(
          title: 'Two rules',
          text:
              'Capital letters indicate NEW elements. Digits count the atom '
              'immediately preceding them.',
          tone: CalloutTone.info,
        ),
        FormulaBlock(_water, caption: 'Two elements, three atoms'),
        AtomBreakdownBlock(_water, caption: 'Atom inventory for H\u2082O'),
        FormulaBlock(_glucose, caption: 'Six elements? No — three elements'),
        AtomBreakdownBlock(
          _glucose,
          caption: 'Atom inventory for C\u2086H\u2081\u2082O\u2086',
        ),
        BulletsBlock([
          'No number written means 1. In H\u2082O the O has no subscript, so '
              'there is exactly one oxygen atom.',
          'A two-letter symbol counts as one element even though it uses two '
              'letters.',
          'Elements are always listed in a fixed order, so you learn to '
              'expect them.',
        ]),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Expand Compounds',
      instruction:
          'Open a compound and see every atom it contains, including the ones '
          'hidden inside parentheses.',
      sourcePages: 'PDF page 5',
      guidingQuestions: const [
        'How many Carbon, Oxygen, and Calcium atoms do you observe when '
            'expanding CaCO\u2083?',
        'What strategy do you use to count atoms inside parentheses compared '
            'to those outside?',
      ],
      payload: LessonPayload([
        HeadingBlock('Polyatomic ions in parentheses'),
        ParagraphBlock(
          'Sometimes a group of atoms travels together as one unit. When that '
          'happens the group is written in parentheses and a number outside '
          'the parentheses says how many copies of the whole group there are. '
          'Tap compounds below and unpack polyatomic groups to inspect how atoms multiply.',
        ),
        const CompoundExpandBlock(),
        CalloutBlock(
          title: 'Golden Rule for Parentheses',
          text:
              'Al\u2082(SO\u2084)\u2083 = 2 Al + (1 S + 4 O) \u00D7 3 '
              '= 2 Al + 3 S + 12 O.\n'
              'Atoms outside parentheses are counted normally; subscripts outside multiply every atom inside.',
          tone: CalloutTone.success,
        ),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Atom Counter Tool',
      instruction:
          'Type the atom count for each element and check your work against '
          'the formula.',
      sourcePages: 'PDF page 5',
      guidingQuestions: const [
        'In the compound H\u2082SO\u2084, which element has the highest '
            'number of atoms?',
        'What error occurs in your total atom count if you accidentally '
            'combine two different elements with similar letters?',
      ],
      payload: AtomCounterPayload(
        _counterQuestions,
        subtitle: 'Enter a number for each element shown.',
      ),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Atom Inspector',
      instruction:
          'Read the claim and hit TRUE or FALSE before the bar empties.',
      sourcePages: 'PDF page 6',
      guidingQuestions: const [
        'What visual clues helped you inspect and verify atom counts most '
            'quickly during the challenge?',
        'Which complex formula proved most challenging to verify under time '
            'constraints?',
      ],
      payload: ClaimGamePayload(_claims, secondsPerClaim: 20),
    ),
  ],
);

final TpiSession session3 = TpiSession(
  number: 3,
  id: 'session_3',
  title: 'Subscripts and Coefficients',
  subtitle: 'The rule that saves your score',
  competency: _competency,
  objectives: const [
    'Differentiate between subscripts (number of atoms in a molecule) and '
        'coefficients (number of molecules) in a chemical formula.',
    'Manipulate coefficients and subscripts dynamically to scale, build, and '
        'calculate overall target quantities of atoms and molecules.',
    'Value precision and mathematical reasoning when interpreting '
        'quantitative chemical expressions.',
  ],
  completionBadge: 'Scaling Specialist',
  masteryBands: const [
    MasteryBand('Perfect Score', 30, 'Scaling Specialist'),
    MasteryBand('Quiz Master', 20, ''),
    MasteryBand('Keep Practising', 0, ''),
  ],
  sourcePages: 'PDF pages 7-9',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'Subscript vs. Coefficient',
      instruction:
          'A small number low and to the right changes the substance. A large '
          'number in front adds more of the same substance.',
      sourcePages: 'PDF page 7',
      guidingQuestions: const [
        'What is the key structural difference between changing a subscript '
            'vs. changing a coefficient?',
        'How many total Hydrogen and Oxygen atoms are in 3H\u2082O? Show the '
            'calculation formula used.',
        'Why does changing a subscript create an entirely different chemical '
            'substance?',
      ],
      payload: LessonPayload([
        HeadingBlock('Two numbers, two completely different meanings'),
        const SubscriptVsCoefficientBlock(),
        CalloutBlock(
          title: 'The maths',
          text:
              'Coefficient \u00D7 Subscript = Total Atoms.\n'
              'A coefficient multiplies ALL atoms in the compound. A subscript '
              'multiplies ONLY the element immediately preceding it.',
          tone: CalloutTone.info,
        ),
        BulletsBlock([
          'H\u2082O is water. H\u2082O\u2082 is hydrogen peroxide — a '
              'completely different substance with different properties.',
          '2 H\u2082O is simply two separate water molecules. The water is '
              'still water.',
          'Changing a subscript changes WHAT the substance is. Changing a '
              'coefficient only changes HOW MUCH you have.',
        ]),
        CalloutBlock(
          title: 'Remember',
          text:
              'When you later balance equations you may only change '
              'coefficients. Subscripts define the substance and must stay '
              'fixed.',
          tone: CalloutTone.warning,
        ),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Expand Compounds',
      instruction:
          'Break compounds apart and examine the polyatomic ions enclosed in '
          'parentheses.',
      sourcePages: 'PDF page 8',
      guidingQuestions: const [
        'How many Carbon, Oxygen, and Calcium atoms do you observe when '
            'expanding CaCO\u2083?',
        'What strategy do you use to count atoms inside parentheses compared '
            'to those outside?',
      ],
      payload: LessonPayload([
        HeadingBlock('The same compound, three ways'),
        ParagraphBlock(
          'Inspect compounds with and without parentheses. Unpack the polyatomic '
          'groups to verify how subscripts multiply each atom.',
        ),
        const CompoundExpandBlock(),
        CalloutBlock(
          title: 'A parenthesised group on its own',
          text:
              '(SO\u2084)\u2083 is not a complete substance — it is the '
              'sulphate group repeated three times, which is exactly the part '
              'of Al\u2082(SO\u2084)\u2083 that we count. It gives '
              'S 3 and O 12.',
          tone: CalloutTone.info,
        ),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Build the Target',
      instruction:
          'Reach the target atom count using the coefficient and the subscript '
          'controls.',
      sourcePages: 'PDF page 8',
      guidingQuestions: const [
        'How did you determine whether to increase the coefficient or the '
            'subscript to reach your target atom count?',
        'What combination of coefficient and subscript is required to '
            'construct exactly 12 Oxygen atoms from O\u2082 units?',
      ],
      payload: FormulaBuildPayload(
        _buildChallenges,
        banner:
            'You are BUILDING A FORMULA here, not balancing an equation. '
            'Choose both a coefficient and a subscript to reach the target.',
      ),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Scale the Molecule',
      instruction:
          'Multiply the coefficient by every subscript as fast as you can '
          'before the timer runs out.',
      sourcePages: 'PDF pages 8-9',
      guidingQuestions: const [
        'What mental math shortcut helped you calculate total atoms fastest '
            'during the timed quiz?',
        'Which problem presented the trickiest combination of coefficients '
            'and subscripts?',
      ],
      payload: QuizPayload(
        _scaleQuestions,
        rules(
          pointsPerItem: 5,
          maxScore: 30,
          bands: const [
            MasteryBand('Perfect Score', 30, 'Scaling Specialist'),
            MasteryBand('Quiz Master', 20, ''),
            MasteryBand('Keep Practising', 0, ''),
          ],
        ),
        secondsPerQuestion: 30,
      ),
    ),
  ],
);

final TpiSession session4 = TpiSession(
  number: 4,
  id: 'session_4',
  title: 'Rearrangement of Atoms',
  subtitle: 'Nothing is created, nothing is destroyed',
  competency: _competency,
  objectives: const [
    'Describe how chemical bonds break and reform to create new substances '
        'while observing the law of conservation of mass.',
    'Perform molecular restructuring by breaking reactant bonds and '
        'recombining atoms into target product molecules in a simulated lab.',
    'Show appreciation for the dynamic nature of chemical reactions and '
        'display collaborative problem-solving during interactive simulation '
        'activities.',
  ],
  completionBadge: 'Reaction Master',
  masteryBands: const [],
  sourcePages: 'PDF pages 10-12',
  activities: [
    SessionActivity(
      kind: ActivityKind.learn,
      title: 'Bonds Break, Bonds Form',
      instruction: 'Watch the same atoms move from one molecule into another.',
      sourcePages: 'PDF page 10',
      guidingQuestions: const [
        'What happens to the original bonds between reactant atoms during a '
            'chemical reaction?',
        'Are any atoms created or destroyed when H\u2082 and O\u2082 combine '
            'to form H\u2082O? Explain using the Law of Conservation of Mass.',
        'How do the physical and chemical properties of the products differ '
            'from the original reactants?',
      ],
      payload: LessonPayload([
        HeadingBlock('Before \u2192 Transition \u2192 After'),
        ParagraphBlock(
          'Reactant molecules collide. Energy is absorbed. The original bonds '
          'break. The freed atoms rearrange into new product molecules. No '
          'atom is created and no atom is destroyed — the Law of '
          'Conservation of Mass.',
        ),
        FormulaBlock(
          _twoWaterEquation,
          caption: '2H\u2082 + O\u2082 \u2192 2H\u2082O',
        ),
        ReactionTransitionBlock(
          _reactionPlayerEquation,
          notes: const [
            'Bond breaking: the H-H and O-O bonds snap.',
            'Bond forming: the same atoms click into H-O-H.',
          ],
        ),
        CalloutBlock(
          title: 'Count the atoms on both sides',
          text:
              'Left: 4 H and 2 O. Right: 4 H and 2 O. The numbers match, so '
              'the mass of the reactants equals the mass of the products.',
          tone: CalloutTone.success,
        ),
        BulletsBlock([
          'Reactants (before): the substances that are present going in.',
          'Transition state: the moment the old bonds are broken and the '
              'atoms are free.',
          'Products (after): the new substances that have formed.',
        ]),
      ]),
    ),
    SessionActivity(
      kind: ActivityKind.explore,
      title: 'Reaction Bench',
      instruction:
          'Choose a reactant set, trigger the reaction and check the mass '
          'balance scale.',
      sourcePages: 'PDF page 11',
      guidingQuestions: const [
        'What new substances are produced when Methane (CH\u2084) reacts with '
            'Oxygen (O\u2082)?',
        'How does the live atom balance scale verify that all reactant atoms '
            'are accounted for in the products?',
      ],
      payload: ReactionBenchPayload(_rearrangeChallenges),
    ),
    SessionActivity(
      kind: ActivityKind.simulate,
      title: 'Rebuild the Products',
      instruction:
          'Break the reactant bonds and drag the atoms into the target '
          'product molecules. Leftover atoms will not be accepted.',
      sourcePages: 'PDF page 11',
      guidingQuestions: const [
        'What happens if you try to finish the product setup with leftover, '
            'unbonded reactant atoms?',
        'How does physically dragging and reconnecting atoms reinforce how '
            'chemical reactions produce new materials?',
      ],
      payload: RearrangePayload(_rearrangeChallenges),
    ),
    SessionActivity(
      kind: ActivityKind.play,
      title: 'Reaction Master',
      instruction:
          'Rebuild every product before the timer expires. Chain correct '
          'answers to grow your combo multiplier.',
      sourcePages: 'PDF page 12',
      guidingQuestions: const [
        'What strategy allowed you to rapidly rearrange atoms into product '
            'molecules before time expired?',
        "How does playing 'Reaction Master' illustrate that atomic "
            'rearrangement is fundamental to creating new substances?',
      ],
      payload: QuizPayload(
        _reactionQuestions,
        rules(
          pointsPerItem: 5,
          maxScore: 30,
          bands: const [
            MasteryBand('Reaction Master', 30, 'Reaction Master'),
            MasteryBand('Apprentice', 20, ''),
            MasteryBand('Keep Practising', 0, ''),
          ],
        ),
        secondsPerQuestion: 30,
      ),
    ),
  ],
);

// --- shared formula constants ---------------------------------------------

final _water = s('H2O');
final _glucose = s('C6H12O6');
final _aluminiumSulphate = s('Al2(SO4)3');
final _calciumCarbonate = s('CaCO3');
final _sulphuricAcid = s('H2SO4');
final _twoWaterEquation = s('H2O', 2);

/// The reaction the Session 4 LEARN three-pane player steps through
/// (PDF page 10): `2H2 + O2 -> 2H2O`, the equation the page names in its
/// Learning Objective. Engine-verified as balanced (H 4/4, O 2/2).
final _reactionPlayerEquation = eq(
  reactants: const ['H2', 'O2'],
  reactantCoefficients: const [2, 1],
  products: const ['H2O'],
  productCoefficients: const [2],
);

List<AtomCountQuestion> _counterQuestions = [
  AtomCountQuestion(
    id: 's2-c1',
    substance: _water,
    symbol: 'H',
    elementName: 'Hydrogen',
    choices: const ['1', '2', '3', '4'],
    explanation:
        'H\u2082O has a subscript 2 on H, and no coefficient, so there are '
        '2 hydrogen atoms.',
  ),
  AtomCountQuestion(
    id: 's2-c2',
    substance: _calciumCarbonate,
    symbol: 'O',
    elementName: 'Oxygen',
    choices: const ['1', '2', '3', '4'],
    explanation:
        'CaCO\u2083 ends with O\u2083, so there are 3 oxygen atoms. Note the '
        'C and the O are different elements.',
  ),
  AtomCountQuestion(
    id: 's2-c3',
    substance: _sulphuricAcid,
    symbol: 'O',
    elementName: 'Oxygen',
    choices: const ['2', '3', '4', '6'],
    explanation:
        'The 4 in H\u2082SO\u2084 belongs to the O, so there are 4 oxygen '
        'atoms — the most of any element in the formula.',
  ),
  AtomCountQuestion(
    id: 's2-c4',
    substance: _aluminiumSulphate,
    symbol: 'O',
    elementName: 'Oxygen',
    choices: const ['3', '4', '9', '12'],
    explanation:
        'Count inside the bracket first: SO\u2084 has 4 oxygen atoms. The 3 '
        'outside repeats the whole group, so 4 \u00D7 3 = 12.',
  ),
  AtomCountQuestion(
    id: 's2-c5',
    substance: _glucose,
    symbol: 'H',
    elementName: 'Hydrogen',
    choices: const ['6', '10', '12', '24'],
    explanation: 'C\u2086H\u2081\u2082O\u2086 has a subscript of 12 on H.',
  ),
];

List<AtomCountClaim> _claims = [
  AtomCountClaim(
    id: 's2-t1',
    substance: _sulphuricAcid,
    symbol: 'O',
    claimedCount: 3,
    elementName: 'Oxygen',
  ),
  AtomCountClaim(
    id: 's2-t2',
    substance: _water,
    symbol: 'H',
    claimedCount: 2,
    elementName: 'Hydrogen',
  ),
  AtomCountClaim(
    id: 's2-t3',
    substance: _aluminiumSulphate,
    symbol: 'S',
    claimedCount: 3,
    elementName: 'Sulfur',
  ),
  AtomCountClaim(
    id: 's2-t4',
    substance: _calciumCarbonate,
    symbol: 'C',
    claimedCount: 1,
    elementName: 'Carbon',
  ),
  AtomCountClaim(
    id: 's2-t5',
    substance: _aluminiumSulphate,
    symbol: 'Al',
    claimedCount: 2,
    elementName: 'Aluminum',
  ),
  AtomCountClaim(
    id: 's2-t6',
    substance: _glucose,
    symbol: 'C',
    claimedCount: 6,
    elementName: 'Carbon',
  ),
  AtomCountClaim(
    id: 's2-t7',
    substance: _calciumCarbonate,
    symbol: 'Ca',
    claimedCount: 1,
    elementName: 'Calcium',
  ),
  AtomCountClaim(
    id: 's2-t8',
    substance: _sulphuricAcid,
    symbol: 'H',
    claimedCount: 2,
    elementName: 'Hydrogen',
  ),
];

List<FormulaBuildChallenge> _buildChallenges = [
  const FormulaBuildChallenge(
    id: 's3-b1',
    symbol: 'O',
    elementName: 'Oxygen',
    targetAtomCount: 12,
    question: 'Build exactly 12 Oxygen atoms starting from O\u2082 units.',
    explanation:
        'Coefficient \u00D7 subscript must equal 12. 6 \u00D7 2 = 12, so the '
        'answer is 6 O\u2082. (4 \u00D7 3 also works, but 6 O\u2082 keeps the '
        'unit the question asked for.)',
  ),
  const FormulaBuildChallenge(
    id: 's3-b2',
    symbol: 'H',
    elementName: 'Hydrogen',
    targetAtomCount: 10,
    question: 'Build exactly 10 Hydrogen atoms using H\u2082 units.',
    explanation:
        'Coefficient \u00D7 subscript must equal 10. 5 \u00D7 2 = 10, so the '
        'answer is 5 H\u2082.',
  ),
  const FormulaBuildChallenge(
    id: 's3-b3',
    symbol: 'O',
    elementName: 'Oxygen',
    targetAtomCount: 6,
    question: 'Build exactly 6 Oxygen atoms using O\u2082 units.',
    explanation:
        'Coefficient \u00D7 subscript must equal 6. 3 \u00D7 2 = 6, so the '
        'answer is 3 O\u2082.',
  ),
];

List<SessionQuestion> _scaleQuestions = [
  q(
    id: 's3-q1',
    prompt: 'How many atoms are in 4Al\u2082(SO\u2084)\u2083 in total?',
    choices: const ['44', '51', '68', '85'],
    answer: '68',
    explanation:
        'Al\u2082(SO\u2084)\u2083 holds 2 Al + 3 S + 12 O = 17 atoms. The '
        'coefficient 4 multiplies all of them: 17 \u00D7 4 = 68.',
  ),
  q(
    id: 's3-q2',
    prompt: 'How many Oxygen atoms are in 3CaCO\u2083?',
    choices: const ['3', '6', '9', '12'],
    answer: '9',
    explanation: 'Each CaCO\u2083 has 3 oxygen atoms. 3 \u00D7 3 = 9.',
  ),
  q(
    id: 's3-q3',
    prompt: 'How many atoms are in 2H\u2082SO\u2084 in total?',
    choices: const ['7', '12', '14', '16'],
    answer: '14',
    explanation:
        'H\u2082SO\u2084 holds 2 H + 1 S + 4 O = 7 atoms. The coefficient 2 '
        'gives 7 \u00D7 2 = 14.',
  ),
  q(
    id: 's3-q4',
    prompt:
        'In 4C\u2086H\u2081\u2082O\u2086, how many Hydrogen atoms are there?',
    choices: const ['12', '24', '48', '96'],
    answer: '48',
    explanation: 'Coefficient \u00D7 subscript: 4 \u00D7 12 = 48.',
  ),
  q(
    id: 's3-q5',
    prompt: 'How many Oxygen atoms are in 5Fe\u2082O\u2083?',
    choices: const ['3', '15', '25', '30'],
    answer: '15',
    explanation: 'Coefficient \u00D7 subscript: 5 \u00D7 3 = 15.',
  ),
  q(
    id: 's3-q6',
    prompt: 'What is the difference between H\u2082O and H\u2082O\u2082?',
    choices: const [
      'Nothing, they are the same',
      'H\u2082O\u2082 has one more Oxygen atom',
      'H\u2082O\u2082 has one more Hydrogen atom',
      'H\u2082O has two more Oxygen atoms',
    ],
    answer: 'H\u2082O\u2082 has one more Oxygen atom',
    explanation:
        'The subscript 2 moved from Hydrogen to Oxygen, so H\u2082O\u2082 '
        'holds 2 H and 2 O. They are different substances with different '
        'properties.',
  ),
];

List<RearrangeChallenge> _rearrangeChallenges = [
  RearrangeChallenge(
    id: 's4-r1',
    title: 'Formation of Water',
    equation: eq(
      reactants: const ['H2', 'O2'],
      products: const ['H2O'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint:
        'Two H\u2082 molecules give 4 hydrogen atoms — enough for two water '
        'molecules.',
  ),
  RearrangeChallenge(
    id: 's4-r2',
    title: 'Formation of Sodium Chloride',
    equation: eq(
      reactants: const ['Na', 'Cl2'],
      products: const ['NaCl'],
      reactantCoefficients: const [2, 1],
      productCoefficients: const [2],
    ),
    hint: 'Chlorine arrives as Cl\u2082, so you need 2 sodium atoms.',
  ),
  RearrangeChallenge(
    id: 's4-r3',
    title: 'Combustion of Methane',
    equation: eq(
      reactants: const ['CH4', 'O2'],
      products: const ['CO2', 'H2O'],
      reactantCoefficients: const [1, 2],
      productCoefficients: const [1, 2],
    ),
    hint: 'Start with carbon: one CO\u2082 uses the only carbon atom.',
  ),
];

List<SessionQuestion> _reactionQuestions = [
  q(
    id: 's4-q1',
    prompt: 'What happens to the original bonds during a chemical reaction?',
    choices: const [
      'They stay exactly the same',
      'They break, and new bonds form between the rearranged atoms',
      'They turn into energy',
      'They disappear along with some atoms',
    ],
    answer: 'They break, and new bonds form between the rearranged atoms',
    explanation:
        'Old bonds break, atoms are freed, and those same atoms form new '
        'bonds. No atoms are lost.',
  ),
  q(
    id: 's4-q2',
    prompt:
        'Are any atoms created or destroyed in 2H\u2082 + O\u2082 \u2192 2H\u2082O?',
    choices: const [
      'Yes, two hydrogen atoms are destroyed',
      'Yes, one oxygen atom is created',
      'No, all 4 H and 2 O atoms appear on both sides',
      'No, because atoms are too small to count',
    ],
    answer: 'No, all 4 H and 2 O atoms appear on both sides',
    explanation:
        'This is the Law of Conservation of Mass: the atoms are only '
        'rearranged, so the total mass before equals the total mass after.',
  ),
  q(
    id: 's4-q3',
    prompt: 'How many atoms are in 2 H\u2082O?',
    choices: const ['3', '5', '6', '9'],
    answer: '6',
    explanation:
        'Each H\u2082O has 3 atoms (2 H + 1 O). The coefficient 2 gives '
        '3 \u00D7 2 = 6.',
  ),
  q(
    id: 's4-q4',
    prompt:
        'In CH\u2084 + 2O\u2082 \u2192 CO\u2082 + 2H\u2082O, how many '
        'oxygen atoms are on each side?',
    choices: const ['2 and 2', '2 and 4', '4 and 4', '4 and 6'],
    answer: '4 and 4',
    explanation:
        'Reactants: 2 O\u2082 = 4 O. Products: CO\u2082 has 2 O and 2 H\u2082O '
        'has 2 O, so 4 O. They match.',
  ),
  q(
    id: 's4-q5',
    prompt: 'Which statement about products is correct?',
    choices: const [
      'They are the same substances as the reactants',
      'They are new substances with different chemical properties',
      'They always weigh less than the reactants',
      'They are made of brand new atoms',
    ],
    answer: 'They are new substances with different chemical properties',
    explanation:
        'Products are chemically different from the reactants, but they are '
        'built from exactly the same atoms.',
  ),
  q(
    id: 's4-q6',
    prompt: 'Why does the mass stay the same during a reaction?',
    choices: const [
      'Because atoms are rearranged, not created or destroyed',
      'Because energy is lost',
      'Because the products are lighter',
      'Because the container absorbs matter',
    ],
    answer: 'Because atoms are rearranged, not created or destroyed',
    explanation:
        'The Law of Conservation of Mass says mass can neither be created '
        'nor destroyed, only rearranged.',
  ),
];
