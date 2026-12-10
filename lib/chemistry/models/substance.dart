import 'formula.dart';

class Substance {
  final Formula formula;
  final int coefficient;

  const Substance({required this.formula, this.coefficient = 1})
    : assert(coefficient > 0, 'Coefficient must be positive');

  Substance copyWith({int? coefficient}) {
    return Substance(
      formula: formula,
      coefficient: coefficient ?? this.coefficient,
    );
  }

  Map<String, int> get totalAtomCounts {
    final counts = <String, int>{};
    final baseCounts = formula.atomCounts;
    for (var entry in baseCounts.entries) {
      counts[entry.key] = entry.value * coefficient;
    }
    return counts;
  }

  @override
  String toString() {
    if (coefficient == 1) return formula.toString();
    return '$coefficient${formula.toString()}';
  }
}
