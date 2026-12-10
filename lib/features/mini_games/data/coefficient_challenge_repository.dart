import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';

class CoefficientChallengeRepository {
  static Substance _s(String f) => Substance(formula: FormulaParser.parse(f));

  static List<Equation> getChallenges() {
    return [
      Equation(reactants: [_s('H2'), _s('O2')], products: [_s('H2O')]),
      Equation(reactants: [_s('N2'), _s('H2')], products: [_s('NH3')]),
      Equation(reactants: [_s('Na'), _s('Cl2')], products: [_s('NaCl')]),
      Equation(reactants: [_s('C'), _s('O2')], products: [_s('CO')]),
      Equation(reactants: [_s('Fe'), _s('O2')], products: [_s('Fe2O3')]),
    ];
  }
}
