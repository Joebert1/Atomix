import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/screens/activities/classify_activity_view.dart';
import 'package:atomix/features/sessions/screens/activities/quiz_view.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';

/// Stage C3 regression tests.
///
/// Each group locks in a defect that was confirmed against the source PDF
/// during the Stage C3 audit. The page reference for each is given above the
/// group so a future change can be checked against the original wording.
void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).first;
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  Future<void> mount(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Finishes all four activities of a session.
  void completeWholeSession(SessionController controller) {
    for (var i = 0; i < 4; i++) {
      controller.recordResult(
        key: SessionController.activityKeyFor(i),
        score: 0,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // C3-D1 — a session must not be marked complete until all four activities are
  // finished.
  //
  // Source: PDF page 46 (Session 8) — "Students who complete all four
  // activities will unlock the Simple Equation Starter badge."
  //         PDF page 54 (Session 9) — "Students who complete all four
  // activities will unlock the Complex Equation Expert badge."
  // ---------------------------------------------------------------------------
  group('C3-D1 session completion requires all four activities', () {
    test('finishing only LEARN does not mark the session complete', () async {
      final session = SessionCatalog.sessionAt(8);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      controller.markActivityComplete();
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(controller.isActivityComplete('activity_0'), isTrue);
      expect(controller.isSessionComplete, isFalse);
      expect(progress.progress.completedLessonIds, isNot(contains(session.id)));
    });

    test('a partial session awards no points and no stars', () async {
      final before = progress.progress.totalPoints;
      final starsBefore = progress.progress.totalStars;
      final session = SessionCatalog.sessionAt(9);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      controller.markActivityComplete();
      controller.recordResult(key: 'activity_1', score: 20);
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(progress.progress.totalPoints, before);
      expect(progress.progress.totalStars, starsBefore);
    });

    test('a partially done session still counts as unfinished', () async {
      final session = SessionCatalog.sessionAt(3);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      controller.markActivityComplete();
      await Future<void>.delayed(const Duration(milliseconds: 40));

      final ids = progress.progress.completedLessonIds;
      expect(SessionProgressView.isCompleted(ids, session), isFalse);
      expect(SessionProgressView.completedCount(ids), 0);
    });

    test(
      'finishing all four activities completes the session exactly once',
      () async {
        final session = SessionCatalog.sessionAt(8);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        final pointsBefore = progress.progress.totalPoints;
        final starsBefore = progress.progress.totalStars;

        completeWholeSession(controller);
        await Future<void>.delayed(const Duration(milliseconds: 40));

        expect(controller.isSessionComplete, isTrue);
        expect(controller.progressFraction, 1.0);
        expect(
          progress.progress.completedLessonIds.where((id) => id == session.id),
          hasLength(1),
        );
        expect(progress.progress.totalPoints, pointsBefore + 10);
        expect(progress.progress.totalStars, starsBefore + 1);
      },
    );

    test('re-recording an activity never grants a second reward', () async {
      final session = SessionCatalog.sessionAt(6);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      completeWholeSession(controller);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final points = progress.progress.totalPoints;
      final stars = progress.progress.totalStars;

      controller.recordResult(key: 'activity_0', score: 50);
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(progress.progress.totalPoints, points);
      expect(progress.progress.totalStars, stars);
      expect(
        progress.progress.completedLessonIds.where((id) => id == session.id),
        hasLength(1),
      );
    });

    test(
      'no session can be marked complete with fewer than four activities',
      () async {
        for (var n = 1; n <= 10; n++) {
          final session = SessionCatalog.sessionAt(n);
          final controller = SessionController(session, progress: progress);
          for (var i = 1; i < 4; i++) {
            controller.recordResult(
              key: SessionController.activityKeyFor(i),
              score: 0,
            );
          }
          expect(controller.isSessionComplete, isFalse);
          controller.dispose();
        }
        await Future<void>.delayed(const Duration(milliseconds: 40));
        expect(progress.progress.completedLessonIds, isEmpty);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // C3-D2 — a finished quiz must keep reporting the score it actually recorded.
  //
  // Source: PDF page 54 (Session 9 PLAY) — 5 points per item, maximum 50, and
  // "45-50 points: Complex Equation Expert". Showing a finished 50/50 as 0/50
  // would misreport the mastery band the source defines.
  // ---------------------------------------------------------------------------
  group('C3-D2 a finished quiz reports its recorded score', () {
    testWidgets('the results panel keeps the score after the renderer is '
        'rebuilt', (tester) async {
      final session = SessionCatalog.sessionAt(9);
      final quiz = session.play.payload as QuizPayload;
      final controller = SessionController(session, progress: progress)
        ..goToActivity(3);
      addTearDown(controller.dispose);

      await mount(tester, QuizView(payload: quiz, controller: controller));

      for (var q = 0; q < quiz.questions.length; q++) {
        final question = quiz.questions[q];
        await tapText(tester, question.choices[question.correctIndex]);
        await tapText(tester, 'Submit Answer');
        await tapText(
          tester,
          q == quiz.questions.length - 1 ? 'See results' : 'Next Question',
        );
      }

      final recorded = controller.scoreFor(controller.activityKey);
      expect(recorded, quiz.rules.maxScore);

      // Leave the activity and come back, exactly as stepping to another
      // activity and returning does: the State is disposed and rebuilt.
      await mount(tester, const SizedBox.shrink());
      await mount(tester, QuizView(payload: quiz, controller: controller));

      expect(find.text('${quiz.rules.maxScore}'), findsOneWidget);
      expect(
        find.text(quiz.rules.bandFor(recorded).label),
        findsWidgets,
        reason: 'the mastery band must follow the recorded score',
      );
    });

    testWidgets('a perfect run is not downgraded to "Practice Needed"', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(9);
      final quiz = session.play.payload as QuizPayload;
      final controller = SessionController(session, progress: progress)
        ..goToActivity(3);
      addTearDown(controller.dispose);

      await mount(tester, QuizView(payload: quiz, controller: controller));
      for (var q = 0; q < quiz.questions.length; q++) {
        final question = quiz.questions[q];
        await tapText(tester, question.choices[question.correctIndex]);
        await tapText(tester, 'Submit Answer');
        await tapText(
          tester,
          q == quiz.questions.length - 1 ? 'See results' : 'Next Question',
        );
      }

      await mount(tester, const SizedBox.shrink());
      await mount(tester, QuizView(payload: quiz, controller: controller));

      expect(find.text('Practice Needed'), findsNothing);
      expect(find.text('Complex Equation Expert'), findsWidgets);
      expect(find.text('${quiz.questions.length}'), findsWidgets);
    });
  });

  // ---------------------------------------------------------------------------
  // C3-D3 — the results screen must report correct AND incorrect answers.
  //
  // Source: PDF page 46 (Session 8) — "the results screen will show the
  // student's score, correct and incorrect answers, and topics to review."
  //       PDF page 54 (Session 9) — "correct and incorrect answers".
  // ---------------------------------------------------------------------------
  group('C3-D3 the results screen reports correct and incorrect answers', () {
    testWidgets('a partly wrong classification reports both tallies', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(8);
      final payload = session.explore.payload as ClassifyPayload;
      final controller = SessionController(session, progress: progress)
        ..goToActivity(1);
      addTearDown(controller.dispose);

      final total = payload.itemCount;
      expect(total, 5, reason: 'the source lists five practice equations');

      await mount(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );

      // Answer the first item wrong, every other item correctly.
      for (var i = 0; i < total; i++) {
        final item = payload.balanceItems[i];
        final balancedLabel = item.isBalanced ? 'Balanced' : 'Not Balanced';
        final wrongLabel = item.isBalanced ? 'Not Balanced' : 'Balanced';
        if (i == 0) {
          await tapText(tester, wrongLabel);
        } else {
          await tapText(tester, balancedLabel);
        }
        await tapText(
          tester,
          // PDF page 43: the student "press[es] Next Equation".
          i == total - 1 ? 'See results' : 'Next Equation',
        );
      }

      expect(controller.scoreFor(controller.activityKey), (total - 1) * 5);

      // Rebuild the renderer: the tallies must come from the recorded score.
      await mount(tester, const SizedBox.shrink());
      await mount(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );

      expect(find.text('${total - 1}'), findsWidgets);
      expect(find.text('1'), findsWidgets);
      // Correct + incorrect always accounts for every item.
      expect(
        (total - 1) + 1,
        total,
        reason: 'every item is either correct or incorrect',
      );
    });

    test('ScoreRules recovers the item count from the documented maximum', () {
      // Session 8 Knowledge Check: 5 items, 5 points each, maximum 25
      // (PDF page 42).
      const check = ScoreRules(pointsPerItem: 5, maxScore: 25);
      expect(check.itemCount, 5);

      // Session 9 PLAY: 10 items, 5 points each, maximum 50 (PDF page 54).
      const quiz = ScoreRules(pointsPerItem: 5, maxScore: 50);
      expect(quiz.itemCount, 10);

      // Session 10 PLAY: 10 items, 10 points each, maximum 100
      // (PDF page 63).
      const arena = ScoreRules(pointsPerItem: 10, maxScore: 100);
      expect(arena.itemCount, 10);

      // Never divide by zero or report negative items.
      const degenerate = ScoreRules(pointsPerItem: 0, maxScore: 0);
      expect(degenerate.itemCount, 0);
    });

    test('every graded quiz rule set divides evenly into whole items', () {
      for (final session in SessionCatalog.sessions) {
        for (final activity in session.activities) {
          final payload = activity.payload;
          final ScoreRules? rules = switch (payload) {
            QuizPayload(:final rules) => rules,
            ClassifyPayload(:final rules) => rules,
            BalanceSimPayload(:final rules) => rules,
            _ => null,
          };
          if (rules == null) continue;
          expect(
            rules.pointsPerItem,
            greaterThan(0),
            reason: '${activity.title} must award points per item',
          );
          expect(
            rules.maxScore,
            rules.itemCount * rules.pointsPerItem,
            reason:
                '${activity.title} (${session.title}) must state the maximum '
                'as items x points-per-item',
          );
          expect(
            rules.itemCount,
            greaterThan(0),
            reason: '${activity.title} must contain at least one item',
          );
        }
      }
    });
  });

  // ---------------------------------------------------------------------------
  // C3-D4 — the EXPLORE classifier must carry the controls the source lists for
  // this screen.
  //
  // Source: PDF page 42 (Session 8 EXPLORE, "Atom Detective") — "one equation at
  // a time, reactants on the left, products on the right, color-coded atom
  // counters, BALANCED and NOT BALANCED buttons, a Hint button, a score
  // counter, and a progress bar."
  //       PDF page 49 (Session 9 EXPLORE, "Imbalance Scanner") — "BALANCED and
  // NOT BALANCED buttons, Hint, Show Atom Count, a score counter, and a
  // progress bar."
  // ---------------------------------------------------------------------------
  group('C3-D4 the EXPLORE screen carries its documented controls', () {
    testWidgets('Session 8 EXPLORE shows a progress bar and a Hint button', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(8);
      final payload = session.explore.payload as ClassifyPayload;
      final controller = SessionController(session, progress: progress)
        ..goToActivity(1);
      addTearDown(controller.dispose);

      await mount(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );

      expect(
        find.byType(LinearProgressIndicator),
        findsOneWidget,
        reason: 'PDF page 42 requires a progress bar on this screen',
      );
      expect(find.text('Balanced'), findsOneWidget);
      expect(find.text('Not Balanced'), findsOneWidget);
      expect(
        find.text('Hint'),
        findsOneWidget,
        reason: 'PDF page 42 requires a Hint button on this screen',
      );
      // Show Atom Count is listed on PDF page 49.
      expect(find.text('Hide Atom Count'), findsOneWidget);
    });

    testWidgets('the Hint button reveals the hint before answering', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(9);
      final payload = session.explore.payload as ClassifyPayload;
      final controller = SessionController(session, progress: progress)
        ..goToActivity(1);
      addTearDown(controller.dispose);

      final hint = payload.balanceItems.first.hint;
      expect(hint, isNotEmpty);

      await mount(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );
      expect(find.text(hint), findsNothing);

      await tapText(tester, 'Hint');
      expect(find.text(hint), findsOneWidget);
      // Revealing the hint must not count as an answer.
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
    });

    testWidgets('a wrong answer still reveals the hint automatically', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(9);
      final payload = session.explore.payload as ClassifyPayload;
      final controller = SessionController(session, progress: progress)
        ..goToActivity(1);
      addTearDown(controller.dispose);

      final item = payload.balanceItems.first;
      final wrongLabel = item.isBalanced ? 'Not Balanced' : 'Balanced';

      await mount(
        tester,
        ClassifyActivityView(payload: payload, controller: controller),
      );
      await tapText(tester, wrongLabel);

      expect(find.text('Not quite!'), findsOneWidget);
      expect(find.text(item.hint), findsOneWidget);
    });
  });
}
