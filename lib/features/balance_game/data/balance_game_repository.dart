import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';
import '../../../chemistry/balancing/balancer.dart';
import '../models/balance_game_challenge.dart';

class BalanceGameRepository {
  static Substance _s(String f) => Substance(formula: FormulaParser.parse(f));

  // A list of chemically valid base equations
  static final List<Equation> _baseEquations = [
    Equation(reactants: [_s('H2'), _s('O2')], products: [_s('H2O')]),
    Equation(reactants: [_s('N2'), _s('H2')], products: [_s('NH3')]),
    Equation(reactants: [_s('Na'), _s('Cl2')], products: [_s('NaCl')]),
    Equation(reactants: [_s('C'), _s('O2')], products: [_s('CO')]),
    Equation(reactants: [_s('Mg'), _s('O2')], products: [_s('MgO')]),
    Equation(reactants: [_s('P4'), _s('O2')], products: [_s('P2O5')]),
    Equation(reactants: [_s('Fe'), _s('O2')], products: [_s('Fe2O3')]),
    Equation(reactants: [_s('Al'), _s('Cl2')], products: [_s('AlCl3')]),
    Equation(reactants: [_s('K'), _s('H2O')], products: [_s('KOH'), _s('H2')]),
    Equation(
      reactants: [_s('Zn'), _s('HCl')],
      products: [_s('ZnCl2'), _s('H2')],
    ),
  ];

  static List<BalanceGameChallenge> getChallenges(Difficulty diff) {
    // Generate 10 valid challenges per difficulty
    List<BalanceGameChallenge> list = [];
    for (int i = 0; i < 10; i++) {
      // Pick a base equation and guarantee it is valid using Phase 3 balancer
      final eq = _baseEquations[i % _baseEquations.length];
      final result = EquationBalancer.balance(eq);
      if (!result.success) {
        throw Exception('Invalid equation in challenge bank');
      }

      list.add(
        BalanceGameChallenge(
          id: diff.index * 10 + i + 1,
          difficulty: diff,
          equation: eq,
          hints: [
            'Count the atoms on both sides.',
            'Find the element with different totals.',
            'Try adjusting the coefficient of the compound containing it.',
          ],
        ),
      );
    }
    return list;
  }
}
