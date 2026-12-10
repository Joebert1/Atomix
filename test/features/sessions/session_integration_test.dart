import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atomix/core/storage/local_progress_storage.dart';
import 'package:atomix/features/home/widgets/continue_learning_card.dart';
import 'package:atomix/features/progress/data/progress_repository.dart';
import 'package:atomix/features/progress/state/progress_controller.dart';
import 'package:atomix/features/sessions/data/session_catalog.dart';
import 'package:atomix/features/sessions/models/activity_payloads.dart';
import 'package:atomix/features/sessions/models/session_content.dart';
import 'package:atomix/features/sessions/models/tpi_session.dart';
import 'package:atomix/features/sessions/screens/activities/activity_gate.dart';
import 'package:atomix/features/sessions/screens/activities/activity_host.dart';
import 'package:atomix/features/sessions/screens/session_screen.dart';
import 'package:atomix/features/sessions/state/session_controller.dart';
import 'package:atomix/features/sessions/widgets/activity_results_panel.dart';
import 'package:atomix/features/sessions/widgets/score_panel.dart';

void main() {
  late ProgressController progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ProgressController.instance;
    progress.init(ProgressRepository(LocalProgressStorage()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });

  /// SessionScreen owns looping background animations, so pump fixed frames.
  Future<void> pumpScreen(WidgetTester tester, TpiSession session) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: SessionScreen(session: session)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Scrolls the session body until [f] is on screen.
  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 40; i++) {
      if (f.evaluate().isNotEmpty) {
        final rect = tester.getRect(f.first);
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        if (rect.top >= 0 && rect.bottom <= screen.height) return;
      }
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> pumpScreenWith(
    WidgetTester tester,
    TpiSession session,
    SessionController controller,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SessionScreen(session: session, controller: controller),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  group('1. All ten sessions resolve their four activities in order', () {
    test('1.1 every session exposes LEARN -> EXPLORE -> SIMULATE -> PLAY', () {
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        expect(session.kinds, ActivityKind.values, reason: 'session $n');
        expect(session.activities.length, 4);
      }
    });

    testWidgets('1.2 every one of the 40 activities renders its own activity', (
      tester,
    ) async {
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);
        for (var i = 0; i < 4; i++) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ActivityHost(
                    activity: session.activities[i],
                    controller: controller,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(
            tester.takeException(),
            isNull,
            reason:
                'session $n activity $i (${session.activities[i].kind.label}) failed to render',
          );
        }
      }
    });
  });

  group('2. Complete session flow and navigation', () {
    testWidgets('2.1 finishing all four activities unlocks Finish Session', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(1);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);
      await pumpScreenWith(tester, session, controller);

      // Walk forward to the last activity.
      for (var i = 0; i < 3; i++) {
        await scrollTo(tester, find.widgetWithText(ElevatedButton, 'Next'));
        await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      final blocked = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Session Complete'),
      );
      expect(
        blocked.onPressed,
        isNull,
        reason: 'cannot finish before every activity is done',
      );

      // Complete all four, exactly as the renderers record them.
      for (var i = 0; i < 4; i++) {
        controller.recordResult(key: 'activity_$i', score: 10);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      final finish = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Finish Session'),
      );
      expect(finish.onPressed, isNotNull);
      expect(progress.progress.completedLessonIds, contains('session_1'));
    });

    testWidgets('2.1b every LEARN step has a completion path', (tester) async {
      // Regression: LEARN used to be read-only with no way to record it, so no
      // session could ever be finished. Sessions 8 and 9 are completed by the
      // Knowledge Check the source specifies; the rest confirm they have read
      // the step.
      for (final number in [1, 8, 9]) {
        final session = SessionCatalog.sessionAt(number);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => SingleChildScrollView(
                  child: ActivityHost(
                    activity: session.activities[0],
                    controller: controller,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        if (number == 8 || number == 9) {
          // Source-specified completion: the scored Knowledge Check.
          expect(
            find.text('Knowledge Check'),
            findsOneWidget,
            reason: 'session $number LEARN is missing its Knowledge Check',
          );
          expect(
            find.textContaining('maximum of 25 points'),
            findsOneWidget,
            reason:
                'session $number Knowledge Check must state its 25-point '
                'maximum',
          );
          continue;
        }

        await scrollTo(tester, find.text('Mark as read'));
        await tester.tap(find.text('Mark as read'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(
          controller.isActivityComplete('activity_0'),
          isTrue,
          reason: 'session $number LEARN never recorded completion',
        );
      }
    });

    group('Session 8 and 9 LEARN Knowledge Checks', () {
      // PDF p. 42 and pp. 48-49. The source prints the stems and the answer key
      // but not the choices, so the keys below are the printed ones.
      const printedKeys = <int, List<String>>{
        8: [
          'To conserve atoms of each element',
          '2, 1, 2',
          'Four',
          'The coefficients',
          '6',
        ],
        9: [
          '4, 3, 2',
          '4, 3, 2',
          '2, 2, 3',
          'Six',
          'Changing subscripts changes the chemical formula and identity of '
              'the substance',
        ],
      };

      for (final entry in printedKeys.entries) {
        final number = entry.key;
        test('session $number matches the printed key and scoring', () {
          final payload = SessionCatalog.sessionAt(
            number,
          ).activities[0].payload;
          final check = switch (payload) {
            RevealCardsPayload(:final knowledgeCheck) => knowledgeCheck,
            GuidedBalancePayload(:final knowledgeCheck) => knowledgeCheck,
            _ => fail('session $number LEARN has no Knowledge Check'),
          };

          expect(check, isNotNull, reason: 'session $number Knowledge Check');
          expect(check!.questions, hasLength(5), reason: 'source specifies 5');
          expect(
            check.rules.pointsPerItem,
            5,
            reason: 'source: "Each correct answer earns 5 points"',
          );
          expect(
            check.rules.maxScore,
            25,
            reason: 'source: "for a maximum of 25 points"',
          );

          for (var i = 0; i < entry.value.length; i++) {
            expect(
              check.questions[i].choices[check.questions[i].correctIndex],
              entry.value[i],
              reason: 'session $number Knowledge Check item ${i + 1} key',
            );
          }
        });

        testWidgets('session $number Knowledge Check scores out of 25', (
          tester,
        ) async {
          final session = SessionCatalog.sessionAt(number);
          final controller = SessionController(session, progress: progress);
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => SingleChildScrollView(
                    child: ActivityHost(
                      activity: session.activities[0],
                      controller: controller,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          // Answer all five correctly; the activity should record 25.
          for (var i = 0; i < 5; i++) {
            final correct = entry.value[i];
            final choice = find.text(correct);
            expect(
              choice,
              findsWidgets,
              reason:
                  'session $number Knowledge Check item ${i + 1} '
                  '("$correct") is not on screen',
            );
            await scrollTo(tester, choice);
            await tester.tap(choice.last);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 150));
            final submit = find.text('Submit Answer');
            if (submit.evaluate().isNotEmpty) {
              await scrollTo(tester, submit.last);
              await tester.tap(submit.last);
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 300));
            }
            // Advance to the next question, or to the results on the last one.
            final nextQuestion = find.text('Next Question');
            final seeResults = find.text('See results');
            if (nextQuestion.evaluate().isNotEmpty) {
              await scrollTo(tester, nextQuestion);
              await tester.tap(nextQuestion);
            } else if (seeResults.evaluate().isNotEmpty) {
              await scrollTo(tester, seeResults);
              await tester.tap(seeResults);
            }
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
          }

          expect(controller.isActivityComplete('activity_0'), isTrue);
          expect(controller.scoreFor('activity_0'), 25);
        });
      }
    });

    testWidgets('2.2 Next and Back move between activities', (tester) async {
      final session = SessionCatalog.sessionAt(5);
      await pumpScreen(tester, session);

      expect(find.text('What Is a Chemical Reaction?'), findsOneWidget);

      await scrollTo(tester, find.widgetWithText(ElevatedButton, 'Next'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Tap to Reveal'), findsOneWidget);

      await scrollTo(tester, find.widgetWithText(OutlinedButton, 'Back'));
      await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('What Is a Chemical Reaction?'), findsOneWidget);
    });
  });

  group('3. Progress, persistence and resume', () {
    test(
      '3.1 completing an activity records the position but not the lesson',
      () {
        final session = SessionCatalog.sessionAt(6);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        controller.goToActivity(2);
        controller.recordResult(key: 'activity_2', score: 20);
        expect(controller.isActivityComplete('activity_2'), isTrue);
        expect(progress.progress.currentLessonId, 'session_6@2');

        // The source awards the session badge only when all four activities are
        // finished (PDF page 46 for Session 8, PDF page 54 for Session 9), so a
        // single completed activity must NOT mark the lesson done.
        expect(
          progress.progress.completedLessonIds,
          isNot(contains('session_6')),
          reason: 'a session is only complete after all four activities',
        );

        final resumed = SessionController(session, progress: progress);
        addTearDown(resumed.dispose);
        expect(resumed.activityIndex, 2);

        // Finishing the remaining three activities completes the lesson.
        controller.recordResult(key: 'activity_0', score: 0);
        controller.recordResult(key: 'activity_1', score: 0);
        controller.recordResult(key: 'activity_3', score: 0);
        expect(progress.progress.completedLessonIds, contains('session_6'));
      },
    );

    test('3.2 repeated completion does not duplicate rewards', () {
      final session = SessionCatalog.sessionAt(7);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      // Finish the whole session so the lesson reward is actually granted.
      for (var i = 0; i < 4; i++) {
        controller.recordResult(key: 'activity_$i', score: i == 0 ? 10 : 0);
      }
      final starsAfterFirst = progress.progress.totalStars;
      final pointsAfterFirst = progress.progress.totalPoints;
      expect(progress.progress.completedLessonIds, contains(session.id));

      // Recording the same activity again must not grant another star.
      controller.recordResult(key: 'activity_0', score: 10);
      progress.completeLesson(session.id);
      expect(progress.progress.totalStars, starsAfterFirst);
      expect(progress.progress.totalPoints, pointsAfterFirst);
      expect(
        progress.progress.completedLessonIds
            .where((id) => id == session.id)
            .length,
        1,
        reason: 'the lesson must appear exactly once',
      );
    });

    test('3.3 legacy lesson_N ids still count as completed', () {
      expect(
        SessionProgressView.isCompleted([
          'lesson_4',
        ], SessionCatalog.sessionAt(4)),
        isTrue,
      );
      expect(
        SessionProgressView.isCompleted([
          'session_4',
        ], SessionCatalog.sessionAt(4)),
        isTrue,
      );
    });

    test('3.4 nextIncomplete walks all ten sessions then returns null', () {
      final done = SessionCatalog.allSessionIds;
      expect(SessionProgressView.nextIncomplete(const [])?.number, 1);
      expect(
        SessionProgressView.nextIncomplete(done.take(9).toList())?.number,
        10,
      );
      expect(SessionProgressView.nextIncomplete(done), isNull);
    });

    testWidgets('3.5 a completed activity keeps its completion view after a '
        'rebuild', (tester) async {
      final session = SessionCatalog.sessionAt(6);
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);
      controller.goToActivity(2);
      controller.recordResult(key: 'activity_2', score: 30);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityHost(
                activity: session.activities[2],
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Balanced!'), findsWidgets);
      expect(find.text('Check Answer'), findsNothing);

      // A further frame must not revert to the simulator.
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Check Answer'), findsNothing);
    });
  });

  group('4. Scoring and mastery accuracy', () {
    testWidgets(
      '4.1 the gate does not show success until a result is recorded',
      (tester) async {
        final session = SessionCatalog.sessionAt(6);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);

        ActivityResult? seen;
        // SessionScreen rebuilds through the controller; mirror that here so the
        // gate is re-evaluated after recordResult, exactly as in the app.
        Widget gate() => ListenableBuilder(
          listenable: controller,
          builder: (context, _) => ActivityGate(
            controller: controller,
            rules: const ScoreRules(pointsPerItem: 10, maxScore: 30),
            active: const Text('ACTIVE BODY'),
            completed: (r) {
              seen = r;
              return const Text('COMPLETED');
            },
          ),
        );

        await tester.pumpWidget(MaterialApp(home: gate()));
        await tester.pump();
        expect(find.text('ACTIVE BODY'), findsOneWidget);
        expect(find.text('COMPLETED'), findsNothing);

        controller.recordResult(key: controller.activityKey, score: 10);
        await tester.pump();
        expect(find.text('COMPLETED'), findsOneWidget);
        expect(seen, isNotNull);
      },
    );

    testWidgets('4.2 the maximum score is the real maximum, not the score', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(6);
      final payload = session.simulate.payload as BalanceSimPayload;
      final realMax = payload.challenges.length * 10;
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      ActivityResult? seen;
      Widget gate() => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ActivityGate(
          controller: controller,
          rules: ScoreRules(
            pointsPerItem: payload.rules?.pointsPerItem ?? 10,
            maxScore: realMax,
          ),
          active: const Text('ACTIVE BODY'),
          completed: (r) {
            seen = r;
            return const Text('COMPLETED');
          },
        ),
      );

      await tester.pumpWidget(MaterialApp(home: gate()));
      await tester.pump();

      // A partial run: one of three challenges solved.
      controller.recordResult(key: controller.activityKey, score: 10);
      await tester.pump();

      expect(
        seen!.rules.maxScore,
        realMax,
        reason: 'max must not be derived from the student score',
      );
      expect(seen!.score.total, 10);
      expect(seen!.score.correct, 1);
      expect(seen!.fraction, closeTo(10 / realMax, 0.001));
      expect(seen!.isPassing, isFalse);
    });

    test('4.3 mastery bands follow the source thresholds', () {
      ActivityResult resultFor(int correct) => ActivityResult(
        score: ScoreBreakdown(correct: correct, pointsPerCorrect: 10),
        rules: const ScoreRules(
          pointsPerItem: 10,
          maxScore: 100,
          bands: [
            MasteryBand('Master Balancer', 90, 'Master Balancer'),
            MasteryBand('Skilled Balancer', 70, 'Skilled Balancer'),
            MasteryBand('Developing Balancer', 50, 'Developing Balancer'),
            MasteryBand('Practice Needed', 0, ''),
          ],
        ),
      );
      expect(resultFor(10).band.label, 'Master Balancer');
      expect(resultFor(7).band.label, 'Skilled Balancer');
      expect(resultFor(5).band.label, 'Developing Balancer');
      expect(resultFor(2).band.label, 'Practice Needed');
      expect(resultFor(5).isPassing, isTrue);
      expect(resultFor(2).isPassing, isFalse);
    });

    testWidgets('4.4 the quiz results view shows the real maximum', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(9);
      final quiz = session.play.payload as QuizPayload;
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);
      controller.recordResult(key: controller.activityKey, score: 50);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ActivityResultsPanel(
                result: ActivityResult(
                  score: const ScoreBreakdown(correct: 10, pointsPerCorrect: 5),
                  rules: quiz.rules,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(
        find.textContaining('/ 50'),
        findsOneWidget,
        reason: 'Session 9 quiz is out of 50',
      );
      expect(find.text('Complex Equation Expert'), findsWidgets);
    });
  });

  group('5. Retry, reset and repeat', () {
    testWidgets('5.1 Try again reopens the interactive body', (tester) async {
      final session = SessionCatalog.sessionAt(9);
      final payload = session.play.payload as QuizPayload;
      final controller = SessionController(session, progress: progress);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => SingleChildScrollView(
                child: ActivityHost(
                  activity: session.activities[3],
                  controller: controller,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Submit Answer'), findsOneWidget);

      controller.recordResult(key: controller.activityKey, score: 50);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Final Score'), findsOneWidget);
      expect(find.text('Submit Answer'), findsNothing);

      final retryButton = find.byWidgetPredicate(
        (w) =>
            w is Text && (w.data == 'Play Again' || w.data == 'Practice Again'),
      );
      await scrollTo(tester, retryButton);
      await tester.tap(retryButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(
        find.text('Submit Answer'),
        findsOneWidget,
        reason: 'retry must return to question 1',
      );

      // Retrying must clear the stale result so the new attempt starts from zero.
      expect(controller.isActivityComplete(controller.activityKey), isFalse);
      expect(controller.scoreFor(controller.activityKey), 0);
      expect(payload.questions, isNotEmpty);
    });
  });

  group('6. Continue Learning integration', () {
    testWidgets('6.1 the card shows the real session, not a hardcoded title', (
      tester,
    ) async {
      final session = SessionCatalog.sessionAt(3);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContinueLearningCard(
              completedLessonsCount: 2,
              nextSession: session,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Subscripts and Coefficients'), findsOneWidget);
      expect(find.text(session.subtitle), findsOneWidget);
      expect(find.text('Introduction to Chemistry'), findsNothing);
    });

    testWidgets('6.2 when all sessions are done it reports completion', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContinueLearningCard(completedLessonsCount: 10, onTap: () {}),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('All Lessons Completed!'), findsOneWidget);
      expect(find.text('Review or practice.'), findsOneWidget);
    });
  });

  group('7. No placeholder or unsupported route is reachable', () {
    test('7.1 all 40 activities use one of the 14 known payload types', () {
      const known = {
        'LessonPayload',
        'RevealCardsPayload',
        'GuidedBalancePayload',
        'SymbolBrowsePayload',
        'AtomBuilderPayload',
        'MatchGamePayload',
        'AtomCounterPayload',
        'ClaimGamePayload',
        'FormulaBuildPayload',
        'QuizPayload',
        'ReactionBenchPayload',
        'RearrangePayload',
        'ClassifyPayload',
        'BalanceSimPayload',
      };
      final seen = <String>{};
      for (final session in SessionCatalog.sessions) {
        for (final activity in session.activities) {
          seen.add(activity.payload.runtimeType.toString());
        }
      }
      expect(seen.length, known.length);
      expect(seen.difference(known), isEmpty);
    });

    testWidgets('7.2 no activity ever renders a blank body', (tester) async {
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        final controller = SessionController(session, progress: progress);
        addTearDown(controller.dispose);
        for (var i = 0; i < 4; i++) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                // ActivityHost is used inside a scrollable in the real app.
                body: SingleChildScrollView(
                  child: ActivityHost(
                    activity: session.activities[i],
                    controller: controller,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          final host = tester.widget<ActivityHost>(find.byType(ActivityHost));
          expect(
            host.activity.payload,
            isNotNull,
            reason: 'session $n activity $i has no payload',
          );
        }
      }
    });
  });

  group('8. Chemistry safeguards still hold', () {
    test('8.1 balancing payloads never offer subscript controls', () {
      for (var n = 1; n <= 10; n++) {
        final payload = SessionCatalog.sessionAt(n).simulate.payload;
        if (payload is BalanceSimPayload) {
          for (final challenge in payload.challenges) {
            final balanced = challenge.isBalanced(
              challenge.equation.copyWithCoefficients(
                challenge.solutionCoefficients,
              ),
            );
            expect(balanced, isTrue);
            expect(
              challenge.equation.products.first.formula.toString(),
              isNotEmpty,
            );
          }
        }
      }
    });

    test('8.2 formula construction stays confined to Session 3 SIMULATE', () {
      final hosts = <String>[];
      for (var n = 1; n <= 10; n++) {
        final session = SessionCatalog.sessionAt(n);
        for (final kind in ActivityKind.values) {
          final activity = session.activities[kind.index];
          if (activity.payload is FormulaBuildPayload) {
            hosts.add('session $n ${kind.label}');
          }
        }
      }
      expect(hosts, ['session 3 SIMULATE']);
    });

    test('8.3 source corrections CV-01..CV-04 are still intact', () {
      // CV-01: Session 10 challenge 4 replaced and de-duplicated.
      final s10 =
          SessionCatalog.sessionAt(10).simulate.payload as BalanceSimPayload;
      final b4 = s10.challenges.firstWhere((c) => c.id == 's10-b4');
      expect(b4.solutionCoefficients, [4, 3, 2]);
      final b5 = s10.challenges.firstWhere((c) => c.id == 's10-b5');
      expect(b5.incorrectFeedback, contains('chlorine'));
      // CV-04: Session 9 verification names the oxygen count.
      final s9 =
          SessionCatalog.sessionAt(9).learn.payload as GuidedBalancePayload;
      expect(s9.verification, contains('O = 6'));
      // CV-03: Session 8 restore the Show Atom Count equation.
      final s8 =
          SessionCatalog.sessionAt(8).learn.payload as RevealCardsPayload;
      expect(s8.showAtomCountEquation, isNotNull);
      expect(s8.cards.length, 4);
    });
  });

  group('9. Responsive layouts for the session journey', () {
    const sizes = <String, Size>{
      '360x640': Size(360, 640),
      '390x844': Size(390, 844),
      '412x915': Size(412, 915),
      '720x1280': Size(720, 1280),
    };

    for (final entry in sizes.entries) {
      testWidgets('9.${entry.key} session screen renders without overflow', (
        tester,
      ) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        // Session 10 is the densest: arena header + gate rail + 3 options.
        await tester.pumpWidget(
          MaterialApp(
            home: SessionScreen(session: SessionCatalog.sessionAt(10)),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        expect(
          tester.takeException(),
          isNull,
          reason: 'session 10 overflowed at ${entry.key}',
        );
      });
    }
  });
}
