import '../models/equation.dart';
import '../models/substance.dart';

class AtomComparison {
  final String element;
  final int leftCount;
  final int rightCount;

  const AtomComparison({
    required this.element,
    required this.leftCount,
    required this.rightCount,
  });

  bool get isBalanced => leftCount == rightCount;
}

class ValidationResult {
  final bool isBalanced;
  final List<AtomComparison> comparisons;
  final List<String> errors;

  const ValidationResult({
    required this.isBalanced,
    required this.comparisons,
    this.errors = const [],
  });
}

class EquationValidator {
  static Map<String, int> countSide(List<Substance> side) {
    final counts = <String, int>{};
    for (var substance in side) {
      for (var entry in substance.totalAtomCounts.entries) {
        counts[entry.key] = (counts[entry.key] ?? 0) + entry.value;
      }
    }
    return counts;
  }

  static ValidationResult validate(Equation equation) {
    final leftCounts = countSide(equation.reactants);
    final rightCounts = countSide(equation.products);

    final allElements = <String>{...leftCounts.keys, ...rightCounts.keys};
    final comparisons = <AtomComparison>[];
    final errors = <String>[];
    bool isBalanced = true;

    for (var element in allElements.toList()..sort()) {
      final left = leftCounts[element] ?? 0;
      final right = rightCounts[element] ?? 0;
      final comparison = AtomComparison(
        element: element,
        leftCount: left,
        rightCount: right,
      );
      comparisons.add(comparison);

      if (!comparison.isBalanced) {
        isBalanced = false;
        if (left > right) {
          errors.add('${left - right} more $element atom(s) on the left');
        } else {
          errors.add('${right - left} more $element atom(s) on the right');
        }
      }
    }

    // Check for elements present on one side only
    for (var comp in comparisons) {
      if (comp.leftCount == 0 && comp.rightCount > 0) {
        errors.add('Element ${comp.element} is missing from reactants');
      }
      if (comp.rightCount == 0 && comp.leftCount > 0) {
        errors.add('Element ${comp.element} is missing from products');
      }
    }

    return ValidationResult(
      isBalanced: isBalanced,
      comparisons: comparisons,
      errors: errors,
    );
  }
}
