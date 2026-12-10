import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/quiz/state/quiz_controller.dart';

void main() {
  group('Quiz Business Logic Tests', () {
    late QuizController controller;

    setUp(() {
      controller = QuizController();
    });

    test('1. Question bank contains exactly 10 questions', () {
      expect(controller.totalQuestions, 10);
    });

    test('2. Question loads correctly', () {
      expect(controller.currentQuestion, isNotNull);
      expect(controller.currentQuestion.choices.isNotEmpty, true);
    });

    test('3 & 4. Answer selection and only one selected', () {
      controller.selectAnswer(0);
      expect(controller.currentSelectedAnswer, 0);

      controller.selectAnswer(1);
      expect(controller.currentSelectedAnswer, 1);
    });

    test('7. Submit unanswered question', () {
      final success = controller.submitAnswer();
      expect(success, false);
      expect(controller.currentIndex, 0); // did not move
    });

    test('5 & 16. Question navigation & state isolation', () {
      controller.selectAnswer(1);
      controller.submitAnswer();

      expect(controller.currentIndex, 1);
      expect(controller.currentSelectedAnswer, null); // should not leak
    });

    test('8 & 9 & 10. Score calculation', () {
      for (int i = 0; i < controller.totalQuestions; i++) {
        // Answer correctly for even questions, incorrectly for odd
        if (i % 2 == 0) {
          controller.selectAnswer(
            controller.currentQuestion.correctChoiceIndex,
          );
        } else {
          int wrong =
              (controller.currentQuestion.correctChoiceIndex + 1) %
              controller.currentQuestion.choices.length;
          controller.selectAnswer(wrong);
        }
        controller.submitAnswer();
      }
      expect(controller.score, 5);
    });

    test('11 & 12. Completion after 10 questions & Final Results', () {
      for (int i = 0; i < controller.totalQuestions; i++) {
        controller.selectAnswer(0);
        controller.submitAnswer();
      }
      expect(controller.isCompleted, true);
      expect(controller.state, QuizState.completed);
    });

    test('13. Review correctness', () {
      for (int i = 0; i < controller.totalQuestions; i++) {
        controller.selectAnswer(0);
        controller.submitAnswer();
      }
      controller.beginReview();
      expect(controller.isReviewing, true);

      controller.goToReviewQuestion(5);
      expect(controller.currentIndex, 5);
    });

    test('14. Reset/retake', () {
      controller.selectAnswer(0);
      controller.submitAnswer();

      controller.resetQuiz();

      expect(controller.currentIndex, 0);
      expect(controller.currentSelectedAnswer, null);
      expect(controller.state, QuizState.active);
      expect(controller.score, 0);
    });

    test('15. Chemistry-engine-backed question', () {
      // Look for balancing equations category
      final eqQuestion = controller
          .currentQuestion; // Assuming first question is equation-based, we built it that way.
      expect(eqQuestion.category, 'BALANCING EQUATIONS');
      // The answer choices are string representations of equations.
      expect(eqQuestion.choices[eqQuestion.correctChoiceIndex], isNotNull);
    });
  });
}
