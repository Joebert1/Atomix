import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/mini_games/state/count_atoms_controller.dart';
import 'package:atomix/features/mini_games/state/coefficient_challenge_controller.dart';
import 'package:atomix/features/mini_games/state/reaction_match_controller.dart';
import 'package:atomix/features/mini_games/state/fix_equation_controller.dart';
import 'package:atomix/chemistry/models/substance.dart';
import 'package:atomix/chemistry/parser/formula_parser.dart';

void main() {
  group('Mini-Games Logic Tests', () {
    group('Count Atoms', () {
      test('Initial state is correct', () {
        final controller = CountAtomsController();
        expect(controller.currentIndex, 0);
        expect(controller.score, 0);
        expect(controller.hasSubmitted, isFalse);
        expect(controller.selectedChoiceIndex, isNull);
        expect(controller.totalQuestions, greaterThan(0));
      });

      test('Selecting an answer updates state', () {
        final controller = CountAtomsController();
        controller.selectAnswer(1);
        expect(controller.selectedChoiceIndex, 1);
      });

      test('Submitting correct answer increases score', () {
        final controller = CountAtomsController();
        final correctIdx = controller.currentQuestion.correctChoiceIndex;
        controller.selectAnswer(correctIdx);
        expect(controller.submitAnswer(), isTrue);
        expect(controller.isCorrect, isTrue);
        expect(controller.score, 1);
      });

      test('Submitting incorrect answer does not increase score', () {
        final controller = CountAtomsController();
        final correctIdx = controller.currentQuestion.correctChoiceIndex;
        final wrongIdx = correctIdx == 0 ? 1 : 0;
        controller.selectAnswer(wrongIdx);
        controller.submitAnswer();
        expect(controller.isCorrect, isFalse);
        expect(controller.score, 0);
      });

      test('Cannot select or submit after submitting', () {
        final controller = CountAtomsController();
        controller.selectAnswer(0);
        controller.submitAnswer();
        expect(controller.hasSubmitted, isTrue);

        controller.selectAnswer(1);
        expect(controller.selectedChoiceIndex, 0); // Unchanged

        expect(controller.submitAnswer(), isFalse);
      });
    });

    group('Coefficient Challenge', () {
      test('Initial state is correct, coefficients set to 1', () {
        final controller = CoefficientChallengeController();
        expect(controller.currentIndex, 0);
        expect(controller.score, 0);
        for (var r in controller.currentEquation.reactants) {
          expect(r.coefficient, 1);
        }
        for (var p in controller.currentEquation.products) {
          expect(p.coefficient, 1);
        }
      });

      test('Updating coefficients creates a new equation (immutability)', () {
        final controller = CoefficientChallengeController();
        final initialEquation = controller.currentEquation;

        controller.updateReactantCoefficient(0, 2);

        expect(initialEquation, isNot(equals(controller.currentEquation)));
        expect(controller.currentEquation.reactants[0].coefficient, 2);

        // Cannot update below 1
        controller.updateReactantCoefficient(0, 0);
        expect(controller.currentEquation.reactants[0].coefficient, 2);
      });

      test('Submitting checks balance and updates score', () {
        final controller = CoefficientChallengeController();
        // Since challenges might be different, let's just test that submit works
        // Either it's correct or incorrect
        controller.submitAnswer();
        expect(controller.hasSubmitted, isTrue);
        if (controller.isCorrect) {
          expect(controller.score, 1);
          expect(controller.feedbackMessage, 'Balanced!');
        } else {
          expect(controller.score, 0);
          expect(controller.feedbackMessage, isNotEmpty);
        }
      });
    });

    group('Reaction Match', () {
      test('Initial state is correct', () {
        final controller = ReactionMatchController();
        expect(controller.cards.length, 8); // 4 pairs
        expect(controller.matchedPairIds, isEmpty);
        expect(controller.score, 0);
        expect(controller.firstSelectedIdx, isNull);
        expect(controller.isCompleted, isFalse);
      });

      test(
        'Selecting two matching cards increases score and adds to matches',
        () {
          final controller = ReactionMatchController();

          // Find a matching pair manually
          final card0 = controller.cards[0];
          final matchIdx = controller.cards.indexWhere(
            (c) => c.pairId == card0.pairId && c.isReactant != card0.isReactant,
          );

          controller.selectCard(0);
          expect(controller.firstSelectedIdx, 0);

          controller.selectCard(matchIdx);
          expect(controller.firstSelectedIdx, isNull);
          expect(controller.matchedPairIds, contains(card0.pairId));
          expect(controller.score, 10);
        },
      );

      test('Selecting mismatched cards decreases score', () {
        final controller = ReactionMatchController();

        // Find mismatched cards
        final card0 = controller.cards[0];
        final mismatchIdx = controller.cards.indexWhere(
          (c) => c.pairId != card0.pairId,
        );

        controller.selectCard(0);
        controller.selectCard(mismatchIdx);

        expect(controller.matchedPairIds, isEmpty);
        expect(controller.score, 0); // 0 because it's clamped to 0
      });

      test('Cannot select same card twice', () {
        final controller = ReactionMatchController();
        controller.selectCard(0);
        controller.selectCard(0);
        expect(
          controller.firstSelectedIdx,
          0,
        ); // Still waiting for second distinct card
      });
    });

    group('Fix Equation', () {
      test('Initial state is correct', () {
        final controller = FixEquationController();
        expect(controller.currentIndex, 0);
        expect(controller.score, 0);
        expect(controller.selectedChoiceIndex, isNull);
      });

      test('Select and submit correct answer', () {
        final controller = FixEquationController();
        final correctIdx = controller.currentQuestion.correctChoiceIndex;

        controller.selectAnswer(correctIdx);
        controller.submitAnswer();

        expect(controller.isCorrect, isTrue);
        expect(controller.score, 10);
      });

      test('Reset game resets all state', () {
        final controller = FixEquationController();
        controller.selectAnswer(0);
        controller.submitAnswer();
        controller.resetGame();

        expect(controller.currentIndex, 0);
        expect(controller.score, 0);
        expect(controller.selectedChoiceIndex, isNull);
        expect(controller.hasSubmitted, isFalse);
      });
    });

    group('Chemistry Subscript Immutability (Engine Validation)', () {
      test('Substance total atoms counts correctly', () {
        final formula = FormulaParser.parse('H2O');
        final substance = Substance(formula: formula, coefficient: 3);
        final counts = substance.totalAtomCounts;

        expect(counts['H'], 6);
        expect(counts['O'], 3);

        // Can change coefficient but NOT formula
        final newSubstance = substance.copyWith(coefficient: 5);
        expect(newSubstance.totalAtomCounts['H'], 10);

        // The original formula subscripts are unmodified
        expect(newSubstance.formula.parts.first.subscript, 2);
      });
    });
  });
}
