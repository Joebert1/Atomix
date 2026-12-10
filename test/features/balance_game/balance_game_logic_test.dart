import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/balance_game/state/balance_game_controller.dart';
import 'package:atomix/features/balance_game/models/balance_game_challenge.dart';

void main() {
  group('Balance Game Business Logic Tests', () {
    late BalanceGameController controller;

    setUp(() {
      controller = BalanceGameController();
    });

    test(
      '1 & 2. Challenge repository contains valid challenges & difficulty',
      () {
        expect(controller.totalChallenges, 10); // Easy by default
        controller.setDifficulty(Difficulty.expert);
        expect(controller.totalChallenges, 10); // Expert
      },
    );

    test('3 & 4. Challenge loading & Difficulty selection', () {
      expect(controller.currentChallenge, isNotNull);
      expect(controller.currentEquation, isNotNull);
      // All coefficients should initialize to 1
      expect(controller.currentEquation.reactants[0].coefficient, 1);
    });

    test('5, 6, 7. Coefficient controls and min = 1', () {
      controller.updateReactantCoefficient(0, 2);
      expect(controller.currentEquation.reactants[0].coefficient, 2);

      controller.updateReactantCoefficient(0, 1);
      expect(controller.currentEquation.reactants[0].coefficient, 1);

      controller.updateReactantCoefficient(0, 0); // Invalid, should ignore
      expect(controller.currentEquation.reactants[0].coefficient, 1);
    });

    test('8. Formula immutability', () {
      final initialFormula = controller.currentEquation.reactants[0].formula
          .toString();
      controller.updateReactantCoefficient(0, 5);
      final finalFormula = controller.currentEquation.reactants[0].formula
          .toString();
      expect(initialFormula, finalFormula);
      expect(controller.currentEquation.reactants[0].coefficient, 5);
    });

    test(
      '9, 10, 11, 12, 16. Atom comparison, unbalanced/balanced, scale state',
      () {
        // Assuming first challenge is H2 + O2 -> H2O (from our base list)
        expect(
          controller.currentEquation.reactants[0].formula.toString(),
          'H2',
        );

        controller.checkBalance();
        expect(controller.isBalanced, false);

        // Balance it: 2H2 + O2 -> 2H2O
        controller.updateReactantCoefficient(0, 2);
        controller.updateProductCoefficient(0, 2);

        controller.checkBalance();
        expect(controller.isBalanced, true);
        expect(controller.showFeedback, true);
        expect(controller.feedbackMessage, 'Balanced!');
      },
    );

    test('13. Hint progression', () {
      expect(controller.hintLevel, 0);
      controller.showHint();
      expect(controller.hintLevel, 1);
    });

    test('14. Reset', () {
      controller.updateReactantCoefficient(0, 4);
      controller.resetChallenge();
      expect(controller.currentEquation.reactants[0].coefficient, 1);
    });

    test('15, 17, 18. Challenge progression and session score', () {
      // Balance first challenge
      controller.updateReactantCoefficient(0, 2);
      controller.updateProductCoefficient(0, 2);
      controller.checkBalance();

      expect(controller.isBalanced, true);
      expect(controller.score, 10); // Base score for 0 hints

      // Next challenge
      controller.nextChallenge();
      expect(controller.currentIndex, 1);
      expect(controller.isBalanced, false);
    });

    test('20. Mandatory regression: H2 + O2 -> H2O', () {
      // Check initial state
      final eq = controller.currentEquation;
      expect(eq.reactants[0].formula.toString(), 'H2');
      expect(eq.reactants[1].formula.toString(), 'O2');
      expect(eq.products[0].formula.toString(), 'H2O');
      expect(controller.isBalanced, false);

      // Student sets 2H2 + O2 -> 2H2O
      controller.updateReactantCoefficient(0, 2);
      controller.updateProductCoefficient(0, 2);
      controller.checkBalance();

      // Verify success
      expect(controller.isBalanced, true);

      // Verify formulas remain locked
      expect(controller.currentEquation.reactants[0].formula.toString(), 'H2');
      expect(controller.currentEquation.reactants[1].formula.toString(), 'O2');
      expect(controller.currentEquation.products[0].formula.toString(), 'H2O');
    });
  });
}
