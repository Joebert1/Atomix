import '../models/equation.dart';
import '../validation/validator.dart';
import 'fraction.dart';

class BalancingResult {
  final bool success;
  final Equation? balancedEquation;
  final String? errorMessage;

  const BalancingResult({
    required this.success,
    this.balancedEquation,
    this.errorMessage,
  });
}

class EquationBalancer {
  static BalancingResult balance(Equation equation) {
    final elements = <String>{};
    for (var sub in equation.reactants) {
      elements.addAll(sub.formula.atomCounts.keys);
    }
    for (var sub in equation.products) {
      elements.addAll(sub.formula.atomCounts.keys);
    }

    final elementList = elements.toList();
    final numElements = elementList.length;
    final numSubstances = equation.reactants.length + equation.products.length;

    // We need more variables than elements for a valid null space.
    // However, if nullity > 1, it's not a uniquely simplifiable equation.

    // Build matrix M
    // M has size (numElements) x (numSubstances)
    final matrix = List.generate(
      numElements,
      (i) => List.filled(numSubstances, Fraction.zero),
    );

    for (int i = 0; i < numElements; i++) {
      final elem = elementList[i];
      for (int j = 0; j < equation.reactants.length; j++) {
        matrix[i][j] = Fraction(
          equation.reactants[j].formula.atomCounts[elem] ?? 0,
          1,
        );
      }
      for (int j = 0; j < equation.products.length; j++) {
        final idx = equation.reactants.length + j;
        matrix[i][idx] = Fraction(
          -(equation.products[j].formula.atomCounts[elem] ?? 0),
          1,
        );
      }
    }

    // Gaussian elimination
    int rank = 0;
    final pivotCols = <int>[];

    for (int r = 0, c = 0; r < numElements && c < numSubstances; c++) {
      // Find pivot
      int pivotRow = r;
      while (pivotRow < numElements && matrix[pivotRow][c].isZero) {
        pivotRow++;
      }

      if (pivotRow == numElements) continue;

      // Swap rows if needed
      if (pivotRow != r) {
        final temp = matrix[r];
        matrix[r] = matrix[pivotRow];
        matrix[pivotRow] = temp;
      }

      // Normalize pivot row
      final pivot = matrix[r][c];
      for (int c2 = c; c2 < numSubstances; c2++) {
        matrix[r][c2] = matrix[r][c2] / pivot;
      }

      // Eliminate above and below
      for (int r2 = 0; r2 < numElements; r2++) {
        if (r2 != r && !matrix[r2][c].isZero) {
          final factor = matrix[r2][c];
          for (int c2 = c; c2 < numSubstances; c2++) {
            matrix[r2][c2] = matrix[r2][c2] - (factor * matrix[r][c2]);
          }
        }
      }

      pivotCols.add(c);
      r++;
      rank = r;
    }

    final nullity = numSubstances - rank;

    if (nullity == 0) {
      return const BalancingResult(
        success: false,
        errorMessage: 'Equation cannot be balanced (no solution).',
      );
    }
    if (nullity > 1) {
      return const BalancingResult(
        success: false,
        errorMessage: 'Equation has multiple independent solutions.',
      );
    }

    // Null space vector (dim = 1)
    final freeCol = Iterable.generate(
      numSubstances,
    ).firstWhere((c) => !pivotCols.contains(c));
    final solution = List.filled(numSubstances, Fraction.zero);
    solution[freeCol] = Fraction.one;

    for (int i = 0; i < pivotCols.length; i++) {
      int r = i;
      int c = pivotCols[i];
      solution[c] = Fraction.zero - matrix[r][freeCol];
    }

    // Convert solution to smallest positive integers
    int lcm = 1;
    for (var frac in solution) {
      lcm = lcm.lcm(frac.denominator);
    }

    final intSolution = solution
        .map((f) => (f * Fraction(lcm, 1)).numerator)
        .toList();

    bool allNegative = intSolution.every((v) => v <= 0);
    if (allNegative) {
      for (int i = 0; i < intSolution.length; i++) {
        intSolution[i] = -intSolution[i];
      }
    }

    if (intSolution.any((v) => v <= 0)) {
      return const BalancingResult(
        success: false,
        errorMessage: 'Could not find a valid positive integer solution.',
      );
    }

    int gcd = intSolution[0].abs();
    for (var v in intSolution) {
      gcd = gcd.gcd(v);
    }
    for (int i = 0; i < intSolution.length; i++) {
      intSolution[i] ~/= gcd;
    }

    final newEq = equation.copyWithCoefficients(intSolution);
    final validation = EquationValidator.validate(newEq);

    if (!validation.isBalanced) {
      return const BalancingResult(
        success: false,
        errorMessage: 'Resulting equation failed validation.',
      );
    }

    return BalancingResult(success: true, balancedEquation: newEq);
  }
}
