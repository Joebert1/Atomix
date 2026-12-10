import 'chemical_element.dart';

class FormulaPart {
  final ChemicalElement element;
  final int subscript;

  const FormulaPart(this.element, this.subscript);
}

class Formula {
  final String originalString;
  final List<FormulaPart> parts;

  const Formula(this.originalString, this.parts);

  Map<String, int> get atomCounts {
    final counts = <String, int>{};
    for (var part in parts) {
      counts[part.element.symbol] =
          (counts[part.element.symbol] ?? 0) + part.subscript;
    }
    return counts;
  }

  @override
  String toString() => originalString;
}
