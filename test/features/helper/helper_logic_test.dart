import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/helper/repositories/helper_repository.dart';
import 'package:atomix/features/helper/services/helper_service.dart';

void main() {
  group('HelperRepository Tests', () {
    test('1. Exact match finds correct answer', () {
      final answer = HelperRepository.search('What is a chemical equation?');
      expect(answer, contains('representation of a chemical reaction'));
    });

    test('2. Case insensitive exact match', () {
      final answer = HelperRepository.search('what is a coefficient?');
      expect(answer, contains('large number'));
    });

    test('3. Keyword match for reactant', () {
      final answer = HelperRepository.search('tell me about the left side');
      expect(answer, contains('starting substances'));
    });

    test('4. Keyword match for product', () {
      final answer = HelperRepository.search('tell me about products');
      expect(answer, contains('substances formed'));
    });

    test('5. Keyword match for subscript', () {
      final answer = HelperRepository.search('small bottom number');
      expect(answer, contains('small number written below'));
    });

    test('6. Keyword match for counting atoms', () {
      final answer = HelperRepository.search('how to count total');
      expect(answer, contains('multiply the coefficient'));
    });

    test('7. Keyword match for why not change subscripts', () {
      final answer = HelperRepository.search('why change subscript');
      expect(answer, contains('changes the actual chemical identity'));
    });

    test('8. Keyword match for conservation of mass', () {
      final answer = HelperRepository.search('law of conservation');
      expect(answer, contains('matter cannot be created or destroyed'));
    });

    test('9. Fallback response for empty query', () {
      final answer = HelperRepository.search('');
      expect(answer, equals(HelperRepository.fallbackAnswer));
    });

    test('10. Fallback response for unknown query', () {
      final answer = HelperRepository.search('how do I make gold?');
      expect(answer, equals(HelperRepository.fallbackAnswer));
    });
  });

  group('HelperService Equation Tests', () {
    test('11. Parses valid equation with arrow', () {
      final result = HelperService.processQuery('H2 + O2 -> H2O');
      expect(result, contains('not balanced'));
    });

    test('12. Parses valid equation with equals', () {
      final result = HelperService.processQuery('H2 + O2 = H2O');
      expect(result, contains('not balanced'));
    });

    test('13. Parses valid equation with unicode arrow', () {
      final result = HelperService.processQuery('H2 + O2 \u2192 H2O');
      expect(result, contains('not balanced'));
    });

    test('14. Mandatory regression: 1H2 + 1O2 -> 1H2O is unbalanced', () {
      final result = HelperService.processQuery(
        '1H2 + 1O2 -> 1H2O',
        hintLevel: 1,
      );
      expect(
        result,
        equals(
          'The equation is not balanced yet. Try counting the atoms on both sides.',
        ),
      );
    });

    test('15. Mandatory regression: 2H2 + 1O2 -> 2H2O is balanced', () {
      final result = HelperService.processQuery('2H2 + 1O2 -> 2H2O');
      expect(result, equals('Great job! The equation is balanced.'));
    });

    test('16. Hint level 1 provides general guidance', () {
      final result = HelperService.processQuery(
        '1H2 + 1O2 -> 1H2O',
        hintLevel: 1,
      );
      expect(
        result,
        equals(
          'The equation is not balanced yet. Try counting the atoms on both sides.',
        ),
      );
    });

    test(
      '17. Hint level 2 identifies unbalanced element and counts (Oxygen)',
      () {
        final result = HelperService.processQuery(
          '1H2 + 2O2 -> 1H2O',
          hintLevel: 2,
        );
        expect(result, contains('Look closely at O'));
        expect(result, contains('4 on the left and 1 on the right'));
      },
    );

    test('18. Hint level 3 directs coefficient adjustment', () {
      final result = HelperService.processQuery(
        '1H2 + 2O2 -> 1H2O',
        hintLevel: 3,
      );
      expect(result, contains('adjust the coefficients'));
      expect(result, contains('O atoms are unbalanced'));
      expect(result, contains('Left: 4, Right: 1'));
    });

    test('19. Handles equations with spacing issues', () {
      final result = HelperService.processQuery('H2+O2->H2O');
      expect(result, contains('not balanced'));
    });

    test('20. Falls back to repository if equation missing products', () {
      final result = HelperService.processQuery('H2 + O2 -> ');
      expect(result, equals(HelperRepository.fallbackAnswer));
    });

    test('21. Falls back to repository if equation missing reactants', () {
      final result = HelperService.processQuery(' -> H2O');
      expect(result, equals(HelperRepository.fallbackAnswer));
    });

    test('22. Falls back to repository if equation has invalid substances', () {
      final result = HelperService.processQuery('apple + banana -> fruit');
      expect(result, equals(HelperRepository.fallbackAnswer));
    });
  });
}
