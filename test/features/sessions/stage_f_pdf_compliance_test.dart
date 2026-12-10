import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';

void main() {
  group('Session 1 LEARN Latin-origin examples (PDF p. 1)', () {
    final examples =
        (SessionCatalog.sessionAt(1).learn.payload as LessonPayload).blocks
            .whereType<ExampleBlock>()
            .toList();

    test('1. The Au note no longer claims gold is silver', () {
      final au = examples.firstWhere((e) => e.formula == 'Au');

      expect(au.title, 'Au — Gold');
      expect(au.note, 'From the Latin Aurum. Ag is silver.');
      expect(au.note, isNot(contains('Au is silver')));
    });

    test('2. The sibling examples keep their printed contrasts', () {
      final notes = examples.map((e) => '${e.formula}::${e.note}').toList();

      expect(
        notes,
        contains('Na::From the Latin Natrium. N is nitrogen; Na is sodium.'),
      );
      expect(
        notes,
        contains('Fe::From the Latin Ferrum. F is fluorine; Fe is iron.'),
      );
      expect(notes, contains('Au::From the Latin Aurum. Ag is silver.'));
    });
  });

  group('Session 7 PLAY instruction (PDF p. 37)', () {
    final activity = SessionCatalog.sessionAt(7).play;

    test('1. The instruction promises only steps the activity performs', () {
      expect(activity.instruction, isNot(contains('Balance the equations')));
      // Stage G closed the five balance tasks, so the instruction now
      // truthfully describes both phases of the source's PLAY step.
      expect(
        activity.instruction,
        'Balance five equations, then test your understanding with ten '
        'questions.',
      );
    });

    test('2. The activity is the ten-item multiple-choice bank', () {
      final quiz = activity.payload as QuizPayload;

      expect(quiz.questions, hasLength(10));
      expect(quiz.rules.maxScore, 50);
    });
  });

  group('Session 10 SIMULATE source feedback (PDF p. 62)', () {
    final challenges =
        (SessionCatalog.sessionAt(10).simulate.payload as BalanceSimPayload)
            .challenges;

    test('1. All five challenges carry the printed success feedback', () {
      expect(challenges, hasLength(5));
      for (final c in challenges) {
        expect(c.correctFeedback.trim(), isNotEmpty);
      }
      expect(
        challenges.first.correctFeedback,
        'Excellent! Both sides have four hydrogen atoms and two oxygen atoms.',
      );
    });

    test('2. CV-02 survives intact on the potassium perchlorate challenge', () {
      final b5 = challenges.firstWhere((c) => c.id == 's10-b5');

      expect(b5.incorrectFeedback, contains('potassium'));
      expect(b5.incorrectFeedback, contains('chlorine'));
    });
  });

  group('Catalog shape (PDF pp. 1-63)', () {
    test('1. All forty activities are reachable', () {
      var total = 0;
      for (var i = 1; i <= 10; i++) {
        final session = SessionCatalog.sessionAt(i);
        expect(session.activities, hasLength(4), reason: 'session $i');
        total += session.activities.length;
      }
      expect(total, 40);
    });
  });
}
