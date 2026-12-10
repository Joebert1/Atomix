import 'substance.dart';

class Equation {
  final List<Substance> reactants;
  final List<Substance> products;

  const Equation({required this.reactants, required this.products});

  Equation copyWithCoefficients(List<int> newCoefficients) {
    if (newCoefficients.length != reactants.length + products.length) {
      throw ArgumentError('Invalid number of coefficients');
    }

    final newReactants = <Substance>[];
    for (int i = 0; i < reactants.length; i++) {
      newReactants.add(reactants[i].copyWith(coefficient: newCoefficients[i]));
    }

    final newProducts = <Substance>[];
    for (int i = 0; i < products.length; i++) {
      newProducts.add(
        products[i].copyWith(
          coefficient: newCoefficients[reactants.length + i],
        ),
      );
    }

    return Equation(reactants: newReactants, products: newProducts);
  }

  @override
  String toString() {
    final reactStr = reactants.map((r) => r.toString()).join(' + ');
    final prodStr = products.map((p) => p.toString()).join(' + ');
    return '$reactStr \u2192 $prodStr';
  }
}
