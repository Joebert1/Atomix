import '../../../chemistry/models/equation.dart';
import '../../../chemistry/models/substance.dart';
import '../../../chemistry/parser/formula_parser.dart';
import '../../../chemistry/validation/validator.dart';
import '../repositories/helper_repository.dart';

class HelperService {
  static final RegExp _substanceRegex = RegExp(r'^(\d*)(.+)$');

  static String processQuery(String query, {int hintLevel = 1}) {
    // Check if query looks like an equation
    if (query.contains('->') ||
        query.contains('=') ||
        query.contains('\u2192')) {
      try {
        final equation = _parseEquation(query);
        return _diagnoseEquation(equation, hintLevel);
      } catch (e) {
        // If it fails to parse as equation, treat as regular query
      }
    }

    return HelperRepository.search(query);
  }

  static Equation _parseEquation(String query) {
    String normalized = query.replaceAll('->', '=').replaceAll('\u2192', '=');
    final sides = normalized.split('=');
    if (sides.length != 2) throw const FormatException('Invalid equation');

    final reactants = _parseSide(sides[0]);
    final products = _parseSide(sides[1]);

    if (reactants.isEmpty || products.isEmpty) {
      throw const FormatException('Empty side');
    }

    return Equation(reactants: reactants, products: products);
  }

  static List<Substance> _parseSide(String sideStr) {
    final parts = sideStr.split('+');
    final substances = <Substance>[];

    for (var part in parts) {
      final trimmed = part.trim();
      if (trimmed.isEmpty) continue;

      final match = _substanceRegex.firstMatch(trimmed);
      if (match == null) throw FormatException('Invalid substance: $trimmed');

      final coefStr = match.group(1) ?? '';
      final formulaStr = match.group(2) ?? '';

      final coefficient = coefStr.isEmpty ? 1 : int.parse(coefStr);
      final formula = FormulaParser.parse(formulaStr);

      substances.add(Substance(formula: formula, coefficient: coefficient));
    }

    return substances;
  }

  static String _diagnoseEquation(Equation equation, int hintLevel) {
    final result = EquationValidator.validate(equation);

    if (result.isBalanced) {
      return 'Great job! The equation is balanced.';
    }

    AtomComparison? unbalancedComp;
    for (var comp in result.comparisons) {
      if (!comp.isBalanced) {
        unbalancedComp = comp;
        break;
      }
    }

    if (unbalancedComp == null) {
      return 'The equation is not balanced yet. Try counting the atoms on both sides.';
    }

    if (hintLevel == 1) {
      return 'The equation is not balanced yet. Try counting the atoms on both sides.';
    } else if (hintLevel == 2) {
      return 'Look closely at ${unbalancedComp.element}. There are ${unbalancedComp.leftCount} on the left and ${unbalancedComp.rightCount} on the right.';
    } else {
      return 'You need to adjust the coefficients. The ${unbalancedComp.element} atoms are unbalanced (Left: ${unbalancedComp.leftCount}, Right: ${unbalancedComp.rightCount}).';
    }
  }
}
