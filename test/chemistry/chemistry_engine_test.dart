import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/chemistry/models/substance.dart';
import 'package:atomix/chemistry/models/equation.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';
import 'package:atomix/chemistry/validation/validator.dart';
import 'package:atomix/chemistry/balancing/balancer.dart';

void main() {
  group('FormulaParser Tests', () {
    test('1. Element symbol parsing', () {
      final f = FormulaParser.parse('O');
      expect(f.parts.length, 1);
      expect(f.parts[0].element.symbol, 'O');
      expect(f.parts[0].subscript, 1);
    });

    test('2. Single-element formula', () {
      final f = FormulaParser.parse('Na');
      expect(f.parts.length, 1);
      expect(f.parts[0].element.symbol, 'Na');
      expect(f.parts[0].subscript, 1);
    });

    test('3. Formula with subscript', () {
      final f = FormulaParser.parse('H2');
      expect(f.parts.length, 1);
      expect(f.parts[0].element.symbol, 'H');
      expect(f.parts[0].subscript, 2);
    });

    test('4. Multi-element formula', () {
      final f = FormulaParser.parse('H2O');
      expect(f.parts.length, 2);
      expect(f.parts[0].element.symbol, 'H');
      expect(f.parts[0].subscript, 2);
      expect(f.parts[1].element.symbol, 'O');
      expect(f.parts[1].subscript, 1);
    });

    test('5. Invalid formula', () {
      expect(() => FormulaParser.parse('h2o'), throwsFormatException);
      expect(() => FormulaParser.parse('2H2O'), throwsFormatException);
      expect(() => FormulaParser.parse(''), throwsFormatException);
    });

    test('5b. Parenthesised group (polyatomic ion)', () {
      // Session 2 / Session 3 source content: Al2(SO4)3
      final f = FormulaParser.parse('Al2(SO4)3');
      final counts = f.atomCounts;
      expect(counts['Al'], 2);
      expect(counts['S'], 3); // 1 S per group x 3 groups
      expect(counts['O'], 12); // 4 O per group x 3 groups

      // Original string is preserved verbatim (used by the UI to display it).
      expect(f.originalString, 'Al2(SO4)3');
    });

    test('5c. Parenthesised group without a multiplier', () {
      final f = FormulaParser.parse('Ca(OH)2');
      final counts = f.atomCounts;
      expect(counts['Ca'], 1);
      expect(counts['O'], 2);
      expect(counts['H'], 2);
    });

    test('5d. Multiple groups and a leading element', () {
      final f = FormulaParser.parse('KAl(SO4)2');
      final counts = f.atomCounts;
      expect(counts['K'], 1);
      expect(counts['Al'], 1);
      expect(counts['S'], 2);
      expect(counts['O'], 8);
    });

    test('5e. Nested parentheses multiply through', () {
      final f = FormulaParser.parse('Ca(OH)2');
      final nested = FormulaParser.parse('(NH4)2SO4');
      expect(nested.atomCounts['N'], 2);
      expect(nested.atomCounts['H'], 8);
      expect(nested.atomCounts['S'], 1);
      expect(nested.atomCounts['O'], 4);
      expect(f.atomCounts['Ca'], 1);
    });

    test('5f. Malformed parentheses are rejected', () {
      expect(() => FormulaParser.parse('Al2(SO4'), throwsFormatException);
      expect(() => FormulaParser.parse('Ca()2'), throwsFormatException);
      expect(() => FormulaParser.parse('H2O)'), throwsFormatException);
      expect(() => FormulaParser.parse('(H2O'), throwsFormatException);
      expect(() => FormulaParser.parse('2H2O'), throwsFormatException);
    });

    test('5f2. A group with no trailing multiplier counts as 1', () {
      // Mirrors the "no subscript means 1 atom" rule the source teaches.
      expect(FormulaParser.parse('Al2(SO4)').atomCounts, {
        'Al': 2,
        'S': 1,
        'O': 4,
      });
    });

    test('5g. Flat formulas are unchanged by the group support', () {
      expect(FormulaParser.parse('H2O').atomCounts, {'H': 2, 'O': 1});
      expect(FormulaParser.parse('C6H12O6').atomCounts, {
        'C': 6,
        'H': 12,
        'O': 6,
      });
      expect(FormulaParser.parse('KClO3').atomCounts, {
        'K': 1,
        'Cl': 1,
        'O': 3,
      });
      expect(FormulaParser.parse('C3H8').atomCounts, {'C': 3, 'H': 8});
    });
  });

  group('Subscript preservation under parenthesis support', () {
    test('5h. Balancing a grouped formula never edits the formula string', () {
      // Ca + H2O -> Ca(OH)2 + H2  (the Session 9 Imbalance Scanner item 4)
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('Ca')),
          Substance(formula: FormulaParser.parse('H2O')),
        ],
        products: [
          Substance(formula: FormulaParser.parse('Ca(OH)2')),
          Substance(formula: FormulaParser.parse('H2')),
        ],
      );

      final result = EquationBalancer.balance(eq);
      expect(result.success, true);
      final balanced = result.balancedEquation!;

      // Formula strings identical to the input.
      expect(balanced.reactants[0].formula.toString(), 'Ca');
      expect(balanced.reactants[1].formula.toString(), 'H2O');
      expect(balanced.products[0].formula.toString(), 'Ca(OH)2');
      expect(balanced.products[1].formula.toString(), 'H2');

      final counts = EquationValidator.countSide(balanced.products);
      expect(counts['Ca'], 1);
      expect(counts['O'], 2);
      expect(counts['H'], 4); // 2 H inside Ca(OH)2 + 2 H inside H2
      expect(EquationValidator.validate(balanced).isBalanced, true);
    });
  });

  group('Models and Atom Counting Tests', () {
    test('6. Atom counting', () {
      final f = FormulaParser.parse('H2O');
      final counts = f.atomCounts;
      expect(counts['H'], 2);
      expect(counts['O'], 1);
    });

    test('7. Coefficient multiplication', () {
      final f = FormulaParser.parse('H2O');
      final s = Substance(formula: f, coefficient: 3);
      final totals = s.totalAtomCounts;
      expect(totals['H'], 6);
      expect(totals['O'], 3);
    });

    test('8. Equation model', () {
      final eq = Equation(
        reactants: [Substance(formula: FormulaParser.parse('H2'))],
        products: [Substance(formula: FormulaParser.parse('H2O'))],
      );
      expect(eq.reactants.length, 1);
      expect(eq.products.length, 1);
    });

    test('9. Reactant totals & 10. Product totals', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('H2'), coefficient: 2),
          Substance(formula: FormulaParser.parse('O2'), coefficient: 1),
        ],
        products: [
          Substance(formula: FormulaParser.parse('H2O'), coefficient: 2),
        ],
      );
      final rCounts = EquationValidator.countSide(eq.reactants);
      final pCounts = EquationValidator.countSide(eq.products);

      expect(rCounts['H'], 4);
      expect(rCounts['O'], 2);

      expect(pCounts['H'], 4);
      expect(pCounts['O'], 2);
    });
  });

  group('Validation Tests', () {
    test('11. Balanced equation', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('H2'), coefficient: 2),
          Substance(formula: FormulaParser.parse('O2'), coefficient: 1),
        ],
        products: [
          Substance(formula: FormulaParser.parse('H2O'), coefficient: 2),
        ],
      );
      final result = EquationValidator.validate(eq);
      expect(result.isBalanced, true);
    });

    test('12. Unbalanced equation', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('H2')),
          Substance(formula: FormulaParser.parse('O2')),
        ],
        products: [Substance(formula: FormulaParser.parse('H2O'))],
      );
      final result = EquationValidator.validate(eq);
      expect(result.isBalanced, false);
    });

    test('13. Student coefficient validation', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('N2'), coefficient: 1),
          Substance(formula: FormulaParser.parse('H2'), coefficient: 3),
        ],
        products: [
          Substance(formula: FormulaParser.parse('NH3'), coefficient: 2),
        ],
      );
      final result = EquationValidator.validate(eq);
      expect(result.isBalanced, true);
    });

    test('19. Atom mismatch diagnostics', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('H2'), coefficient: 1),
          Substance(formula: FormulaParser.parse('O2'), coefficient: 1),
        ],
        products: [
          Substance(formula: FormulaParser.parse('H2O'), coefficient: 1),
        ],
      );
      final result = EquationValidator.validate(eq);
      expect(result.isBalanced, false);
      expect(result.errors.length, 1);
      expect(result.errors[0], '1 more O atom(s) on the left');
    });
  });

  group('Balancing Tests', () {
    test('14. Subscript preservation (MANDATORY)', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('H2')),
          Substance(formula: FormulaParser.parse('O2')),
        ],
        products: [Substance(formula: FormulaParser.parse('H2O'))],
      );

      final result = EquationBalancer.balance(eq);
      expect(result.success, true);
      final balanced = result.balancedEquation!;

      // Formulas must remain identically the same strings
      expect(balanced.reactants[0].formula.toString(), 'H2');
      expect(balanced.reactants[1].formula.toString(), 'O2');
      expect(balanced.products[0].formula.toString(), 'H2O');

      // But coefficients change
      expect(balanced.reactants[0].coefficient, 2);
      expect(balanced.reactants[1].coefficient, 1);
      expect(balanced.products[0].coefficient, 2);
    });

    test('15. Balancing algorithm / 16. Smallest integer ratio', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('CH4')),
          Substance(formula: FormulaParser.parse('O2')),
        ],
        products: [
          Substance(formula: FormulaParser.parse('CO2')),
          Substance(formula: FormulaParser.parse('H2O')),
        ],
      );
      final result = EquationBalancer.balance(eq);
      expect(result.success, true);
      final balanced = result.balancedEquation!;

      expect(balanced.reactants[0].coefficient, 1);
      expect(balanced.reactants[1].coefficient, 2);
      expect(balanced.products[0].coefficient, 1);
      expect(balanced.products[1].coefficient, 2);
    });

    test(
      '17. Invalid coefficient / 18. Invalid equation / 20. Balancing failure',
      () {
        expect(
          () => Substance(formula: FormulaParser.parse('H2'), coefficient: 0),
          throwsA(isA<AssertionError>()),
        );

        final eq = Equation(
          reactants: [Substance(formula: FormulaParser.parse('H2'))],
          products: [Substance(formula: FormulaParser.parse('O2'))],
        );
        final result = EquationBalancer.balance(eq);
        expect(result.success, false);
        expect(result.errorMessage != null, true);
      },
    );

    test('MANDATORY BALANCING TEST', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('H2')),
          Substance(formula: FormulaParser.parse('O2')),
        ],
        products: [Substance(formula: FormulaParser.parse('H2O'))],
      );
      final result = EquationBalancer.balance(eq);
      expect(result.success, true);
      final balanced = result.balancedEquation!;

      expect(balanced.reactants[0].coefficient, 2);
      expect(balanced.reactants[1].coefficient, 1);
      expect(balanced.products[0].coefficient, 2);

      final rCounts = EquationValidator.countSide(balanced.reactants);
      final pCounts = EquationValidator.countSide(balanced.products);

      expect(rCounts['H'], 4);
      expect(rCounts['O'], 2);
      expect(pCounts['H'], 4);
      expect(pCounts['O'], 2);

      expect(EquationValidator.validate(balanced).isBalanced, true);
    });

    test('ADDITIONAL EQUATIONS', () {
      final eq = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('N2')),
          Substance(formula: FormulaParser.parse('H2')),
        ],
        products: [Substance(formula: FormulaParser.parse('NH3'))],
      );
      final result = EquationBalancer.balance(eq);
      expect(result.success, true);

      final eq2 = Equation(
        reactants: [
          Substance(formula: FormulaParser.parse('Fe')),
          Substance(formula: FormulaParser.parse('O2')),
        ],
        products: [Substance(formula: FormulaParser.parse('Fe2O3'))],
      );
      final result2 = EquationBalancer.balance(eq2);
      expect(result2.success, true);
      expect(result2.balancedEquation!.reactants[0].coefficient, 4);
      expect(result2.balancedEquation!.reactants[1].coefficient, 3);
      expect(result2.balancedEquation!.products[0].coefficient, 2);
    });
  });
}
