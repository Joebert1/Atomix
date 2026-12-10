class FixEquationQuestion {
  final int id;
  final String title;
  final List<String> choices;
  final int correctChoiceIndex;
  final String explanation;

  FixEquationQuestion({
    required this.id,
    required this.title,
    required this.choices,
    required this.correctChoiceIndex,
    required this.explanation,
  });
}

class FixEquationRepository {
  static List<FixEquationQuestion> getQuestions() {
    return [
      FixEquationQuestion(
        id: 1,
        title: 'Which of these equations is correctly balanced?',
        choices: [
          'H2 + O2 \u2192 H2O',
          '2H2 + O2 \u2192 2H2O',
          'H2 + 2O2 \u2192 H2O',
          '2H2 + O2 \u2192 H2O2',
        ],
        correctChoiceIndex: 1,
        explanation: '2H2 + O2 \u2192 2H2O has 4 H and 2 O on both sides.',
      ),
      FixEquationQuestion(
        id: 2,
        title: 'Which of these equations is correctly balanced?',
        choices: [
          'CH4 + 2O2 \u2192 CO2 + 2H2O',
          'CH4 + O2 \u2192 CO2 + H2O',
          '2CH4 + O2 \u2192 2CO2 + H2O',
          'CH4 + 2O2 \u2192 CO2 + H2O',
        ],
        correctChoiceIndex: 0,
        explanation:
            'CH4 + 2O2 \u2192 CO2 + 2H2O balances C (1), H (4), and O (4).',
      ),
      FixEquationQuestion(
        id: 3,
        title: 'Spot the correctly balanced equation:',
        choices: [
          'N2 + 3H2 \u2192 NH3',
          'N2 + H2 \u2192 2NH3',
          'N2 + 3H2 \u2192 2NH3',
          '2N2 + 3H2 \u2192 2NH3',
        ],
        correctChoiceIndex: 2,
        explanation: 'N2 + 3H2 \u2192 2NH3 balances N (2) and H (6).',
      ),
      FixEquationQuestion(
        id: 4,
        title: 'Spot the correctly balanced equation:',
        choices: [
          'Fe + O2 \u2192 Fe2O3',
          '4Fe + 3O2 \u2192 2Fe2O3',
          '2Fe + 3O2 \u2192 Fe2O3',
          '4Fe + O2 \u2192 2Fe2O3',
        ],
        correctChoiceIndex: 1,
        explanation: '4Fe + 3O2 \u2192 2Fe2O3 balances Fe (4) and O (6).',
      ),
      FixEquationQuestion(
        id: 5,
        title: 'Spot the correctly balanced equation:',
        choices: [
          '2Na + Cl2 \u2192 2NaCl',
          'Na + Cl2 \u2192 NaCl',
          'Na + Cl2 \u2192 2NaCl',
          '2Na + 2Cl2 \u2192 2NaCl',
        ],
        correctChoiceIndex: 0,
        explanation: '2Na + Cl2 \u2192 2NaCl balances Na (2) and Cl (2).',
      ),
    ];
  }
}
