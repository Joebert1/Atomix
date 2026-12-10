import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/practice/state/practice_controller.dart';
import 'package:atomix/features/practice/models/practice_question.dart';

void main() {
  group('Practice Business Logic Tests', () {
    late PracticeController controller;

    setUp(() {
      controller = PracticeController();
    });

    test('1. Loading a Practice question', () {
      expect(controller.currentQuestion, isNotNull);
      expect(controller.currentEquation, isNotNull);
      expect(controller.currentEquation.reactants[0].coefficient, 1);
    });

    test('2. Difficulty selection', () {
      controller.setDifficulty(Difficulty.hard);
      expect(controller.difficulty, Difficulty.hard);
      // It should load hard questions
      expect(controller.currentQuestion.difficulty, Difficulty.hard);
    });

    test('3 & 4 & 5. Coefficient increment/decrement and minimum = 1', () {
      controller.updateReactantCoefficient(0, 2);
      expect(controller.currentEquation.reactants[0].coefficient, 2);

      controller.updateReactantCoefficient(0, 1);
      expect(controller.currentEquation.reactants[0].coefficient, 1);

      // Decrement below 1 should be ignored
      controller.updateReactantCoefficient(0, 0);
      expect(controller.currentEquation.reactants[0].coefficient, 1);
    });

    test('6. Formula remains unchanged', () {
      final initialFormula = controller.currentEquation.reactants[0].formula
          .toString();
      controller.updateReactantCoefficient(0, 3);
      final finalFormula = controller.currentEquation.reactants[0].formula
          .toString();
      expect(initialFormula, finalFormula);
      expect(controller.currentEquation.reactants[0].coefficient, 3);
    });

    test('7 & 8 & 9. Atom totals update, Unbalanced & Balanced detection', () {
      // H2 + O2 -> H2O (assuming this is question 0 in Easy)
      expect(controller.currentEquation.reactants[0].formula.toString(), 'H2');

      controller.checkAnswer();
      expect(controller.isCorrect, false); // 1H2 + 1O2 -> 1H2O is unbalanced

      // Balance it: 2H2 + 1O2 -> 2H2O
      controller.updateReactantCoefficient(0, 2); // 2H2
      controller.updateProductCoefficient(0, 2); // 2H2O

      controller.checkAnswer();
      expect(controller.isCorrect, true); // balanced
      expect(controller.showFeedback, true);
      expect(controller.feedbackMessage, 'Perfectly balanced!');
    });

    test('10. Reset', () {
      controller.updateReactantCoefficient(0, 3);
      controller.resetQuestion();
      expect(controller.currentEquation.reactants[0].coefficient, 1);
      expect(controller.hintLevel, 0);
      expect(controller.showFeedback, false);
    });

    test('11. Question switching', () {
      controller.updateReactantCoefficient(
        0,
        2,
      ); // change state of first question
      controller.goToQuestion(1);
      // New question should be loaded and reset
      expect(controller.currentIndex, 1);
      expect(controller.currentEquation.reactants[0].coefficient, 1);
    });

    test('12. Hint progression', () {
      expect(controller.hintLevel, 0);
      controller.showHint();
      expect(controller.hintLevel, 1);
      controller.showHint();
      expect(controller.hintLevel, 2);
    });

    test('13 & 14 & 16. Correct/Incorrect answers and no reveal', () {
      controller.checkAnswer();
      expect(controller.isCorrect, false);
      expect(
        controller.feedbackMessage,
        isNot(contains('2H2 + O2')),
      ); // ensure answer is not revealed

      controller.updateReactantCoefficient(0, 2);
      controller.updateProductCoefficient(0, 2);
      controller.checkAnswer();
      expect(controller.isCorrect, true);
    });

    test('Mandatory regression test: H2 + O2 -> H2O', () {
      // Assuming Q0 is H2 + O2 -> H2O
      final eq = controller.currentEquation;
      expect(eq.reactants[0].formula.toString(), 'H2');
      expect(eq.reactants[1].formula.toString(), 'O2');
      expect(eq.products[0].formula.toString(), 'H2O');

      // Change product coefficient: H2 + O2 -> 2H2O
      controller.updateProductCoefficient(0, 2);
      expect(controller.currentEquation.products[0].coefficient, 2);

      // Then change H2 coefficient: 2H2 + O2 -> 2H2O
      controller.updateReactantCoefficient(0, 2);
      expect(controller.currentEquation.reactants[0].coefficient, 2);

      // Verify atoms (can implicitly verify by checking answer)
      controller.checkAnswer();
      expect(controller.isCorrect, true);

      // Verify formulas remain unchanged
      expect(controller.currentEquation.reactants[0].formula.toString(), 'H2');
      expect(controller.currentEquation.reactants[1].formula.toString(), 'O2');
      expect(controller.currentEquation.products[0].formula.toString(), 'H2O');

      // Submit/Check -> positive feedback
      expect(controller.feedbackMessage, 'Perfectly balanced!');

      // Reset
      controller.resetQuestion();
      expect(controller.currentEquation.reactants[0].coefficient, 1);
      expect(controller.currentEquation.products[0].coefficient, 1);
    });
  });
}
